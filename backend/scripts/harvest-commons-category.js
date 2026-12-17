'use strict';

/**
 * Tops up one pool type from Wikimedia Commons categories (the search API is
 * sometimes busy, category listings are a separate path).
 *
 *   node scripts/harvest-commons-category.js coffee Category:Coffee
 *
 * Only files whose licence allows reuse are kept, and each one is recorded in
 * public/images/pool/manifest.json with its page, licence and author.
 */

const fs = require('fs');
const path = require('path');
const { execFileSync } = require('child_process');

const ROOT = path.join(__dirname, '..');
const POOL = path.join(ROOT, 'public', 'images', 'pool');
const MANIFEST = path.join(POOL, 'manifest.json');
const UA = 'MadarFoodDemoBot/1.0 (https://madar.food; demo-data@madar.food) curl/8';
const API = 'https://commons.wikimedia.org/w/api.php';
const ALLOWED = /^(cc0|cc by|cc by-sa|public domain|pd)/i;

const [type, ...categories] = process.argv.slice(2);
if (!type || categories.length === 0) {
  console.error('usage: harvest-commons-category.js <type> <Category:Name> ...');
  process.exit(2);
}

const strip = (html) => String(html ?? '').replace(/<[^>]+>/g, '').replace(/\s+/g, ' ').trim();
const get = (url) => JSON.parse(execFileSync('curl', ['-sL', '-m', '45', '-A', UA, url], { encoding: 'utf8' }));

function listCategory(category, limit) {
  const url =
    API +
    '?action=query&format=json&generator=categorymembers&gcmtitle=' +
    encodeURIComponent(category) +
    '&gcmtype=file&gcmlimit=' +
    limit +
    '&prop=imageinfo&iiprop=url|extmetadata|size&iiurlwidth=900';
  const body = get(url);
  return Object.values(body?.query?.pages ?? {})
    .map((page) => {
      const info = (page.imageinfo ?? [])[0];
      if (!info) return null;
      const meta = info.extmetadata ?? {};
      return {
        title: page.title,
        licence: strip(meta.LicenseShortName?.value),
        author: strip(meta.Artist?.value) || 'unknown',
        page: info.descriptionurl,
        thumb: info.thumburl,
        width: info.width,
      };
    })
    .filter((row) => row && row.thumb && ALLOWED.test(row.licence) && row.width >= 500);
}

function main() {
  const target = Number(process.env.PER_TYPE ?? 10);
  const manifest = JSON.parse(fs.readFileSync(MANIFEST, 'utf8'));
  const dir = path.join(POOL, type);
  fs.mkdirSync(dir, { recursive: true });
  const rows = manifest.types[type] ?? [];
  const seen = new Set(rows.map((row) => row.title));
  let added = rows.filter((row) => row.source === 'wikimedia').length;

  for (const category of categories) {
    if (added >= target) break;
    let found = [];
    try {
      found = listCategory(category, 40);
    } catch (error) {
      console.log(category, 'failed:', error.message.slice(0, 90));
      continue;
    }
    for (const item of found) {
      if (added >= target) break;
      if (seen.has(item.title)) continue;
      seen.add(item.title);
      const name = 'commons-' + (rows.length + 1) + '.jpg';
      const file = path.join(dir, name);
      try {
        execFileSync('curl', ['-sL', '-m', '60', '-A', UA, '-o', file, item.thumb]);
        if (!fs.existsSync(file) || fs.statSync(file).size < 4000) continue;
      } catch (error) {
        continue;
      }
      rows.push({ file: name, source: 'wikimedia', title: item.title, licence: item.licence, author: item.author, page: item.page });
      added += 1;
    }
    console.log(category, 'added now', added);
  }

  manifest.types[type] = rows;
  manifest.generatedAt = new Date().toISOString();
  fs.writeFileSync(MANIFEST, JSON.stringify(manifest, null, 2));
  console.log(type, 'total', rows.length);
}

main();
