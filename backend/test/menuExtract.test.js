'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const http = require('node:http');
const sharp = require('sharp');

const createApp = require('../src/app');
const { reset } = require('../src/repositories/store');
const { parsePrice, normalizeSizes, cleanName, toWesternDigits } = require('../src/domain/menuText');
const menuExtractService = require('../src/services/menuExtract.service');

let server;
let base;
let SESSION;

test.before(async () => {
  server = http.createServer(createApp());
  await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
  base = `http://127.0.0.1:${server.address().port}`;
});

test.after(() => new Promise((resolve) => server.close(resolve)));

test.beforeEach(async () => {
  reset();
  const registered = await fetch(`${base}/api/restaurant/auth/register`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({
      restaurantName: 'Menu Kitchen',
      email: 'menu@test.local',
      password: 'test-password-123',
    }),
  });
  const payload = await registered.json();
  SESSION = payload.data.token;
});

async function pageImage(width = 600, height = 900) {
  return sharp({ create: { width, height, channels: 3, background: { r: 248, g: 244, b: 236 } } })
    .composite([
      {
        input: await sharp({
          create: {
            width: Math.round(width * 0.3),
            height: Math.round(height * 0.24),
            channels: 3,
            background: { r: 150, g: 84, b: 44 },
          },
        })
          .png()
          .toBuffer(),
        left: Math.round(width * 0.25),
        top: Math.round(height * 0.3),
      },
    ])
    .png()
    .toBuffer();
}

const file = async () => ({ buffer: await pageImage(), mimetype: 'image/png', size: 1 });

test('a printed Arabic price becomes whole EGP, whatever digits it uses', () => {
  assert.equal(parsePrice('٤٥'), 45);
  assert.equal(parsePrice('٤٥ ج.م'), 45);
  assert.equal(parsePrice('45 جنيه'), 45);
  assert.equal(parsePrice('1,250'), 1250);
  assert.equal(parsePrice('١٢٥٠'), 1250);
  assert.equal(parsePrice('٤٥٫٠٠'), 45);
  assert.equal(parsePrice('45.5'), 46);
  assert.equal(parsePrice('EGP 250'), 250);
  assert.equal(parsePrice(''), null);
  assert.equal(parsePrice('حسب الطلب'), null);
  assert.equal(parsePrice('0'), null);
  assert.equal(parsePrice(300), 300);
});

test('digits in every system a menu uses are read the same way', () => {
  assert.equal(toWesternDigits('٤٥'), '45');
  assert.equal(toWesternDigits('۴۵'), '45');
  assert.equal(toWesternDigits('٤٥٫٥'), '45.5');
});

test('sizes carry the printed price as the dish price plus a difference', () => {
  const sized = normalizeSizes([
    { label: 'صغير', priceText: '١٨٠' },
    { label: 'وسط', priceText: '٢٤٠' },
    { label: 'كبير', priceText: '٣٠٠' },
  ]);
  assert.equal(sized.priceEgp, 180);
  assert.deepEqual(sized.sizes, [
    { label: 'صغير', extraEgp: 0 },
    { label: 'وسط', extraEgp: 60 },
    { label: 'كبير', extraEgp: 120 },
  ]);
});

test('a size whose price cannot be read is flagged, not guessed', () => {
  const sized = normalizeSizes([
    { label: 'وسط', priceText: '٢٤٠' },
    { label: 'كبير', priceText: 'مش واضح' },
  ]);
  assert.equal(sized.priceEgp, 240);
  assert.deepEqual(sized.sizes, [{ label: 'وسط', extraEgp: 0 }]);
  assert.equal(sized.unreadable, true);
});

test('a name keeps its Arabic and loses the punctuation around it', () => {
  assert.equal(cleanName('  كفتة مشوية . '), 'كفتة مشوية');
  assert.equal(cleanName('Grilled   Chicken'), 'Grilled Chicken');
});

test('a page is read into dishes with their own cropped picture', async () => {
  const stub = async () => ({
    reading: {
      readable: true,
      categories: [
        {
          name: 'المشويات',
          dishes: [
            {
              name: 'كفتة مشوية',
              priceText: '١٨٠',
              sizes: [
                { label: 'صغير', priceText: '١٨٠' },
                { label: 'وسط', priceText: '٢٤٠' },
              ],
              photo: { x: 0.25, y: 0.3, width: 0.3, height: 0.24 },
              confidence: 0.94,
            },
            { name: 'كباب', priceText: '٢٢٠', confidence: 0.9 },
          ],
        },
        { name: 'المقبلات', dishes: [{ name: 'طعمية', priceText: '٤٥', confidence: 0.8 }] },
      ],
    },
    usage: { inputTokens: 1000, outputTokens: 400, usd: 0.0013 },
  });

  const draft = await menuExtractService.extract({ files: [await file()], readPage: stub });

  assert.equal(draft.counts.pages, 1);
  assert.equal(draft.counts.read, 1);
  assert.equal(draft.counts.dishes, 3);
  assert.equal(draft.counts.withPhoto, 1);
  assert.equal(draft.counts.withoutPhoto, 2);
  assert.equal(draft.categories[0].name, 'المشويات');
  assert.equal(draft.categories[0].dishes[0].priceEgp, 180);
  assert.deepEqual(draft.categories[0].dishes[0].sizes, [
    { label: 'صغير', extraEgp: 0 },
    { label: 'وسط', extraEgp: 60 },
  ]);
  assert.match(draft.categories[0].dishes[0].image, /\/api\/uploads\/u-.*\.jpg$/);
  assert.equal(draft.categories[0].dishes[1].photoIssue, 'not_on_menu');
  assert.equal(draft.categories[0].dishes[1].image, null);
  assert.equal(draft.usage.usd, 0.0013);
  // The page stays available, so the review screen can show it behind the rows.
  assert.match(draft.pages[0].url, /\/api\/uploads\/u-.*\.png$/);
});

test('a page the reader cannot read is reported, and contributes nothing', async () => {
  const stub = async () => ({
    reading: { readable: false, unreadableReason: 'Glare across the page', categories: [] },
    usage: null,
  });
  const draft = await menuExtractService.extract({ files: [await file()], readPage: stub });
  assert.equal(draft.pages[0].status, 'unreadable');
  assert.equal(draft.pages[0].reason, 'Glare across the page');
  assert.equal(draft.counts.dishes, 0);
  assert.equal(draft.counts.read, 0);
});

test('one failing page does not lose the pages that were read', async () => {
  let call = 0;
  const stub = async () => {
    call += 1;
    if (call === 1) {
      const error = new Error('The menu reader failed: 429');
      error.code = 'vision_failed';
      throw error;
    }
    return {
      reading: { readable: true, categories: [{ name: 'الحلويات', dishes: [{ name: 'بسبوسة', priceText: '٧٥' }] }] },
      usage: null,
    };
  };
  const draft = await menuExtractService.extract({
    files: [await file(), await file()],
    readPage: stub,
  });
  assert.equal(draft.pages[0].status, 'unreadable');
  assert.equal(draft.pages[1].status, 'read');
  assert.equal(draft.counts.dishes, 1);
});

test('the same dish on two pages is kept once', async () => {
  const stub = async () => ({
    reading: {
      readable: true,
      categories: [{ name: 'المشويات', dishes: [{ name: 'كباب', priceText: '220' }] }],
    },
    usage: null,
  });
  const draft = await menuExtractService.extract({
    files: [await file(), await file()],
    readPage: stub,
  });
  assert.equal(draft.counts.dishes, 1);
  assert.equal(draft.counts.duplicates, 1);
});

test('the endpoint says plainly when no model is configured', async () => {
  const bytes = await pageImage();
  const form = new FormData();
  form.append('pages', new Blob([bytes], { type: 'image/png' }), 'page.png');
  const response = await fetch(`${base}/api/restaurant/menu/extract`, {
    method: 'POST',
    headers: { authorization: `Bearer ${SESSION}` },
    body: form,
  });
  const payload = await response.json();
  assert.equal(response.status, 503);
  assert.equal(payload.error.code, 'vision_not_configured');
});

test('the endpoint refuses a page that is not an image', async () => {
  const form = new FormData();
  form.append('pages', new Blob([Buffer.from('not an image')], { type: 'text/plain' }), 'x.txt');
  const response = await fetch(`${base}/api/restaurant/menu/extract`, {
    method: 'POST',
    headers: { authorization: `Bearer ${SESSION}` },
    body: form,
  });
  assert.equal(response.status, 400);
});

test('extraction needs a signed-in merchant', async () => {
  const form = new FormData();
  form.append('pages', new Blob([Buffer.from('x')], { type: 'image/png' }), 'x.png');
  const response = await fetch(`${base}/api/restaurant/menu/extract`, { method: 'POST', body: form });
  assert.equal(response.status, 401);
});
