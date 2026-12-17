'use strict';

/**
 * Rebuilds one pool type from Wikimedia Commons categories, keeping only files
 * whose title actually names the food and dropping the ones that do not (a
 * mango on a tree is not a glass of mango juice).
 *
 *   node scripts/refill-pool-type.js drinks "Category:Orange juice" ...
 *
 * Positive and negative words are per type, see KEYWORDS. Every kept file is
 * recorded in the manifest with its page, licence and author.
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

const KEYWORDS = {
  drinks: {
    want: /juice|juices|lemonade|smoothie|shake|drink|nectar|cocktail/i,
    avoid: /tree|plant|orchard|market|fruit stand|man |woman |boy |girl |people|person|hand|field|farm|raw|seed|leaves|harvest|shop|vendor|portrait/i,
  },
  coffee: {
    want: /coffee|espresso|cappuccino|latte|mocha|cup/i,
    avoid: /man |woman |boy |girl |people|person|portrait|historic|19th|black and white|plant|tree|bean|roaster|farm|shop sign/i,
  },
  dessert: {
    want: /cake|baklava|kunafa|knafeh|pudding|dessert|sweet|tiramisu|cheesecake|pie|brownie|cookie/i,
    avoid: /man |woman |boy |girl |people|person|portrait|shop|factory|ingredient|raw|dough/i,
  },
  seafood: {
    want: /fish|shrimp|prawn|seafood|calamari|squid|grilled|fried|plate|dish/i,
    avoid: /man |woman |boy |girl |people|person|portrait|aquarium|underwater|market|boat|fisherman|raw|alive|living/i,
  },
  fried: {
    want: /fried chicken|chicken wings|wings|nuggets|drumstick|fried/i,
    avoid: /man |woman |boy |girl |people|person|portrait|beer|shop|logo|sign|raw|alive|farm|market/i,
  },
};

const [type, ...categories] = process.argv.slice(2);
if (!type || categories.length === 0) {
  console.error('usage: refill-pool-type.js <type> <Category:Name> ...');
  process.exit(2);
}
const rule = KEYWORDS[type] ?? { want: /./, avoid: /$^/ };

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
  const append = process.env.APPEND === '1';
  if (!append) {
    fs.rmSync(dir, { recursive: true, force: true });
    fs.mkdirSync(dir, { recursive: true });
  } else {
    fs.mkdirSync(dir, { recursive: true });
  }
  const kept = append
    ? (manifest.types[type] ?? []).filter((row) => fs.existsSync(path.join(dir, row.file)))
    : [];
  const seen = new Set(kept.map((row) => row.title));
  for (const category of categories) {
    if (kept.length >= target) break;
    let found = [];
    try {
      found = listCategory(category, 50);
    } catch (error) {
      console.log(category, 'failed:', error.message.slice(0, 80));
      continue;
    }
    for (const item of found) {
      if (kept.length >= target) break;
      const title = item.title;
      if (seen.has(title)) continue;
      if (!rule.want.test(title) || rule.avoid.test(title)) continue;
      seen.add(title);
      let slot = kept.length + 1;
      while (fs.existsSync(path.join(dir, 'commons-' + slot + '.jpg'))) slot += 1;
      const name = 'commons-' + slot + '.jpg';
      const file = path.join(dir, name);
      try {
        execFileSync('curl', ['-sL', '-m', '60', '-A', UA, '-o', file, item.thumb]);
        if (!fs.existsSync(file) || fs.statSync(file).size < 4000) continue;
      } catch (error) {
        continue;
      }
      kept.push({ file: name, source: 'wikimedia', title, licence: item.licence, author: item.author, page: item.page });
    }
    console.log(category, 'kept so far', kept.length);
  }
  manifest.types[type] = kept;
  manifest.generatedAt = new Date().toISOString();
  fs.writeFileSync(MANIFEST, JSON.stringify(manifest, null, 2));
  console.log(type, 'total', kept.length);
}

main();
