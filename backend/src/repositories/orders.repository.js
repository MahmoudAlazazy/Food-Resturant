'use strict';

const { store } = require('./store');
const persist = require('../db/persist');
const ApiError = require('../errors/ApiError');

/** The orders and the cart of one account. */
const ordersRepository = {
  account(userId) {
    const account = store.accounts[userId];
    if (!account) {
      throw ApiError.notFound('account_not_found', 'No such account');
    }
    return account;
  },
  all(userId) {
    return this.account(userId).orders;
  },
  byId(userId, id) {
    return this.account(userId).orders.find((order) => order.id === id) ?? null;
  },
  /** Every order of every account, for the merchant-facing read model. */
  allForAdmin() {
    return Object.entries(store.accounts).flatMap(([userId, account]) =>
      account.orders.map((order) => ({ userId, order })),
    );
  },
  /** Any account's order with this id, with the account it belongs to. */
  findAny(id) {
    for (const [userId, account] of Object.entries(store.accounts)) {
      const order = account.orders.find((row) => row.id === id);
      if (order) {
        return { userId, order };
      }
    }
    return null;
  },
  setStatus(userId, id, status) {
    const order = this.byId(userId, id);
    if (!order) {
      return null;
    }
    order.status = status;
    persist.saveOrder(userId, order);
    return order;
  },
  insert(userId, order) {
    const account = this.account(userId);
    account.orders = [order, ...account.orders];
    persist.saveOrder(userId, order);
    return order;
  },
  cart(userId) {
    return this.account(userId).cart;
  },
  setCart(userId, lines) {
    const account = this.account(userId);
    account.cart = lines;
    persist.saveCart(userId, lines);
    return account.cart;
  },
};

module.exports = ordersRepository;
