'use strict';

const { store } = require('./store');

const ordersRepository = {
  all() {
    return store.orders;
  },
  byId(id) {
    return store.orders.find((order) => order.id === id) ?? null;
  },
  insert(order) {
    store.orders = [order, ...store.orders];
    return order;
  },
  cart() {
    return store.cart;
  },
  setCart(lines) {
    store.cart = lines;
    return store.cart;
  },
};

module.exports = ordersRepository;
