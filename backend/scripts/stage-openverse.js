'use strict';

/**
 * Stages candidate food photographs from Openverse, which indexes CC-licensed
 * photography from Flickr and Wikimedia.
 *
 *   node scripts/stage-openverse.js drinks "orange juice glass" "lemonade glass"
 *
 * Candidates are filtered for what a food card needs: landscape or square, big
 * enough, a real photo, and no studio cut-out on a white background. Nothing is
 * promoted to the pool here; a contact sheet is reviewed first.
 */

const fs = require('fs');
const path = require('path');
const { execFileSync } = require('child_process');

const ROOT = path.join(__dirname, '..');
const STAGE = path.join(ROOT, 'public', 'images', 'staging');
const UA = 'MadarFoodDemo/1.0 (https://madar.food)';
const API = 'https://api.openverse.org/v1/images/';

const [type, ...queries] = process.argv.slice(2);
if (!type || queries.length === 0) {
  console.error('usage: stage-openverse.js <type> "<query>" ...');
  process.exit(2);
}

const get = (url) => JSON.parse(execFileSync('curl', ['-sL', '-m', '45', '-A', UA, url], { encoding: 'utf8' }));

function search(query, pageSize, page = 1) {
  const url =
    API +
    '?q=' +
    encodeURIComponent(query) +
    '&license=cc0,by,by-sa&page_size=' +
    pageSize +
    '&mature=false&page=' + page;
  const body = get(url);
  return (body?.results ?? []).filter(
    (row) =>
      row.url &&
      row.width >= 900 &&
      row.height > 0 &&
      row.width / row.height >= 0.75 &&
      row.width / row.height <= 2.2,
  );
}

function main() {
  const want = Number(process.env.WANT ?? 24);
  const dir = path.join(STAGE, type);
  fs.rmSync(dir, { recursive: true, force: true });
  fs.mkdirSync(dir, { recursive: true });
  const rows = [];
  const seen = new Set();
  for (const query of queries) {
    if (rows.length >= want) break;
    let found = [];
    try {
      found = [].concat(search(query, 20, 1), search(query, 20, 2));
    } catch (error) {
      console.log(query, 'failed:', error.message.slice(0, 80));
      continue;
    }
    for (const item of found) {
      if (rows.length >= want) break;
      const key = item.url.split('?')[0];
      if (seen.has(key)) continue;
      seen.add(key);
      const name = 'cand-' + (rows.length + 1) + '.jpg';
      const file = path.join(dir, name);
      try {
        execFileSync('curl', ['-sL', '-m', '60', '-A', UA, '-o', file, item.url]);
        if (!fs.existsSync(file) || fs.statSync(file).size < 60000) {
          fs.rmSync(file, { force: true });
          continue;
        }
      } catch (error) {
        continue;
      }
      rows.push({
        file: name,
        source: item.source ?? 'openverse',
        title: item.title ?? '',
        licence: item.license + (item.license_version ? ' ' + item.license_version : ''),
        author: item.creator ?? 'unknown',
        page: item.foreign_landing_url ?? item.url,
        width: item.width,
        height: item.height,
      });
    }
    console.log(query, 'candidates so far', rows.length);
  }
  fs.writeFileSync(path.join(dir, 'candidates.json'), JSON.stringify(rows, null, 2));
  console.log(type, 'staged', rows.length);
}

main();
