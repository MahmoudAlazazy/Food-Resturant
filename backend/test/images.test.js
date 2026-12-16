'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');

const seed = require('../src/seed/data');
const config = require('../src/config');

const publicRoot = path.join(__dirname, '..', 'public', 'images');
const prefix = `${config.publicBaseUrl}/images/`;

function fileFor(url) {
  assert.ok(
    url.startsWith(prefix),
    `image url is not served by this api: ${url}`,
  );
  return path.join(publicRoot, url.slice(prefix.length));
}

test('every seeded image url is served from the api itself', () => {
  const urls = [
    ...seed.dishes.map((dish) => dish.image),
    ...seed.restaurants.map((restaurant) => restaurant.image),
    ...seed.offers.map((offer) => offer.image),
    seed.profile.avatar,
  ];

  assert.equal(urls.length, 32);
  for (const url of urls) {
    const file = fileFor(url);
    assert.ok(fs.existsSync(file), `missing image file for ${url}`);
    assert.ok(fs.statSync(file).size > 1000, `image looks empty: ${url}`);
  }
});

test('no seeded image points at a domain this api does not serve', () => {
  const urls = [
    ...seed.dishes.map((dish) => dish.image),
    ...seed.restaurants.map((restaurant) => restaurant.image),
    ...seed.offers.map((offer) => offer.image),
    seed.profile.avatar,
  ];

  for (const url of urls) {
    assert.ok(!url.includes('images.madar.food'), `dead host still used: ${url}`);
  }
});
