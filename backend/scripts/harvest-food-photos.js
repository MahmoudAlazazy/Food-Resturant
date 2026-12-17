'use strict';

/**
 * Builds the typed food-photo pool from real photographs.
 *
 *   node scripts/harvest-food-photos.js
 *
 * Two sources, both recorded in public/images/pool/manifest.json:
 *   repo  - photographs already in this repository (app assets, the original
 *           merchants' dishes and covers), which ship with the project.
 *   wikimedia - files from Wikimedia Commons, kept only when their licence
 *           allows reuse (CC0, public domain, CC BY, CC BY-SA). The manifest
 *           records the file page, the licence and the author for each one, so
 *           every image can be accounted for.
 *
 * Nothing is scraped from a restaurant site or a stock library's paid shelf.
 */

const fs = require('fs');
const path = require('path');
const { execFileSync } = require('child_process');

const ROOT = path.join(__dirname, '..');
const REPO_ROOT = path.join(__dirname, '..', '..');
const POOL = path.join(ROOT, 'public', 'images', 'pool');
const MANIFEST = path.join(POOL, 'manifest.json');

const ALLOWED = /^(cc0|cc by|cc by-sa|public domain|pd)/i;

/** Photographs already in the repository, by food type. */
const REPO_SOURCES = {
  pizza: [
    'app/assets/images/dish_margherita.jpg',
    'app/assets/images/menu_1.jpg',
    'app/assets/images/nearby_1.jpg',
    'app/assets/images/order_pizza.jpg',
    'app/assets/images/offer_pizza.jpg',
    'app/assets/images/product_hero.jpg',
    'backend/public/images/dishes/margherita.jpg',
    'backend/public/images/dishes/mushroom-pizza.jpg',
    'backend/public/images/dishes/pizza-31-special.jpg',
    'backend/public/images/dishes/tikka-pizza.jpg',
  ],
  grill: [
    'app/assets/images/dish_grilled_chicken.jpg',
    'app/assets/images/nearby_2.jpg',
    'app/assets/images/order_chicken.jpg',
    'app/assets/images/special_2.jpg',
    'app/assets/images/product_thumb_3.jpg',
    'backend/public/images/dishes/grilled-chicken.jpg',
    'backend/public/images/dishes/mixed-grill.jpg',
    'backend/public/images/restaurants/maison-grill.jpg',
  ],
  shawarma: [
    'app/assets/images/order_shawarma.jpg',
    'app/assets/images/special_1.jpg',
    'backend/public/images/dishes/beef-shawarma.jpg',
    'backend/public/images/dishes/chicken-shawarma.jpg',
    'backend/public/images/restaurants/shawarma-house.jpg',
  ],
  burger: [
    'app/assets/images/combo_1.jpg',
    'backend/public/images/dishes/patio-burger.jpg',
  ],
  pasta: [
    'app/assets/images/menu_3.jpg',
    'app/assets/images/nearby_3.jpg',
    'app/assets/images/popular_1.jpg',
    'app/assets/images/rest_1.jpg',
    'app/assets/images/special_4.jpg',
    'app/assets/images/product_thumb_1.jpg',
    'backend/public/images/dishes/arrabbiata.jpg',
    'backend/public/images/dishes/carbonara.jpg',
    'backend/public/images/dishes/noodles-bowl.jpg',
    'backend/public/images/dishes/patio-pasta.jpg',
    'backend/public/images/restaurants/dar-pasta.jpg',
  ],
  salad: [
    'app/assets/images/menu_2.jpg',
    'backend/public/images/dishes/caesar-salad.jpg',
    'backend/public/images/dishes/greek-salad.jpg',
    'backend/public/images/restaurants/salad-bar.jpg',
  ],
  egyptian: [
    'backend/public/images/dishes/chakhchoukha.jpg',
    'backend/public/images/dishes/couscous.jpg',
    'backend/public/images/restaurants/kasbah-kitchen.jpg',
  ],
  bread: [
    'backend/public/images/dishes/garlic-bread.jpg',
  ],
};

/** Wikimedia Commons searches per type, most specific first. */
const COMMONS_SEARCHES = {
  pizza: ['pizza margherita', 'pizza slice', 'neapolitan pizza', 'pepperoni pizza'],
  pasta: ['spaghetti plate', 'pasta dish', 'lasagna', 'penne pasta'],
  grill: ['grilled chicken', 'mixed grill plate', 'barbecue chicken', 'grilled meat plate'],
  egyptian: ['koshary', 'egyptian food', 'ful medames', 'mahshi'],
  burger: ['hamburger', 'cheeseburger', 'chicken burger'],
  shawarma: ['shawarma', 'doner kebab', 'chicken wrap'],
  seafood: ['grilled fish plate', 'fried fish plate', 'shrimp dish', 'seafood platter'],
  salad: ['greek salad', 'green salad bowl', 'fattoush', 'tabbouleh'],
  dessert: ['baklava', 'om ali dessert', 'chocolate cake slice', 'kunafa', 'rice pudding'],
  drinks: ['orange juice glass', 'mango juice', 'lemonade glass', 'fruit juice'],
  coffee: ['turkish coffee', 'espresso cup', 'cappuccino', 'arabic coffee'],
  fried: ['fried chicken', 'chicken wings', 'chicken nuggets'],
};

const API = 'https://commons.wikimedia.org/w/api.php';

const get = (url) =>
  JSON.parse(execFileSync('curl', ['-sL', '-m', '45', '-A', 'MadarFoodDemo/1.0', url], { encoding: 'utf8' }));

const strip = (html) => String(html ?? '').replace(/<[^>]+>/g, '').replace(/\s+/g, ' ').trim();

function searchFiles(term, limit) {
  const url =
    API +
    '?action=query&format=json&generator=search&gsrnamespace=6&gsrlimit=' +
    limit +
    '&gsrsearch=' +
    encodeURIComponent(term + ' filetype:bitmap') +
    '&prop=imageinfo&iiprop=url|extmetadata|size&iiurlwidth=900';
  const body = get(url);
  const pages = Object.values(body?.query?.pages ?? {});
  return pages
    .map((page) => {
      const info = (page.imageinfo ?? [])[0];
      if (!info) return null;
      const meta = info.extmetadata ?? {};
      const licence = strip(meta.LicenseShortName?.value);
      return {
        title: page.title,
        licence,
        author: strip(meta.Artist?.value) || 'unknown',
        descriptionUrl: info.descriptionurl,
        thumb: info.thumburl,
        width: info.width,
        height: info.height,
      };
    })
    .filter((row) => row && row.thumb && ALLOWED.test(row.licence) && row.width >= 500);
}

function download(url, target) {
  execFileSync('curl', ['-sL', '-m', '60', '-A', 'MadarFoodDemo/1.0', '-o', target, url]);
  return fs.existsSync(target) && fs.statSync(target).size > 4000;
}

const sleep = (ms) => execFileSync('sleep', [String(ms / 1000)]);

function main() {
  const perType = Number(process.env.PER_TYPE ?? 10);
  const only = process.env.ONLY ? new Set(process.env.ONLY.split(',')) : null;
  const previous = fs.existsSync(MANIFEST) ? JSON.parse(fs.readFileSync(MANIFEST, 'utf8')) : { types: {} };
  const manifest = { generatedAt: new Date().toISOString(), types: { ...previous.types } };
  fs.mkdirSync(POOL, { recursive: true });

  for (const [type, sources] of Object.entries(REPO_SOURCES)) {
    if (only && !only.has(type)) continue;
    const dir = path.join(POOL, type);
    fs.mkdirSync(dir, { recursive: true });
    const rows = (manifest.types[type] ?? []).filter((row) => row.source !== 'repo');
    let index = 0;
    for (const relative of sources) {
      const from = path.join(REPO_ROOT, relative);
      if (!fs.existsSync(from)) continue;
      index += 1;
      const to = path.join(dir, 'repo-' + index + '.jpg');
      fs.copyFileSync(from, to);
      rows.push({ file: 'repo-' + index + '.jpg', source: 'repo', origin: relative, licence: 'shipped with this repository' });
    }
    manifest.types[type] = rows;
    console.log(type, 'repo', index);
  }

  for (const [type, terms] of Object.entries(COMMONS_SEARCHES)) {
    if (only && !only.has(type)) continue;
    const dir = path.join(POOL, type);
    fs.mkdirSync(dir, { recursive: true });
    const rows = manifest.types[type] ?? [];
    const seen = new Set(rows.map((row) => row.title));
    let added = rows.filter((row) => row.source === 'wikimedia').length;
    const target = perType;
    for (const term of terms) {
      if (added >= target) break;
      sleep(700);
      let found = [];
      try {
        found = searchFiles(term, 20);
      } catch (error) {
        console.log(type, term, 'search failed:', error.message.slice(0, 80));
        continue;
      }
      for (const item of found) {
        if (added >= target) break;
        if (seen.has(item.title)) continue;
        seen.add(item.title);
        const name = 'commons-' + (rows.length + 1) + '.jpg';
        const target = path.join(dir, name);
        try {
          if (!download(item.thumb, target)) continue;
        } catch (error) {
          continue;
        }
        rows.push({
          file: name,
          source: 'wikimedia',
          title: item.title,
          licence: item.licence,
          author: item.author,
          page: item.descriptionUrl,
        });
        added += 1;
      }
    }
    manifest.types[type] = rows;
    console.log(type, 'commons added', added, 'total', rows.length);
  }

  fs.writeFileSync(MANIFEST, JSON.stringify(manifest, null, 2));
  const summary = Object.fromEntries(Object.entries(manifest.types).map(([k, v]) => [k, v.length]));
  const total = Object.values(summary).reduce((a, b) => a + b, 0);
  console.log(JSON.stringify({ total, summary }, null, 2));
}

main();
