'use strict';

const seed = require('../seed/data');
const locations = require('../seed/locations');
const passwordService = require('../services/password.service');
const { DEFAULTS: PAGE_DEFAULTS } = require('../seed/pages');

/** The seeded account's password, overridable so production sets its own. */
const seedPassword = process.env.DEMO_PASSWORD ?? 'MadarFood2026!';

/** A fresh copy of the cart the seed ships with. */
const seedCart = () => seed.cart.map((line) => ({ ...line }));

/** Everything one account owns: profile, saved places, cards, cart, orders. */
function emptyAccount(user) {
  return {
    profile: {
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

function demoAccount() {
  const demo = {
    id: seed.profile.id,
    name: seed.profile.name,
    email: seed.profile.email,
    phone: seed.profile.phone,
    avatar: seed.profile.avatar,
    passwordHash: passwordService.hash(seedPassword),
    createdAt: new Date().toISOString(),
  };
  return {
    user: demo,
    account: {
      profile: { ...seed.profile },
      addresses: seed.addresses.map((row) => ({ ...row })),
      paymentMethods: seed.paymentMethods.map((row) => ({ ...row })),
      cart: seedCart(),
      orders: seed.orders.map((order) => ({ ...order })),
    },
  };
}

const fresh = demoAccount();

/**
 * In memory store: the seed is loaded once at boot and every repository reads
 * from here. Accounts are keyed by user id, so nothing one account owns is
 * reachable from another. Swapping this file for a database client is the only
 * change the data layer needs.
 */
const store = {
  categories: [...seed.categories],
  restaurants: [...seed.restaurants],
  dishes: [...seed.dishes],
  offers: [...seed.offers],
  governorates: [...locations.governorates],
  centers: [...locations.centers],
  users: [fresh.user],
  accounts: { [fresh.user.id]: fresh.account },
  nextUserId: 2,
  restaurantAccounts: [],
  nextRestaurantAccountId: 1,
  nextRestaurantId: 1,
  reviews: [],
  pages: PAGE_DEFAULTS.map((page) => ({
    ...page,
    published: true,
    updatedAt: new Date().toISOString(),
    updatedBy: 'seed',
  })),
  notifications: [],
  pushSubscriptions: [],
  nextNotificationId: 1,
  uploads: {},
};

function reset() {
  const demo = demoAccount();
  store.categories = [...seed.categories];
  store.restaurants = [...seed.restaurants];
  store.dishes = [...seed.dishes];
  store.offers = [...seed.offers];
  store.governorates = [...locations.governorates];
  store.centers = [...locations.centers];
  store.users = [demo.user];
  store.accounts = { [demo.user.id]: demo.account };
  store.nextUserId = 2;
  store.restaurantAccounts = [];
  store.nextRestaurantAccountId = 1;
  store.nextRestaurantId = 1;
  store.reviews = [];
  store.pages = PAGE_DEFAULTS.map((page) => ({
    ...page,
    published: true,
    updatedAt: new Date().toISOString(),
    updatedBy: 'seed',
  }));
  store.notifications = [];
  store.pushSubscriptions = [];
  store.nextNotificationId = 1;
  store.uploads = {};
}

module.exports = { store, reset, emptyAccount };
