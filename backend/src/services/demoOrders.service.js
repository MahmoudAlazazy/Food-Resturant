'use strict';

const ordersRepository = require('../repositories/orders.repository');
const restaurantAccountsRepository = require('../repositories/restaurantAccounts.repository');
const catalogRepository = require('../repositories/catalog.repository');
const { MERCHANTS } = require('../seed/merchants');
const { applyDiscount } = require('../domain/pricing');

/**
 * The demo order book: a week of orders on the four merchant restaurants, so
 * Orders, History, Reports and Payment Details open with real rows instead of
 * zeros. They belong to the seeded shopper and are written only when the
 * merchant restaurants have no orders at all, so a real order is never
 * overwritten and re-running boot never duplicates them.
 */
const DEMO_USER = 'user-1';

/** hoursAgo spreads them over the last seven days; items are menu slots. */
const PLAN = [
  { merchant: 'napoli', hoursAgo: 4, status: 'preparing', payment: 'card-1', address: 'home', items: [0, 5], quantities: [1, 1] },
  { merchant: 'grillhouse', hoursAgo: 9, status: 'on_the_way', payment: 'cash', address: 'work', items: [1, 7], quantities: [2, 1] },
  { merchant: 'crispy', hoursAgo: 20, status: 'delivered', payment: 'card-1', address: 'home', items: [0, 6], quantities: [1, 2] },
  { merchant: 'sweetsip', hoursAgo: 26, status: 'delivered', payment: 'cash', address: 'home', items: [1, 6], quantities: [1, 1] },
  { merchant: 'napoli', hoursAgo: 34, status: 'delivered', payment: 'card-1', address: 'work', items: [6, 9], quantities: [1, 1] },
  { merchant: 'crispy', hoursAgo: 45, status: 'delivered', payment: 'cash', address: 'home', items: [2, 10], quantities: [1, 2] },
  { merchant: 'grillhouse', hoursAgo: 58, status: 'delivered', payment: 'card-1', address: 'home', items: [4, 9], quantities: [1, 1] },
  { merchant: 'sweetsip', hoursAgo: 71, status: 'delivered', payment: 'card-1', address: 'work', items: [3, 12], quantities: [1, 2] },
  { merchant: 'napoli', hoursAgo: 96, status: 'delivered', payment: 'cash', address: 'home', items: [2, 11], quantities: [2, 1] },
  { merchant: 'crispy', hoursAgo: 118, status: 'delivered', payment: 'card-1', address: 'home', items: [1, 13], quantities: [1, 1] },
  { merchant: 'grillhouse', hoursAgo: 140, status: 'delivered', payment: 'cash', address: 'work', items: [0, 5], quantities: [1, 1] },
  { merchant: 'sweetsip', hoursAgo: 163, status: 'delivered', payment: 'card-1', address: 'home', items: [0, 8], quantities: [1, 1] },
];

/** The restaurant id of every demo merchant, by merchant key. */
function merchantRestaurants() {
  const byKey = new Map();
  for (const merchant of MERCHANTS) {
    const account = restaurantAccountsRepository.byEmail(merchant.email);
    if (account?.restaurantId) byKey.set(merchant.key, account.restaurantId);
  }
  return byKey;
}

function seedIfEmpty() {
  const restaurants = merchantRestaurants();
  const ids = new Set(restaurants.values());
  if (ids.size === 0) return { skipped: true, orders: 0 };

  const already = ordersRepository
    .allForAdmin()
    .some(({ order }) => ids.has(order.restaurantId));
  if (already) return { skipped: true, orders: 0 };

  const now = Date.now();
  let created = 0;
  PLAN.forEach((row, index) => {
    const restaurantId = restaurants.get(row.merchant);
    if (!restaurantId) return;
    const menu = catalogRepository.dishes().filter((dish) => dish.restaurantId === restaurantId);
    if (menu.length === 0) return;
    const items = row.items.map((slot, position) => {
      const dish = menu[slot % menu.length];
      return {
        dishId: dish.id,
        name: dish.name,
        size: 'Regular',
        quantity: row.quantities[position],
        unitPriceEgp: applyDiscount(dish.priceEgp, dish.discountPercent),
        originalUnitPriceEgp: dish.priceEgp,
        discountPercent: dish.discountPercent ?? 0,
      };
    });
    ordersRepository.insert(DEMO_USER, {
      id: `order-${1701 + index}`,
      userId: DEMO_USER,
      restaurantId,
      addressId: row.address,
      paymentMethodId: row.payment,
      status: row.status,
      placedAt: new Date(now - row.hoursAgo * 3600 * 1000).toISOString(),
      items,
    });
    created += 1;
  });
  return { skipped: false, orders: created };
}

module.exports = { seedIfEmpty, PLAN };
