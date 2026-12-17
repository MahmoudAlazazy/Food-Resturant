'use strict';

const config = require('../config');
const ApiError = require('../errors/ApiError');
const vision = require('./vision.service');
const menuPhotoService = require('./menuPhoto.service');
const { nextUploadId } = require('../domain/media');
const { cleanName, cleanDescription, normalizeSizes, parsePrice } = require('../domain/menuText');
const uploadsRepository = require('../repositories/uploads.repository');
const persist = require('../db/persist');

/** A paper menu is a few pages; more than this is a catalogue, not a menu. */
const MAX_PAGES = 6;
const MAX_DISHES = 300;
/** How many pages are read at once. Pages are independent, so this is safe. */
const CONCURRENCY = 3;

const allowedTypes = new Set(['image/jpeg', 'image/png', 'image/webp']);
const extensionFor = (mimeType) =>
  mimeType === 'image/png' ? 'png' : mimeType === 'image/webp' ? 'webp' : 'jpg';

/** Stores a page so it can be shown, re-read and cropped from. */
function storePage(file) {
  const id = nextUploadId();
  const name = `${id}.${extensionFor(file.mimetype)}`;
  const stored = { body: file.buffer, type: file.mimetype, name };
  uploadsRepository.insert(id, stored);
  persist.saveUpload(id, stored);
  return {
    id,
    name,
    url: `${config.publicBaseUrl}${config.apiPrefix}/uploads/${name}`,
    mimeType: file.mimetype,
    bytes: file.size ?? file.buffer.length,
  };
}

/** Turns one page's reading into dishes we can show and correct. */
function readPage(reading, page, pageIndex) {
  const categories = [];
  let dishCount = 0;
  const list = Array.isArray(reading?.categories) ? reading.categories : [];
  for (const category of list) {
    const name = cleanName(category?.name);
    if (name === '') continue;
    const dishes = [];
    for (const raw of Array.isArray(category?.dishes) ? category.dishes : []) {
      if (dishCount >= MAX_DISHES) break;
      const dishName = cleanName(raw?.name);
      if (dishName === '') continue;
      const sized = normalizeSizes(raw?.sizes);
      const singlePrice = parsePrice(raw?.priceText);
      const priceEgp = sized.sizes.length > 0 ? sized.priceEgp : singlePrice;
      const uncertain = new Set(
        (Array.isArray(raw?.uncertain) ? raw.uncertain : []).filter((field) =>
          ['name', 'price', 'sizes', 'description'].includes(field),
        ),
      );
      if (priceEgp === null) uncertain.add('price');
      if (sized.unreadable) uncertain.add('sizes');
      const confidence = Number.isFinite(raw?.confidence)
        ? Math.min(1, Math.max(0, Number(raw.confidence)))
        : null;
      dishes.push({
        key: `p${pageIndex + 1}-${dishes.length + 1}`,
        page: pageIndex + 1,
        name: dishName,
        description: cleanDescription(raw?.description),
        priceEgp,
        priceText: typeof raw?.priceText === 'string' ? raw.priceText.slice(0, 24) : '',
        sizes: sized.sizes,
        photoBox: raw?.photo ?? null,
        image: null,
        photoIssue: raw?.photo ? null : 'not_on_menu',
        confidence,
        uncertain: [...uncertain],
      });
      dishCount += 1;
    }
    if (dishes.length > 0) categories.push({ name, dishes });
  }
  return categories;
}

/**
 * The whole reading of a set of menu photos: one entry per page, plus the
 * categories merged across pages, with each dish's own picture cropped out of
 * the page it was printed on.
 *
 * Nothing here writes to the catalogue. The merchant reviews the answer and
 * imports it separately, through POST /restaurant/menu/import.
 */
const menuExtractService = {
  async extract({ files, readPage: readPageOverride }) {
    const reader = readPageOverride ?? ((page) => vision.readMenuPage(page));
    if (!files || files.length === 0) {
      throw ApiError.badRequest('pages_missing', 'Send at least one menu photo as "pages"');
    }
    if (files.length > MAX_PAGES) {
      throw ApiError.badRequest('too_many_pages', `Send ${MAX_PAGES} pages or fewer`);
    }
    for (const file of files) {
      if (!allowedTypes.has(file.mimetype)) {
        throw ApiError.badRequest('page_type', 'Use JPG, PNG or WEBP photos of the menu');
      }
    }
    if (!readPageOverride && !vision.configured) {
      throw new ApiError(
        503,
        'vision_not_configured',
        'Menu reading is not configured on this server yet',
      );
    }

    const pages = files.map(storePage);
    const readings = new Array(pages.length);
    const failures = new Array(pages.length);
    let cursor = 0;
    const workers = Array.from({ length: Math.min(CONCURRENCY, pages.length) }, async () => {
      while (cursor < pages.length) {
        const index = cursor;
        cursor += 1;
        try {
          readings[index] = await reader({
            bytes: files[index].buffer,
            mimeType: pages[index].mimeType,
          });
        } catch (error) {
          failures[index] = error;
        }
      }
    });
    await Promise.all(workers);

    // A page that could not be read is reported with its reason; it never
    // contributes half a row and it is never quietly dropped.
    const pageReports = pages.map((page, index) => {
      const failure = failures[index];
      const reading = readings[index]?.reading;
      if (failure) {
        return {
          index: index + 1,
          uploadId: page.id,
          url: page.url,
          status: 'unreadable',
          reason: failure.code === 'vision_not_configured' ? 'reader_not_configured' : failure.message,
          itemsFound: 0,
        };
      }
      if (reading && reading.readable === false) {
        return {
          index: index + 1,
          uploadId: page.id,
          url: page.url,
          status: 'unreadable',
          reason: cleanDescription(reading.unreadableReason) || 'The page could not be read',
          itemsFound: 0,
        };
      }
      const categories = readPage(reading, page, index);
      const items = categories.reduce((total, category) => total + category.dishes.length, 0);
      return {
        index: index + 1,
        uploadId: page.id,
        url: page.url,
        status: items > 0 ? 'read' : 'empty',
        reason: items > 0 ? '' : 'No dishes were found on this page',
        itemsFound: items,
        categories,
      };
    });

    // Merge the pages into one table, in the order the sections first appear.
    const merged = [];
    const byName = new Map();
    let duplicates = 0;
    for (const report of pageReports) {
      for (const category of report.categories ?? []) {
        const key = category.name.toLowerCase();
        let target = byName.get(key);
        if (!target) {
          target = { name: category.name, dishes: [] };
          byName.set(key, target);
          merged.push(target);
        }
        for (const dish of category.dishes) {
          if (target.dishes.some((row) => row.name.toLowerCase() === dish.name.toLowerCase())) {
            duplicates += 1;
            continue;
          }
          target.dishes.push(dish);
        }
      }
    }

    // Crop each dish's own picture out of the page it was printed on.
    const pageByIndex = new Map(pageReports.map((report) => [report.index, report]));
    for (const category of merged) {
      for (const dish of category.dishes) {
        const page = pageByIndex.get(dish.page);
        if (!dish.photoBox || !page) continue;
        try {
          const crop = await menuPhotoService.crop({ uploadId: page.uploadId, box: dish.photoBox });
          dish.image = crop.url;
          dish.photoIssue = null;
        } catch (error) {
          dish.photoIssue = error.code ?? 'crop_failed';
        }
        delete dish.photoBox;
      }
    }

    const dishes = merged.flatMap((category) => category.dishes);
    const usage = readings.reduce(
      (total, entry) => {
        if (!entry?.usage) return total;
        return {
          inputTokens: total.inputTokens + entry.usage.inputTokens,
          outputTokens: total.outputTokens + entry.usage.outputTokens,
          usd: Number((total.usd + entry.usage.usd).toFixed(6)),
        };
      },
      { inputTokens: 0, outputTokens: 0, usd: 0 },
    );

    return {
      pages: pageReports.map(({ categories, ...rest }) => rest),
      categories: merged,
      counts: {
        pages: pages.length,
        read: pageReports.filter((report) => report.status === 'read').length,
        dishes: dishes.length,
        withPhoto: dishes.filter((dish) => dish.image).length,
        withoutPhoto: dishes.filter((dish) => !dish.image).length,
        duplicates,
      },
      model: vision.model,
      usage,
    };
  },
};

module.exports = menuExtractService;
module.exports.MAX_PAGES = MAX_PAGES;
