'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const http = require('node:http');
const sharp = require('sharp');

const createApp = require('../src/app');
const { reset } = require('../src/repositories/store');
const { boxToPixels } = require('../src/domain/crop');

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
      restaurantName: 'Photo Kitchen',
      email: 'photos@test.local',
      password: 'test-password-123',
    }),
  });
  const payload = await registered.json();
  SESSION = payload.data.token;
});

/** A page-shaped image: a pale sheet with a dark rectangle where a dish photo is. */
async function pageImage(width = 600, height = 900) {
  return sharp({
    create: { width, height, channels: 3, background: { r: 246, g: 242, b: 232 } },
  })
    .composite([
      {
        input: await sharp({
          create: {
            width: Math.round(width * 0.36),
            height: Math.round(height * 0.3),
            channels: 3,
            background: { r: 160, g: 92, b: 48 },
          },
        })
          .png()
          .toBuffer(),
        left: Math.round(width * 0.22),
        top: Math.round(height * 0.24),
      },
    ])
    .png()
    .toBuffer();
}

async function uploadPage() {
  const bytes = await pageImage();
  const form = new FormData();
  form.append('file', new Blob([bytes], { type: 'image/png' }), 'page.png');
  const response = await fetch(`${base}/api/restaurant/uploads`, {
    method: 'POST',
    headers: { authorization: `Bearer ${SESSION}` },
    body: form,
  });
  const payload = await response.json();
  assert.equal(response.status, 201, JSON.stringify(payload));
  return payload.data;
}

const crop = (body, token = SESSION) =>
  fetch(`${base}/api/restaurant/menu/photo`, {
    method: 'POST',
    headers: { 'content-type': 'application/json', authorization: `Bearer ${token}` },
    body: JSON.stringify(body),
  });

test('a region of a page becomes a stored photo with a public url', async () => {
  const page = await uploadPage();
  const response = await crop({
    uploadId: page.id,
    box: { x: 0.22, y: 0.24, width: 0.36, height: 0.3 },
  });
  const payload = await response.json();
  assert.equal(response.status, 201, JSON.stringify(payload));

  const photo = payload.data;
  assert.match(photo.url, /\/api\/uploads\/u-[a-z0-9]+-[a-z0-9]+\.jpg$/);
  // The box is 216x270 on a 600x900 page; a 3% margin grows it, never shrinks it.
  assert.ok(photo.width >= 216 && photo.width <= 240, `width ${photo.width}`);
  assert.ok(photo.height >= 270 && photo.height <= 300, `height ${photo.height}`);
  assert.equal(photo.source.uploadId, page.id);

  const served = await fetch(`${base}${new URL(photo.url).pathname}`);
  assert.equal(served.status, 200);
  assert.equal(served.headers.get('content-type'), 'image/jpeg');
  const bytes = Buffer.from(await served.arrayBuffer());
  assert.ok(bytes.length > 800, `only ${bytes.length} bytes`);
  const meta = await sharp(bytes).metadata();
  assert.equal(meta.format, 'jpeg');
  assert.equal(meta.width, photo.width);
});

test('the crop is a different stored image from the page it came from', async () => {
  const page = await uploadPage();
  const payload = await (await crop({
    uploadId: page.id,
    box: { x: 0.22, y: 0.24, width: 0.36, height: 0.3 },
  })).json();
  assert.notEqual(payload.data.id, page.id);

  const original = await fetch(`${base}${new URL(page.url).pathname}`);
  assert.equal(original.status, 200);
  assert.equal(original.headers.get('content-type'), 'image/png');
});

test('a region too small to use is refused, not stretched', async () => {
  const page = await uploadPage();
  const response = await crop({
    uploadId: page.id,
    box: { x: 0.5, y: 0.5, width: 0.02, height: 0.02 },
  });
  const payload = await response.json();
  assert.equal(response.status, 400);
  assert.equal(payload.error.code, 'crop_too_small');
});

test('a long thin region is read as text, not a photo', async () => {
  const page = await uploadPage();
  const response = await crop({
    uploadId: page.id,
    box: { x: 0.05, y: 0.5, width: 0.9, height: 0.06 },
  });
  const payload = await response.json();
  assert.equal(response.status, 400);
  assert.equal(payload.error.code, 'crop_aspect');
});

test('an unknown page and an unauthenticated caller are both refused', async () => {
  const missing = await crop({
    uploadId: 'u-not-a-real-page',
    box: { x: 0.2, y: 0.2, width: 0.3, height: 0.3 },
  });
  assert.equal(missing.status, 404);

  const anonymous = await crop(
    { uploadId: 'u-anything', box: { x: 0.2, y: 0.2, width: 0.3, height: 0.3 } },
    'not-a-token',
  );
  assert.equal(anonymous.status, 401);
});

test('a malformed box is rejected field by field', async () => {
  const page = await uploadPage();
  const response = await crop({ uploadId: page.id, box: { x: 2, y: 0.2, width: 0, height: 0.3 } });
  const payload = await response.json();
  assert.equal(response.status, 400);
  assert.equal(payload.error.code, 'validation_failed');
  const fields = payload.error.details.map((detail) => detail.field).sort();
  assert.deepEqual(fields, ['box.width', 'box.x']);
});

test('boxToPixels clamps a box that runs off the page', () => {
  const fit = boxToPixels({ x: 0.9, y: 0.9, width: 0.4, height: 0.4 }, { width: 1000, height: 1000 });
  assert.equal(fit.ok, true);
  assert.ok(fit.rect.left + fit.rect.width <= 1000);
  assert.ok(fit.rect.top + fit.rect.height <= 1000);
});

test('boxToPixels refuses a box that misses the page entirely', () => {
  const fit = boxToPixels({ x: 1, y: 1, width: 0.2, height: 0.2 }, { width: 800, height: 800 });
  assert.deepEqual(fit, { ok: false, reason: 'outside_page' });
});

test('boxToPixels refuses nonsense without throwing', () => {
  assert.equal(boxToPixels(null, { width: 10, height: 10 }).reason, 'invalid_box');
  assert.equal(
    boxToPixels({ x: 'a', y: 0, width: 0.1, height: 0.1 }, { width: 10, height: 10 }).reason,
    'invalid_box',
  );
  assert.equal(
    boxToPixels({ x: 0, y: 0, width: 0, height: 0.1 }, { width: 10, height: 10 }).reason,
    'invalid_box',
  );
});
