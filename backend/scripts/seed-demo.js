'use strict';

/**
 * Loads a realistic demo dataset into the live database.
 *
 *   npm run seed:demo            add the demo data (skips if it is already there)
 *   npm run seed:demo -- --wipe  remove the demo data, then add it again
 *
 * It writes straight to Postgres in batches, not through the API, so it takes
 * seconds instead of thousands of requests. The running API holds the catalog
 * in memory, so restart the service afterwards for it to pick the data up.
 *
 * Nothing here touches the seeded catalog or the four demo merchants: every row
 * it writes is prefixed (demo-user-, demo-merchant-, demo-review-, demo-photo-),
 * which is also what makes the wipe and the re-run safe.
 *
 * Product photos are a pool of real photographs committed under
 * public/images/pool, typed by food kind and referenced by many products and
 * covers, so storage stays bounded and no dish borrows another kind's picture.
 */

const fs = require('node:fs');
const path = require('node:path');
const db = require('../src/db/pool');
const passwordService = require('../src/services/password.service');

const CUSTOMER_COUNT = 1000;
const MERCHANT_COUNT = 700;
const REVIEWS_MIN = 5;
const REVIEWS_MAX = 40;
// Order history. Enough that the popular-dishes ranking has real demand behind
// it, small enough that the API still answers in milliseconds.
const ORDER_COUNT = 3000;
const CUSTOMER_PASSWORD = process.env.DEMO_PASSWORD ?? 'MadarFood2026!';
const MERCHANT_PASSWORD = 'strongpass123';

// ---------------------------------------------------------------- randomness

/** Deterministic PRNG, so two runs of the seed produce the same shop. */
function makeRandom(seed) {
  let state = seed >>> 0;
  return () => {
    state = (state + 0x6d2b79f5) >>> 0;
    let t = state;
    t = Math.imul(t ^ (t >>> 15), t | 1);
    t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

const random = makeRandom(20261217);
const int = (min, max) => min + Math.floor(random() * (max - min + 1));
const pick = (list) => list[Math.floor(random() * list.length)];
const chance = (percent) => random() * 100 < percent;

// ---------------------------------------------------------------- photo pool

/** A small RGB PNG encoder: no dependencies, works anywhere Node runs. */
/**
 * The photo pool is typed: every picture belongs to a food type and a dish only
 * ever draws from its own type, so a juice never shows a pizza. The pictures are
 * real photographs committed under public/images/pool, each one listed with its
 * source and licence in public/images/pool/manifest.json.
 */
const POOL_DIR = path.join(__dirname, '..', 'public', 'images', 'pool');
const POOL_MANIFEST = JSON.parse(fs.readFileSync(path.join(POOL_DIR, 'manifest.json'), 'utf8'));

/** Pool folders a menu section type maps onto when the name differs. */
const POOL_ALIAS = { koshary: 'egyptian', sweets: 'dessert' };

const POOL_FILES = Object.fromEntries(
  Object.entries(POOL_MANIFEST.types)
    .filter(([, rows]) => rows.length > 0)
    .map(([type, rows]) => [type, rows.map((row) => row.file)]),
);

/** Which photo type each menu section draws from. */
const CATEGORY_TYPE = {
  'المشويات': 'grill',
  'الساندوتشات': 'shawarma',
  'المقبلات': 'salad',
  'الكشري': 'koshary',
  'المصري': 'koshary',
  'المحاشي': 'koshary',
  'البيتزا': 'pizza',
  'الباستا': 'pasta',
  'الإضافات': 'pizza',
  'البرجر': 'burger',
  'البطاطس': 'burger',
  'الشاورما': 'shawarma',
  'العصائر': 'drinks',
  'الأسماك': 'seafood',
  'الجمبري': 'seafood',
  'الحلويات الشرقي': 'sweets',
  'الحلويات الغربي': 'dessert',
  'المشروبات': 'coffee',
  'السموذي': 'drinks',
  'الوجبات الخفيفة': 'dessert',
};

/** Every picture of one type, so a dish only ever draws from its own kind. */
const photosOfType = (type) => {
  const dir = POOL_FILES[type] ? type : POOL_ALIAS[type] ?? 'grill';
  return POOL_FILES[dir].map((file) => ({ dir, file }));
};

// ---------------------------------------------------------------- the data

const FIRST_NAMES = [
  'Ahmed', 'Mohamed', 'Mahmoud', 'Mostafa', 'Omar', 'Youssef', 'Karim', 'Hassan', 'Hussein', 'Ali',
  'Tarek', 'Sherif', 'Amr', 'Khaled', 'Sayed', 'Ibrahim', 'Hany', 'Wael', 'Mina', 'Bishoy',
  'Mona', 'Sara', 'Nour', 'Yasmin', 'Dina', 'Heba', 'Aya', 'Menna', 'Rana', 'Shaimaa',
  'Fatma', 'Asmaa', 'Marwa', 'Nada', 'Salma', 'Reem', 'Doaa', 'Esraa', 'Hala', 'Nourhan',
];

const FAMILY_NAMES = [
  'Mostafa', 'Abdelrahman', 'El-Sayed', 'Ibrahim', 'Fahmy', 'Shawky', 'Zaki', 'Kamal', 'Said', 'Hassan',
  'Abdelaziz', 'El-Masry', 'Farag', 'Soliman', 'Ragab', 'Tawfik', 'Sabry', 'Gaber', 'Hegazy', 'Nassar',
  'El-Sharkawy', 'Mansour', 'Abdelhady', 'Salem', 'Ramadan', 'Fathy', 'Othman', 'Ezzat', 'Helal', 'Badawy',
];

const MERCHANT_NAME = [
  'البركة', 'الأمانة', 'الشبراوي', 'أبو طارق', 'الطيب', 'الحاتي', 'الدهان', 'الرزق', 'النيل', 'المدينة',
  'الأسمر', 'السيد', 'الفارس', 'الجندي', 'العمدة', 'أبو حمد', 'الكبير', 'الشامي', 'البدوي', 'النجمة',
  'الصفا', 'الحرمين', 'الواحة', 'الزيتون', 'البستان', 'الشمس', 'الريان', 'الأصيل', 'الخير', 'السلام',
];

const STREETS = [
  'شارع الجمهورية', 'شارع النيل', 'شارع الجيش', 'شارع بورسعيد', 'شارع المحطة',
  'شارع ٢٣ يوليو', 'شارع سعد زغلول', 'شارع الحرية', 'شارع الثورة', 'شارع الأزهر',
  'شارع الجلاء', 'شارع صلاح سالم', 'شارع الأهرام', 'شارع فيصل', 'شارع رمسيس',
];

const AREAS = [
  'المهندسين', 'الدقي', 'المعادي', 'مدينة نصر', 'شبرا', 'الهرم', 'فيصل', 'الزمالك', 'مصر الجديدة',
  'المنصورة', 'الزقازيق', 'طنطا', 'الإسكندرية', 'سوهاج', 'أسيوط', 'المنيا', 'بنها', 'بورسعيد',
];

/** Eight kitchens, each with its own categories and its own dish pool. */
const CUISINES = [
  {
    key: 'grill',
    cuisine: 'Grill',
    prefix: 'مشويات',
    categories: ['المشويات', 'الساندوتشات', 'المقبلات'],
    dishes: [
      ['كباب وكفتة', 220, 'كباب بلدي وكفتة مشوية على الفحم مع أرز بالشعرية'],
      ['ريش ضاني', 320, 'ريش ضاني طرية متبلة ومشوية على الفحم'],
      ['شيش طاووق', 180, 'مكعبات فراخ متبلة مع صوص الثوم'],
      ['حمام محشي', 260, 'حمام محشي أرز بالكبد والقوانص'],
      ['فراخ مشوية', 170, 'نص فرخة مشوية مع توست وصوص'],
      ['سجق شرقي', 140, 'سجق بلدي بالطماطم والفلفل'],
      ['طرب', 190, 'طرب مشوي على الفحم مع بصل وطماطم'],
      ['كفتة داود باشا', 240, 'كفتة بالصوص والطماطم مع أرز'],
    ],
  },
  {
    key: 'koshary',
    cuisine: 'Egyptian',
    prefix: 'كشري',
    categories: ['الكشري', 'المصري', 'المحاشي'],
    dishes: [
      ['كشري وسط', 45, 'أرز ومكرونة وعدس مع صوص وشطة وبصل مقرمش'],
      ['كشري كبير', 60, 'نفس الطبق بحجم أكبر مع بصل زيادة'],
      ['كشري سبيشال', 85, 'كشري مع حمص وكبدة وبصل مقرمش'],
      ['فول مدمس', 30, 'فول بالزيت والليمون والطحينة'],
      ['طعمية', 25, 'أربع قطع طعمية طازة'],
      ['ملوخية بالفراخ', 150, 'ملوخية بالمرقة والفراخ مع أرز'],
      ['محشي كرنب', 90, 'محشي كرنب بالخلطة المصرية'],
      ['مسقعة', 110, 'باذنجان بالباشاميل واللحمة المفرومة'],
      ['فتة', 130, 'فتة باللحمة والصوص والخل'],
    ],
  },
  {
    key: 'pizza',
    cuisine: 'Pizza',
    prefix: 'بيتزا',
    categories: ['البيتزا', 'الباستا', 'الإضافات'],
    dishes: [
      ['بيتزا مارجريتا', 140, 'صلصة طماطم وموتزاريلا وريحان'],
      ['بيتزا سجق', 175, 'سجق شرقي وموتزاريلا وفلفل'],
      ['بيتزا فراخ رانش', 190, 'فراخ مشوية وصوص رانش وذرة'],
      ['بيتزا سيفود', 210, 'جمبري وكاليماري وصوص أبيض'],
      ['باستا الفريدو', 165, 'باستا بصوص كريمي ومشروم'],
      ['باستا أرابياتا', 145, 'صوص طماطم حار وثوم'],
      ['ليزانيا لحم', 195, 'طبقات باستا باللحمة المفرومة والباشاميل'],
      ['خبز بالثوم', 60, 'خبز محمص بالزبدة والثوم والبقدونس'],
    ],
  },
  {
    key: 'burger',
    cuisine: 'Burgers',
    prefix: 'مطعم',
    categories: ['البرجر', 'الساندوتشات', 'البطاطس'],
    dishes: [
      ['برجر لحم كلاسيك', 120, 'قرص لحم وشيدر وخس وصوص البيت'],
      ['دوبل تشيز برجر', 165, 'قرصين لحم وشيدر مضاعف ومخلل'],
      ['برجر فراخ كرسبي', 140, 'فيليه فراخ مقرمش وكول سلو'],
      ['زنجر برجر', 150, 'فراخ حار مقرمش مع مايونيز حار'],
      ['برجر مشروم', 155, 'صوص مشروم وشيدر وقرص لحم'],
      ['بطاطس مقلية', 40, 'بطاطس طازة مقرمشة'],
      ['بطاطس بالجبنة', 65, 'بطاطس بصوص الشيدر السايح'],
      ['أصابع فراخ', 90, 'أصابع فراخ بالبقسماط مع صوص'],
    ],
  },
  {
    key: 'shawarma',
    cuisine: 'Shawarma',
    prefix: 'شاورما',
    categories: ['الشاورما', 'الساندوتشات', 'العصائر'],
    dishes: [
      ['شاورما فراخ', 85, 'شاورما فراخ بالصوص والمخلل في خبز بلدي'],
      ['شاورما لحم', 110, 'شاورما لحم بالطحينة والمخلل'],
      ['شاورما سبيشال', 140, 'شاورما فراخ بجبنة وصوص خاص'],
      ['صحن شاورما', 180, 'شاورما على صحن مع بطاطس وسلطة'],
      ['حواوشي', 75, 'لحمة مفرومة في العجين مع الفلفل'],
      ['شاورما بطاطس', 45, 'شاورما نباتي بالبطاطس والصوص'],
      ['عصير مانجو', 55, 'مانجو طازة باللبن'],
      ['ليمون نعناع', 35, 'ليمون طازة مع نعناع ومثلج'],
    ],
  },
  {
    key: 'sea',
    cuisine: 'Seafood',
    prefix: 'أسماك',
    categories: ['الأسماك', 'الجمبري', 'المقبلات'],
    dishes: [
      ['سمك بلطي مشوي', 220, 'سمك بلطي مشوي بالردة والليمون'],
      ['سمك قشر بياض', 260, 'قشر بياض مقلي أو مشوي مع رز'],
      ['جمبري مقلي', 340, 'جمبري مقلي بالبقسماط مع صوص'],
      ['كاليماري', 280, 'كاليماري مقرمش مع صوص الثوم'],
      ['سيادية', 190, 'سمك سيادية بصوص الطحينة والليمون'],
      ['سلطة خضراء', 40, 'خيار وطماطم وجرجير بالليمون'],
      ['بابا غنوج', 45, 'باذنجان مشوي بالطحينة والثوم'],
      ['رز صيادية', 60, 'رز بصوص الصيادية والبصل المحمر'],
    ],
  },
  {
    key: 'sweets',
    cuisine: 'Desserts',
    prefix: 'حلويات',
    categories: ['الحلويات الشرقي', 'الحلويات الغربي', 'المشروبات'],
    dishes: [
      ['كنافة بالكريمة', 90, 'كنافة طازة بالكريمة والقشطة'],
      ['بسبوسة', 55, 'بسبوسة بالسمن البلدي والقطر'],
      ['أم علي', 75, 'أم علي باللبن والمكسرات'],
      ['رز بلبن', 45, 'رز بلبن بالقرفة'],
      ['تشيز كيك', 95, 'تشيز كيك بالفراولة'],
      ['مولتن كيك', 110, 'كيك شوكولاتة سايح'],
      ['قهوة تركي', 30, 'قهوة تركي على الرمل'],
      ['شاي بالنعناع', 20, 'شاي مصري طازة بالنعناع'],
    ],
  },
  {
    key: 'juice',
    cuisine: 'Juices',
    prefix: 'عصائر',
    categories: ['العصائر', 'السموذي', 'الوجبات الخفيفة'],
    dishes: [
      ['عصير برتقال', 45, 'برتقال طازة معصور'],
      ['عصير فراولة', 55, 'فراولة طازة باللبن'],
      ['عصير قصب', 30, 'قصب طازة مثلج'],
      ['سموذي مانجو', 65, 'مانجو وزبادي وعسل'],
      ['سموذي أفوكادو', 75, 'أفوكادو ولبن وعسل'],
      ['كريب نوتيلا', 85, 'كريب بالنوتيلا والبندق'],
      ['وافل شوكولاتة', 90, 'وافل طازة بصوص الشوكولاتة'],
      ['سلطة فواكه', 70, 'فواكه موسمية مقطعة'],
    ],
  },
];

const REVIEW_COMMENTS = [
  'الأكل تحفة بجد',
  'التوصيل كان سريع جدًا',
  'الطعم زي ما هو، مش متغير',
  'شكرًا على السرعة والاهتمام',
  'الكمية قليلة شوية بالنسبة للسعر',
  'نظافة ممتازة والتغليف محترم',
  'أفضل كشري جربته في المدينة',
  'الأسعار معقولة والطعم حلو',
  'طلبت تاني وكنت مبسوط',
  'الأكل وصل سخن',
  'الخدمة محترمة والمطعم نضيف',
  'الطلب اتأخر شوية بس الطعم عوّض',
  'حبيت الصوص جدًا',
  'محتاجين يزوّدوا الكمية',
  'أول مرة أطلب وهطلب تاني',
  'الريحة والشكل زي المحل بالظبط',
  'ممتاز بالنسبة للسعر',
  'الحلويات عندهم تحفة',
  'المشويات مشوية على الفحم فعلاً',
  'التعامل راقي جدًا',
  'الأسماك طازة وطعمها حلو',
  'البيتزا مقرمشة وجبنة كتير',
  'الأوردر ناقص صنف صغير',
  'بقالي سنين بطلب منهم',
  'التغليف ممكن يبقى أحسن',
  'طعم البيت بالظبط',
  'السعر مبالغ فيه شوية',
  'التوصيل في الوقت المحدد',
  'أكل نضيف وطعمه ثابت',
  'بجد تسلم إيد الشيف',
];

const CUSTOMER_PREFIX = ['010', '011', '012', '015'];

function phone() {
  return `+20 ${pick(CUSTOMER_PREFIX)} ${int(1000, 9999)} ${int(1000, 9999)}`;
}

function slug(value) {
  return String(value)
    .toLowerCase()
    .replace(/&/g, ' ')
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-+|-+$/g, '');
}

// ---------------------------------------------------------------- the writer

/** Inserts rows in batches; every table here has a fixed column list. */
async function insertRows(client, table, columns, rows, { chunkSize = 400, casts = {} } = {}) {
  const perRow = columns.length;
  for (let start = 0; start < rows.length; start += chunkSize) {
    const slice = rows.slice(start, start + chunkSize);
    const values = [];
    const params = [];
    slice.forEach((row, rowIndex) => {
      const placeholders = columns.map((column, columnIndex) => {
        const value = row[column];
        params.push(value !== null && typeof value === 'object' && !Buffer.isBuffer(value) && !(value instanceof Date)
          ? JSON.stringify(value)
          : value);
        const cast = casts[column];
        return cast ? `$${rowIndex * perRow + columnIndex + 1}::${cast}` : `$${rowIndex * perRow + columnIndex + 1}`;
      });
      values.push(`(${placeholders.join(', ')})`);
    });
    await client.query(
      `insert into ${table} (${columns.join(', ')}) values ${values.join(', ')}`,
      params,
    );
  }
}

const PHOTO_URL = (entry) =>
  `${process.env.PUBLIC_BASE_URL ?? 'https://madar-food-api.onrender.com'}/images/pool/${entry.dir}/${entry.file}`;

async function wipe(client) {
  const statements = [
    `delete from reviews where id like 'demo-review-%'`,
    `delete from dishes where id like 'demo-merchant-%'`,
    `delete from categories where id like 'demo-merchant-%'`,
    `delete from restaurants where id like 'demo-merchant-%'`,
    `delete from restaurant_accounts where id like 'demo-merchant-%'`,
    `delete from cart_items where user_id like 'demo-user-%'`,
    `delete from addresses where user_id like 'demo-user-%'`,
    `delete from payment_methods where user_id like 'demo-user-%'`,
    `delete from orders where user_id like 'demo-user-%'`,
    `delete from accounts where user_id like 'demo-user-%'`,
    `delete from users where id like 'demo-user-%'`,
    `delete from uploads where id like 'demo-photo-%'`,
  ];
  for (const sql of statements) {
    await client.query(sql);
  }
}

async function alreadySeeded(client) {
  const { rows } = await client.query(
    `select
       (select count(*) from restaurants where id like 'demo-merchant-%') as merchants,
       (select count(*) from users where id like 'demo-user-%') as customers,
       (select count(*) from reviews where id like 'demo-review-%') as reviews`,
  );
  const row = rows[0];
  return Number(row.merchants) + Number(row.customers) + Number(row.reviews) > 0;
}

async function nextPosition(client, table) {
  const { rows } = await client.query(
    `select coalesce(max(position), -1) + 1 as next from ${table}`,
  );
  return Number(rows[0].next);
}

/**
 * The merchants of the demo catalogue, with their menus, their logins and their
 * reviews. One function builds them for the first seed and for a top-up pass, so
 * a shop added later is generated by exactly the same rules as the ones before
 * it: a cuisine that matches its menu, a name that matches its cuisine, an
 * Egyptian address, and photographs handed out in menu order, one kind at a
 * time, so no two dishes in one menu share a picture until the pool runs out.
 */
async function buildMerchantRows({
  plan,
  positions,
  centers,
  governorateNamesAr,
  customerIds,
  merchantHash,
  usedNames,
}) {
  const restaurants = [];
  const categories = [];
  const dishes = [];
  const merchantAccounts = [];
  const reviews = [];
  const firstIndex = plan[0].index;

  for (const { index, cuisine, recentDays } of plan) {
    const seq = index - firstIndex;
    const restaurantId = `demo-merchant-${index}`;
    // The prefix comes from the cuisine, never from a separate pool: a shop
    // called "عصائر ..." must not open a shawarma menu.
    let name = `${cuisine.prefix} ${pick(MERCHANT_NAME)}`;
    if (usedNames.has(name)) name = `${name} - ${pick(AREAS)}`;
    let suffix = 2;
    while (usedNames.has(name)) {
      name = `${cuisine.prefix} ${pick(MERCHANT_NAME)} - ${pick(AREAS)} ${suffix}`;
      suffix += 1;
    }
    usedNames.add(name);

    const center = pick(centers);
    const area = pick(AREAS);
    // Pictures are handed out in order inside one restaurant: a dish only
    // draws from its own kind, and no two dishes in the same menu ever show
    // the same photograph until that kind's pool is used up.
    const photoTally = new Map();
    const nextPhoto = (type) => {
      const photos = photosOfType(type);
      const dir = photos[0].dir;
      const used = photoTally.get(dir) ?? 0;
      photoTally.set(dir, used + 1);
      return PHOTO_URL(photos[used % photos.length]);
    };
    const categoryCount = int(1, Math.min(3, cuisine.categories.length));
    const ownCategories = [];
    for (let c = 0; c < categoryCount; c += 1) {
      const categoryName = cuisine.categories[c];
      const categoryType = CATEGORY_TYPE[categoryName] ?? 'grill';
      const categoryId = `${restaurantId}-${slug(categoryName)}-${c + 1}`;
      ownCategories.push({ id: categoryId, name: categoryName, type: categoryType });
      categories.push({
        id: categoryId,
        restaurant_id: restaurantId,
        name: categoryName,
        position: positions.category + categories.length,
        data: {
          id: categoryId,
          name: categoryName,
          icon: 'food',
          image: nextPhoto(categoryType),
          description: '',
          isActive: true,
          restaurantId,
          cuisine: cuisine.cuisine,
          sortOrder: c,
        },
      });
    }

    const dishCount = int(8, 15);
    const dishIds = [];
    for (let d = 0; d < dishCount; d += 1) {
      const [dishName, basePrice, description] = cuisine.dishes[(d + index) % cuisine.dishes.length];
      const category = ownCategories[d % ownCategories.length];
      const dishId = `${restaurantId}-dish-${d + 1}`;
      const dishType = category.type;
      const priceEgp = Math.max(15, Math.round(basePrice * (0.85 + random() * 0.4)));
      const discountPercent = chance(20) ? pick([5, 10, 15, 20]) : 0;
      dishIds.push(dishId);
      dishes.push({
        id: dishId,
        restaurant_id: restaurantId,
        category_id: category.id,
        name: dishName,
        price_egp: priceEgp,
        position: positions.dish + dishes.length,
        data: {
          id: dishId,
          restaurantId,
          name: dishName,
          categoryId: category.id,
          priceEgp,
          oldPriceEgp: discountPercent > 0 ? Math.round(priceEgp / (1 - discountPercent / 100)) : null,
          rating: null,
          ratingCount: 0,
          description,
          image: nextPhoto(dishType),
          cuisine: cuisine.cuisine,
          isAvailable: chance(92),
          discountPercent,
          stockQuantity: int(5, 60),
          unit: 'Piece',
          isFeatured: chance(15),
          inStock: true,
          calories: int(120, 900),
          prepTimeMinutes: int(10, 35),
          tags: [],
          sortOrder: d,
        },
      });
    }

    const reviewCount = int(REVIEWS_MIN, REVIEWS_MAX);
    // One review per customer per restaurant, so the reviewers are distinct.
    const reviewers = [];
    const taken = new Set();
    while (reviewers.length < reviewCount) {
      const candidate = pick(customerIds);
      if (taken.has(candidate)) continue;
      taken.add(candidate);
      reviewers.push(candidate);
    }
    const reviewRows = [];
    let ratingTotal = 0;
    for (const userId of reviewers) {
      // Weighted towards a good experience, like a real marketplace.
      const roll = random() * 100;
      const rating = roll < 45 ? 5 : roll < 80 ? 4 : roll < 92 ? 3 : roll < 97 ? 2 : 1;
      ratingTotal += rating;
      reviewRows.push({ userId, rating });
    }
    const rating = Math.round((ratingTotal / reviewCount) * 10) / 10;

    restaurants.push({
      id: restaurantId,
      name,
      position: positions.restaurant + seq,
      data: {
        id: restaurantId,
        name,
        address: `${pick(STREETS)}، ${center.nameAr}، مبنى ${int(1, 40)}`,
        city: governorateNamesAr.get(center.governorateId) ?? center.nameAr,
        governorate: governorateNamesAr.get(center.governorateId) ?? center.nameAr,
        governorateId: center.governorateId,
        centerId: center.id,
        rating,
        ratingCount: reviewCount,
        deliveryFeeEgp: pick([0, 150, 200, 250, 300, 350]),
        deliveryMinutes: int(20, 60),
        deliveryTimeLabel: '',
        isOpen: chance(88),
        cuisine: cuisine.cuisine,
        image: nextPhoto(CATEGORY_TYPE[cuisine.categories[0]] ?? 'grill'),
        dishIds,
      },
    });
    restaurants[restaurants.length - 1].data.deliveryTimeLabel =
      `${restaurants[restaurants.length - 1].data.deliveryMinutes} min`;

    merchantAccounts.push({
      id: restaurantId,
      email: `demo-merchant-${index}@madar.test`,
      restaurant_id: restaurantId,
      position: positions.account + seq,
      data: {
        id: restaurantId,
        email: `demo-merchant-${index}@madar.test`,
        passwordHash: merchantHash,
        restaurantName: name,
        restaurantId,
        createdAt: new Date(
          Date.now() - int(recentDays ? 1 : 30, recentDays ?? 400) * 24 * 3600 * 1000,
        ).toISOString(),
      },
    });

    // The reviews of this merchant, dated across the last four months.
    const window = Math.max(1, recentDays ?? 120);
    for (const review of reviewRows) {
      const createdAt = new Date(Date.now() - int(1, window) * 24 * 3600 * 1000).toISOString();
      const id = `demo-review-${restaurantId}-${review.userId}`;
      const comment = chance(70) ? pick(REVIEW_COMMENTS) : '';
      reviews.push({
        id,
        restaurant_id: restaurantId,
        user_id: review.userId,
        rating: review.rating,
        comment,
        position: 0,
        created_at: createdAt,
        data: { id, restaurantId, userId: review.userId, rating: review.rating, comment, createdAt },
      });
    }
  }

  return { restaurants, categories, dishes, merchantAccounts, reviews };
}

/** The first seed: the eight cuisines in turn, so every one of them exists. */
function roundRobinPlan(count) {
  const plan = [];
  for (let index = 1; index <= count; index += 1) {
    plan.push({ index, cuisine: CUISINES[index % CUISINES.length] });
  }
  return plan;
}

/**
 * A top-up pass: the mix a real marketplace carries. Shawarma, Egyptian and
 * grill shops are what most people order from, seafood and juices are the
 * minority, so a weighted draw gives the categories page counts that are not
 * all the same number.
 */
const CUISINE_WEIGHTS = {
  Shawarma: 40,
  Egyptian: 35,
  Grill: 25,
  Burgers: 15,
  Pizza: 12,
  Juices: 10,
  Desserts: 8,
  Seafood: 5,
};

function weightedPlan(count, startIndex) {
  const weighted = CUISINES.map((cuisine) => ({
    cuisine,
    weight: CUISINE_WEIGHTS[cuisine.cuisine] ?? 1,
  }));
  const total = weighted.reduce((sum, row) => sum + row.weight, 0);
  const plan = [];
  for (let step = 0; step < count; step += 1) {
    let point = random() * total;
    let chosen = weighted[weighted.length - 1].cuisine;
    for (const row of weighted) {
      point -= row.weight;
      if (point <= 0) {
        chosen = row.cuisine;
        break;
      }
    }
    plan.push({ index: startIndex + step, cuisine: chosen, recentDays: 60 });
  }
  return plan;
}

/**
 * The rating and the count on a row are the reviews, or they are nothing.
 *
 * A fresh seed must not leave a number that nothing behind it supports, so the
 * aggregate is written back the moment the reviews are in. Migration 006 does
 * the same for a database that already holds rows.
 */
async function applyHonestRatings(client) {
  await client.query(`
    update restaurants r
    set data = jsonb_set(
          jsonb_set(r.data, '{rating}', to_jsonb(s.average)),
          '{ratingCount}', to_jsonb(s.total)
        )
    from (
      select restaurant_id, round(avg(rating)::numeric, 1) as average, count(*)::int as total
      from reviews group by restaurant_id
    ) s
    where s.restaurant_id = r.id
  `);
  await client.query(`
    update restaurants r
    set data = jsonb_set(
          jsonb_set(r.data, '{rating}', 'null'::jsonb),
          '{ratingCount}', '0'::jsonb
        )
    where not exists (select 1 from reviews v where v.restaurant_id = r.id)
  `);
  await client.query(`
    update dishes
    set data = jsonb_set(
          jsonb_set(data, '{rating}', 'null'::jsonb),
          '{ratingCount}', '0'::jsonb
        )
  `);
}

/**
 * Adds merchants to a catalogue that is already seeded, without touching a row
 * that is already there: their ids continue after the highest one stored, so no
 * dish id moves and the popular-dishes ranking keeps its history.
 *
 * Everything else is the same generator the first seed used - name, cuisine,
 * menu, photographs, reviews - and the ratings are written back from the reviews
 * immediately, so the counts still add up.
 */
async function addMerchants(client, count) {
  const startedAt = Date.now();
  const existing = await client.query("select id from restaurants where id like 'demo-merchant-%'");
  const used = existing.rows
    .map((row) => Number(String(row.id).replace('demo-merchant-', '')))
    .filter((value) => Number.isFinite(value));
  const startIndex = (used.length ? Math.max(...used) : 0) + 1;

  const names = await client.query("select data->>'name' as name from restaurants");
  const usedNames = new Set(names.rows.map((row) => row.name).filter(Boolean));

  const customers = await client.query(
    "select id from users where id like 'demo-user-%' order by position",
  );
  const customerIds = customers.rows.map((row) => row.id);
  if (customerIds.length === 0) {
    throw new Error('no demo customers: a merchant needs reviewers, run the full seed first');
  }

  const locations = await client.query('select governorate_id, data from centers order by position');
  const centers = locations.rows.map((row) => ({
    id: row.data.id,
    governorateId: row.data.governorateId,
    nameEn: row.data.nameEn,
    nameAr: row.data.nameAr,
  }));
  const governorates = await client.query('select id, data from governorates order by position');
  const governorateNamesAr = new Map(governorates.rows.map((row) => [row.id, row.data.nameAr]));

  const merchantHash = passwordService.hash(MERCHANT_PASSWORD);
  const positions = {
    restaurant: await nextPosition(client, 'restaurants'),
    category: await nextPosition(client, 'categories'),
    dish: await nextPosition(client, 'dishes'),
    account: await nextPosition(client, 'restaurant_accounts'),
  };

  const plan = weightedPlan(count, startIndex);
  const built = await buildMerchantRows({
    plan,
    positions,
    centers,
    governorateNamesAr,
    customerIds,
    merchantHash,
    usedNames,
  });

  const reviewPosition = await nextPosition(client, 'reviews');
  built.reviews.forEach((row, index) => {
    row.position = reviewPosition + index;
  });

  await client.query('begin');
  try {
    await insertRows(client, 'categories', ['id', 'restaurant_id', 'name', 'position', 'data'], built.categories, {
      casts: { data: 'jsonb' },
    });
    await insertRows(
      client,
      'dishes',
      ['id', 'restaurant_id', 'category_id', 'name', 'price_egp', 'position', 'data'],
      built.dishes,
      { casts: { data: 'jsonb' } },
    );
    await insertRows(client, 'restaurants', ['id', 'name', 'position', 'data'], built.restaurants, {
      casts: { data: 'jsonb' },
    });
    await insertRows(
      client,
      'restaurant_accounts',
      ['id', 'email', 'restaurant_id', 'position', 'data'],
      built.merchantAccounts,
      { casts: { data: 'jsonb' } },
    );
    await insertRows(
      client,
      'reviews',
      ['id', 'restaurant_id', 'user_id', 'rating', 'comment', 'position', 'created_at', 'data'],
      built.reviews,
      { casts: { created_at: 'timestamptz', data: 'jsonb' } },
    );
    await client.query('commit');
  } catch (error) {
    await client.query('rollback');
    throw error;
  }

  await applyHonestRatings(client);

  const byCuisine = new Map();
  for (const row of built.restaurants) {
    const cuisine = row.data.cuisine;
    byCuisine.set(cuisine, (byCuisine.get(cuisine) ?? 0) + 1);
  }

  console.log(
    JSON.stringify(
      {
        merchantsAdded: built.restaurants.length,
        firstId: `demo-merchant-${startIndex}`,
        lastId: `demo-merchant-${startIndex + built.restaurants.length - 1}`,
        categories: built.categories.length,
        dishes: built.dishes.length,
        reviews: built.reviews.length,
        byCuisine: Object.fromEntries([...byCuisine.entries()].sort((a, b) => b[1] - a[1])),
        seconds: Math.round((Date.now() - startedAt) / 1000),
      },
      null,
      2,
    ),
  );
}

async function main() {
  if (!db.enabled) {
    console.error('DATABASE_URL is not set');
    process.exit(1);
  }
  const wipeFirst = process.argv.includes('--wipe');
  const startedAt = Date.now();

  const client = await db.pool.connect();
  try {
    if (wipeFirst) {
      await client.query('begin');
      await wipe(client);
      await client.query('commit');
      console.log('demo data removed');
    }

    const addFlag = process.argv.find((arg) => arg.startsWith('--add-merchants'));
    if (addFlag) {
      const count = Number(addFlag.split('=')[1] ?? 150);
      if (!Number.isFinite(count) || count < 1 || count > 2000) {
        console.error('--add-merchants takes a number between 1 and 2000');
        process.exit(1);
      }
      await addMerchants(client, count);
      return;
    }

    if (await alreadySeeded(client)) {
      console.log('demo data is already in the database; nothing written.');
      console.log('re-run with: npm run seed:demo -- --wipe');
      return;
    }

    const locations = await client.query(
      `select governorate_id, data from centers order by position`,
    );
    const governorates = await client.query(`select id, data from governorates order by position`);
    const governorateNames = new Map(governorates.rows.map((row) => [row.id, row.data.nameEn]));
    const governorateNamesAr = new Map(governorates.rows.map((row) => [row.id, row.data.nameAr]));
    const centers = locations.rows.map((row) => ({
      id: row.data.id,
      governorateId: row.data.governorateId,
      nameEn: row.data.nameEn,
      nameAr: row.data.nameAr,
    }));

    // ---- photos
    // The pool is real photographs committed under public/images/pool, so the
    // seed only counts them; nothing about a picture is stored in the database.
    const photoCount = Object.values(POOL_FILES).reduce((total, files) => total + files.length, 0);
    const photoBytes = Object.entries(POOL_FILES).reduce(
      (total, [type, files]) =>
        total + files.reduce((sum, file) => sum + fs.statSync(path.join(POOL_DIR, type, file)).size, 0),
      0,
    );

    // ---- customers
    const customerHash = passwordService.hash(CUSTOMER_PASSWORD);
    const customerPosition = await nextPosition(client, 'users');
    const customers = [];
    const customerProfiles = [];
    const customerIds = [];
    const usedEmails = new Set();
    for (let index = 1; index <= CUSTOMER_COUNT; index += 1) {
      const id = `demo-user-${index}`;
      const name = `${pick(FIRST_NAMES)} ${pick(FAMILY_NAMES)}`;
      let email = `demo${index}@madar.test`;
      while (usedEmails.has(email)) email = `demo${index}-${int(10, 99)}@madar.test`;
      usedEmails.add(email);
      const createdAt = new Date(Date.now() - int(30, 400) * 24 * 3600 * 1000).toISOString();
      const city = governorateNames.get(pick([...governorateNames.keys()])) ?? 'Cairo';
      const phoneNumber = phone();
      customers.push({
        id,
        email,
        phone: phoneNumber,
        position: customerPosition + index,
        data: { id, name, email, phone: phoneNumber, passwordHash: customerHash, createdAt },
      });
      customerProfiles.push({
        user_id: id,
        profile: { id, name, email, phone: phoneNumber, city, avatar: '' },
      });
      customerIds.push(id);
    }
    await insertRows(client, 'users', ['id', 'email', 'phone', 'position', 'data'], customers, {
      casts: { data: 'jsonb' },
    });
    await insertRows(client, 'accounts', ['user_id', 'profile'], customerProfiles, {
      casts: { profile: 'jsonb' },
    });

    // ---- merchants, their categories, their menus
    const restaurantPosition = await nextPosition(client, 'restaurants');
    const categoryPosition = await nextPosition(client, 'categories');
    const dishPosition = await nextPosition(client, 'dishes');
    const accountPosition = await nextPosition(client, 'restaurant_accounts');
    const merchantHash = passwordService.hash(MERCHANT_PASSWORD);
    const usedNames = new Set();

    const built = await buildMerchantRows({
      plan: roundRobinPlan(MERCHANT_COUNT),
      positions: {
        restaurant: restaurantPosition,
        category: categoryPosition,
        dish: dishPosition,
        account: accountPosition,
      },
      centers,
      governorateNamesAr,
      customerIds,
      merchantHash,
      usedNames,
    });
    const { restaurants, categories, dishes, merchantAccounts, reviews } = built;

    // ---- the catalog's own restaurants: Arabic addresses and real reviews
    // These rows come from the static catalog, not from this script. Two of them
    // were wrong: the eight originals carried English addresses, and twelve had
    // no review rows at all, so their rating was a number with nothing behind it.
    const baseRows = (
      await client.query("select id, data from restaurants where id not like 'demo-merchant-%' order by id")
    ).rows;
    const arabic = /[\u0600-\u06FF]/;
    let baseReviews = 0;
    let baseAddresses = 0;
    for (const row of baseRows) {
      const data = row.data ?? {};
      const center = centers.find((c) => c.id === data.centerId) ?? pick(centers);
      const patch = {};
      if (!arabic.test(String(data.address ?? ''))) {
        patch.address = `${pick(STREETS)}، ${center.nameAr}، مبنى ${int(1, 40)}`;
        if (!data.governorateId && center.governorateId) patch.governorateId = center.governorateId;
        if (!data.centerId && center.id) patch.centerId = center.id;
      }
      if (Object.keys(patch).length > 0) {
        await client.query('update restaurants set data = data || $2::jsonb where id = $1', [
          row.id,
          JSON.stringify(patch),
        ]);
        baseAddresses += 1;
      }

      const already = await client.query('select count(*)::int as n from reviews where restaurant_id = $1', [
        row.id,
      ]);
      if (already.rows[0].n > 0) continue;

      const wanted = int(8, 30);
      const taken = new Set();
      while (taken.size < wanted) {
        const candidate = pick(customerIds);
        if (taken.has(candidate)) continue;
        taken.add(candidate);
        const roll = random() * 100;
        const rating = roll < 45 ? 5 : roll < 80 ? 4 : roll < 92 ? 3 : roll < 97 ? 2 : 1;
        const createdAt = new Date(Date.now() - int(1, 120) * 24 * 3600 * 1000).toISOString();
        const id = `demo-review-${row.id}-${candidate}`;
        const comment = chance(70) ? pick(REVIEW_COMMENTS) : '';
        reviews.push({
          id,
          restaurant_id: row.id,
          user_id: candidate,
          rating,
          comment,
          position: 0,
          created_at: createdAt,
          data: { id, restaurantId: row.id, userId: candidate, rating, comment, createdAt },
        });
        baseReviews += 1;
      }
    }

    await insertRows(client, 'categories', ['id', 'restaurant_id', 'name', 'position', 'data'], categories, {
      casts: { data: 'jsonb' },
    });
    await insertRows(
      client,
      'dishes',
      ['id', 'restaurant_id', 'category_id', 'name', 'price_egp', 'position', 'data'],
      dishes,
      { casts: { data: 'jsonb' } },
    );
    await insertRows(client, 'restaurants', ['id', 'name', 'position', 'data'], restaurants, {
      casts: { data: 'jsonb' },
    });
    await insertRows(
      client,
      'restaurant_accounts',
      ['id', 'email', 'restaurant_id', 'position', 'data'],
      merchantAccounts,
      { casts: { data: 'jsonb' } },
    );

    // ---- order history
    // Popular dishes ranks on how often a dish was actually ordered, so the demo
    // data needs orders or every dish ties at zero. The demand is skewed on
    // purpose: a handful of dishes are ordered constantly and most are rarely
    // ordered, which is what a real menu looks like.
    const menuByRestaurant = new Map();
    for (const dish of dishes) {
      const menu = menuByRestaurant.get(dish.restaurant_id) ?? [];
      menu.push(dish);
      menuByRestaurant.set(dish.restaurant_id, menu);
    }
    const weightedMenus = new Map();
    for (const [restaurantId, menu] of menuByRestaurant) {
      let total = 0;
      const cumulative = menu.map((dish) => {
        const roll = random();
        const weight = roll < 0.02 ? 45 : roll < 0.07 ? 14 : roll < 0.18 ? 4.5 : roll < 0.45 ? 1.5 : 0.45;
        total += weight;
        return { dish, upTo: total };
      });
      weightedMenus.set(restaurantId, { cumulative, total });
    }
    const pickDish = (restaurantId) => {
      const entry = weightedMenus.get(restaurantId);
      if (!entry) return null;
      const roll = random() * entry.total;
      for (const row of entry.cumulative) {
        if (roll <= row.upTo) return row.dish;
      }
      return entry.cumulative[entry.cumulative.length - 1].dish;
    };

    const orderRows = [];
    const orderPosition = await nextPosition(client, 'orders');
    const merchantIds = restaurants.map((row) => row.id);
    const now = Date.now();
    for (let index = 0; index < ORDER_COUNT; index += 1) {
      const restaurantId = pick(merchantIds);
      const menu = menuByRestaurant.get(restaurantId);
      if (!menu || menu.length === 0) continue;
      const userId = pick(customerIds);
      const lineCount = int(1, 3);
      const chosen = new Map();
      for (let line = 0; line < lineCount; line += 1) {
        const dish = pickDish(restaurantId);
        if (!dish) continue;
        const quantity = chance(78) ? 1 : chance(60) ? 2 : 3;
        chosen.set(dish.id, { dish, quantity: (chosen.get(dish.id)?.quantity ?? 0) + quantity });
      }
      if (chosen.size === 0) continue;
      // recent weeks, with lunch and dinner busier than the small hours
      const daysAgo = Math.floor(Math.pow(random(), 1.6) * 45);
      const hour = pick([12, 13, 14, 19, 20, 21, 21, 22, 18, 15, 11, 23]);
      const placedAt = new Date(now - daysAgo * 24 * 3600 * 1000);
      placedAt.setHours(hour, int(0, 59), 0, 0);
      const status = daysAgo <= 0 ? pick(['preparing', 'on_the_way']) : 'delivered';
      const items = [...chosen.values()].map(({ dish, quantity }) => ({
        dishId: dish.id,
        name: dish.name,
        size: 'Regular',
        quantity,
        unitPriceEgp: dish.price_egp,
        originalUnitPriceEgp: dish.price_egp,
        discountPercent: 0,
      }));
      const id = `demo-order-${index + 1}`;
      orderRows.push({
        id,
        user_id: userId,
        restaurant_id: restaurantId,
        status,
        position: orderPosition + index,
        placed_at: placedAt.toISOString(),
        data: {
          id,
          userId,
          restaurantId,
          status,
          placedAt: placedAt.toISOString(),
          items,
        },
      });
    }

    const reviewPosition = await nextPosition(client, 'reviews');
    reviews.forEach((row, index) => {
      row.position = reviewPosition + index;
    });
    await insertRows(
      client,
      'reviews',
      ['id', 'restaurant_id', 'user_id', 'rating', 'comment', 'position', 'created_at', 'data'],
      reviews,
      { casts: { created_at: 'timestamptz', data: 'jsonb' } },
    );

    await insertRows(
      client,
      'orders',
      ['id', 'user_id', 'restaurant_id', 'status', 'position', 'placed_at', 'data'],
      orderRows,
      { casts: { placed_at: 'timestamptz', data: 'jsonb' } },
    );

    await applyHonestRatings(client);

    console.log(
      JSON.stringify(
        {
          customers: customers.length,
          merchants: restaurants.length,
          categories: categories.length,
          dishes: dishes.length,
          reviews: reviews.length,
          orders: orderRows.length,
          baseRestaurantsTouched: baseRows.length,
          baseRestaurantAddresses: baseAddresses,
          baseRestaurantReviews: baseReviews,
          photos: photoCount,
          photoBytes,
          seconds: Math.round((Date.now() - startedAt) / 1000),
        },
        null,
        2,
      ),
    );
    console.log('\nRestart the API service so it loads the new data into memory.');
  } finally {
    client.release();
    await db.close();
  }
}

main().catch((error) => {
  console.error('seed failed:', error.message);
  process.exit(1);
});
