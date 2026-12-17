'use strict';

/**
 * Promotes chosen staged candidates into a pool folder and rewrites that
 * folder's manifest entries, so every file keeps its source, licence and author.
 *
 *   node scripts/promote-photos.js drinks 3 5 15 18 19 20 23 24 2 16
 */

const fs = require('fs');
const path = require('path');

const ROOT = path.join(__dirname, '..');
const POOL = path.join(ROOT, 'public', 'images', 'pool');
const STAGE = path.join(ROOT, 'public', 'images', 'staging');
const MANIFEST = path.join(POOL, 'manifest.json');

const [type, ...picks] = process.argv.slice(2);
if (!type || picks.length === 0) {
  console.error('usage: promote-photos.js <type> <candidate numbers...>');
  process.exit(2);
}

const staged = JSON.parse(fs.readFileSync(path.join(STAGE, type, 'candidates.json'), 'utf8'));
const manifest = JSON.parse(fs.readFileSync(MANIFEST, 'utf8'));
const dir = path.join(POOL, type);
fs.mkdirSync(dir, { recursive: true });

const append = process.env.APPEND === '1';
// clear the old files of this type unless we are adding to the folder
if (!append) {
  for (const row of manifest.types[type] ?? []) {
    fs.rmSync(path.join(dir, row.file), { force: true });
  }
}

const rows = append ? (manifest.types[type] ?? []) : [];
picks.forEach((pick, index) => {
  const candidate = staged.find((row) => row.file === 'cand-' + pick + '.jpg');
  if (!candidate) {
    console.log('no candidate', pick);
    return;
  }
  const name = 'photo-' + (rows.length + 1) + '.jpg';
  fs.copyFileSync(path.join(STAGE, type, candidate.file), path.join(dir, name));
  rows.push({
    file: name,
    source: candidate.source,
    title: candidate.title,
    licence: candidate.licence,
    author: candidate.author,
    page: candidate.page,
  });
});

manifest.types[type] = rows;
manifest.generatedAt = new Date().toISOString();
fs.writeFileSync(MANIFEST, JSON.stringify(manifest, null, 2));
console.log(type, 'now has', rows.length, 'photos');
