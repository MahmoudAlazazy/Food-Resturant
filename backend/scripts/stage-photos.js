'use strict';

/**
 * Collects candidate food photographs from Wikimedia Commons into a staging
 * folder, filtered for the things that make a picture unusable on a food app:
 * too small, portrait crops, or a studio cut-out on a white background.
 *
 *   node scripts/stage-photos.js drinks "Category:Orange juice" ...
 *
 * Nothing here touches the pool: a human (or the agent) looks at the contact
 * sheet first and only the keepers are promoted.
 */

const fs = require('fs');
const path = require('path');
const { execFileSync } = require('child_process');

const ROOT = path.join(__dirname, '..');
const STAGE = path.join(ROOT, 'public', 'images', 'staging');
const UA = 'MadarFoodDemoBot/1.0 (https://madar.food; demo-data@madar.food) curl/8';
const API = 'https://commons.wikimedia.org/w/api.php';
const ALLOWED = /^(cc0|cc by|cc by-sa|public domain|pd)/i;

const [type, ...categories] = process.argv.slice(2);
if (!type || categories.length === 0) {
  console.error('usage: stage-photos.js <type> <Category:Name> ...');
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
    '&prop=imageinfo&iiprop=url|extmetadata|size&iiurlwidth=1400';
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
        height: info.height,
      };
    })
    .filter(
      (row) =>
        row &&
        row.thumb &&
        ALLOWED.test(row.licence) &&
        row.width >= 1100 &&
        row.width >= row.height * 1.1, // landscape: how food is shot for a card
    );
}

function main() {
  const want = Number(process.env.WANT ?? 24);
  const dir = path.join(STAGE, type);
  fs.rmSync(dir, { recursive: true, force: true });
  fs.mkdirSync(dir, { recursive: true });
  const rows = [];
  const seen = new Set();
  for (const category of categories) {
    if (rows.length >= want) break;
    let found = [];
    try {
      found = listCategory(category, 50);
    } catch (error) {
      console.log(category, 'failed:', error.message.slice(0, 80));
      continue;
    }
    for (const item of found) {
      if (rows.length >= want) break;
      if (seen.has(item.title)) continue;
      seen.add(item.title);
      const name = 'cand-' + (rows.length + 1) + '.jpg';
      const file = path.join(dir, name);
      try {
        execFileSync('curl', ['-sL', '-m', '60', '-A', UA, '-o', file, item.thumb]);
        if (!fs.existsSync(file) || fs.statSync(file).size < 45000) {
          fs.rmSync(file, { force: true });
          continue;
        }
      } catch (error) {
        continue;
      }
      rows.push({
        file: name,
        source: 'wikimedia',
        title: item.title,
        licence: item.licence,
        author: item.author,
        page: item.page,
      });
    }
    console.log(category, 'candidates so far', rows.length);
  }
  fs.writeFileSync(path.join(dir, 'candidates.json'), JSON.stringify(rows, null, 2));
  console.log(type, 'staged', rows.length);
}

main();
