'use strict';

const db = require('./pool');
const { store } = require('../repositories/store');

/**
 * Loads every row out of Postgres back into the store the repositories read.
 *
 * The store object itself is never replaced, only its fields, because every
 * repository holds a reference to it. Rows come back in `position` order, which
 * is the order the in-memory arrays were in when they were written.
 */
async function hydrate() {
  if (!db.enabled) return { empty: false, skipped: true, counts: {} };

  const [categories, restaurants, dishes, offers, governorates, centers] = await Promise.all([
    db.query('select data from categories order by position asc'),
    db.query('select data, status, suspended_at, created_at from restaurants order by position asc'),
    db.query('select data from dishes order by position asc'),
    db.query('select data from offers order by position asc'),
    db.query('select data from governorates order by position asc'),
    db.query('select data from centers order by position asc'),
  ]);

  const [users, accounts, addresses, paymentMethods, cart, orders, restaurantAccounts, counters, reviews, notifications, pushSubscriptions, pages] =
    await Promise.all([
      db.query('select id, data from users order by position asc'),
      db.query('select user_id, profile from accounts'),
      db.query('select user_id, data from addresses order by position asc'),
      db.query('select user_id, data from payment_methods order by position asc'),
      db.query('select user_id, data from cart_items order by position asc'),
      db.query('select user_id, data from orders order by position asc'),
      db.query('select data from restaurant_accounts order by position asc'),
      db.query('select key, value from counters'),
      db.query('select data from reviews order by position asc'),
      db.query('select data from notifications order by sent_at asc'),
      db.query('select data from push_subscriptions order by created_at asc'),
      db.query('select data from pages order by slug asc'),
    ]);

  const counts = {
    categories: categories.rows.length,
    restaurants: restaurants.rows.length,
    dishes: dishes.rows.length,
    offers: offers.rows.length,
    governorates: governorates.rows.length,
    centers: centers.rows.length,
    users: users.rows.length,
    orders: orders.rows.length,
    restaurantAccounts: restaurantAccounts.rows.length,
    reviews: reviews.rows.length,
  };

  const empty = counts.users === 0 && counts.restaurants === 0 && counts.dishes === 0;
  if (empty) return { empty: true, skipped: false, counts };

  store.categories = categories.rows.map((row) => row.data);
  store.restaurants = restaurants.rows.map((row) => ({
    ...row.data,
    // The moderation columns live beside the JSON, not inside it.
    status: row.status ?? 'active',
    suspendedAt: row.suspended_at ? new Date(row.suspended_at).toISOString() : null,
    createdAt: row.created_at ? new Date(row.created_at).toISOString() : null,
  }));
  store.dishes = dishes.rows.map((row) => row.data);
  store.offers = offers.rows.map((row) => row.data);
  store.governorates = governorates.rows.map((row) => row.data);
  store.centers = centers.rows.map((row) => row.data);
  store.users = users.rows.map((row) => row.data);
  store.restaurantAccounts = restaurantAccounts.rows.map((row) => row.data);
  store.reviews = reviews.rows.map((row) => row.data);
  store.notifications = notifications.rows.map((row) => row.data);
  store.pushSubscriptions = pushSubscriptions.rows.map((row) => row.data);
  // The database wins where it has a page; the defaults stay for anything the
  // owner has never touched, so a page is never blank.
  const stored = new Map(pages.rows.map((row) => [row.data.slug, row.data]));
  store.pages = store.pages.map((page) => stored.get(page.slug) ?? page);
  for (const [slug, page] of stored) {
    if (!store.pages.some((row) => row.slug === slug)) store.pages.push(page);
  }

  const profileOf = new Map(accounts.rows.map((row) => [row.user_id, row.profile]));
  store.accounts = {};
  for (const row of users.rows) {
    const user = row.data;
    store.accounts[row.id] = {
      profile: profileOf.get(row.id) ?? {
        id: user.id,
        name: user.name,
        email: user.email,
        phone: user.phone,
        city: '',
        avatar: user.avatar ?? '',
      },
      addresses: [],
      paymentMethods: [],
      cart: [],
      orders: [],
    };
  }
  for (const row of addresses.rows) {
    store.accounts[row.user_id]?.addresses.push(row.data);
  }
  for (const row of paymentMethods.rows) {
    store.accounts[row.user_id]?.paymentMethods.push(row.data);
  }
  for (const row of cart.rows) {
    store.accounts[row.user_id]?.cart.push(row.data);
  }
  for (const row of orders.rows) {
    store.accounts[row.user_id]?.orders.push(row.data);
  }

  const counter = new Map(counters.rows.map((row) => [row.key, Number(row.value)]));
  store.nextUserId = counter.get('nextUserId') ?? nextFrom(users.rows.map((row) => row.id), 'user-');
  store.nextRestaurantId =
    counter.get('nextRestaurantId') ??
    nextFrom(restaurants.rows.map((row) => row.data.id), 'restaurant-owner-');
  store.nextRestaurantAccountId =
    counter.get('nextRestaurantAccountId') ??
    nextFrom(restaurantAccounts.rows.map((row) => row.data.id), 'restaurant-');

  return { empty: false, skipped: false, counts };
}

/** Highest `prefix<number>` in the list plus one, so ids never collide. */
function nextFrom(ids, prefix) {
  let highest = 0;
  for (const id of ids) {
    if (!String(id).startsWith(prefix)) continue;
    const rest = String(id).slice(prefix.length);
    if (!/^\d+$/.test(rest)) continue;
    highest = Math.max(highest, Number(rest));
  }
  return highest + 1;
}

module.exports = hydrate;
