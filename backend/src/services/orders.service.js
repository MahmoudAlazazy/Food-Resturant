'use strict';

const ordersRepository = require('../repositories/orders.repository');
const catalogRepository = require('../repositories/catalog.repository');
const ApiError = require('../errors/ApiError');
const { applyDiscount } = require('../domain/pricing');

const DELIVERY_FEE_EGP = 200;

/** Cart and order rules: totals, status buckets and placing an order. */
const ordersService = {
  list({ status }) {
    const orders = ordersRepository.all();
    const withTotals = orders.map((order) => this.withTotals(order));
    if (!status) {
      return withTotals;
    }
    const bucket = status === 'active' ? 'active' : 'past';
    return withTotals.filter((order) =>
      bucket === 'active' ? order.status !== 'delivered' : order.status === 'delivered',
    );
  },

  byId(id) {
    const order = ordersRepository.byId(id);
    if (!order) {
      throw ApiError.notFound('order_not_found', `No order with id ${id}`);
    }
    return this.withTotals(order);
  },

  withTotals(order) {
    const subtotalEgp = order.items.reduce(
      (total, item) => total + item.unitPriceEgp * item.quantity,
      0,
    );
    return {
      ...order,
      subtotalEgp,
      deliveryFeeEgp: DELIVERY_FEE_EGP,
      totalEgp: subtotalEgp + DELIVERY_FEE_EGP,
      restaurant: catalogRepository.restaurantById(order.restaurantId),
    };
  },

  cart() {
    const lines = ordersRepository
      .cart()
      .map((line) => this.pricedLine(line))
      .filter(Boolean);
    const subtotalEgp = lines.reduce(
      (total, line) => total + line.unitPriceEgp * line.quantity,
      0,
    );
    return { lines, subtotalEgp, deliveryFeeEgp: DELIVERY_FEE_EGP, totalEgp: subtotalEgp + DELIVERY_FEE_EGP };
  },

  /** A stored cart line with the catalog's name and price; null when the dish is gone. */
  pricedLine(line) {
    const dish = catalogRepository.dishById(line.dishId);
    if (!dish) {
      return null;
    }
    return {
      dishId: dish.id,
      name: dish.name,
      size: line.size ?? '',
      variant: line.variant ?? '',
      quantity: line.quantity,
      unitPriceEgp: applyDiscount(dish.priceEgp, dish.discountPercent),
      originalUnitPriceEgp: dish.priceEgp,
      discountPercent: dish.discountPercent ?? 0,
    };
  },

  setCart(lines) {
    const picked = lines.map((line) => {
      const dish = catalogRepository.dishById(line.dishId);
      if (!dish) {
        throw ApiError.badRequest('dish_not_found', `No dish with id ${line.dishId}`);
      }
      return {
        dishId: dish.id,
        size: line.size ?? '',
        variant: line.variant ?? '',
        quantity: line.quantity,
      };
    });
    ordersRepository.setCart(picked);
    return this.cart();
  },

  place({ restaurantId, addressId, paymentMethodId, items }) {
    const firstDish = catalogRepository.dishById(items[0].dishId);
    if (!firstDish) {
      throw ApiError.badRequest('dish_not_found', `No dish with id ${items[0].dishId}`);
    }
    const resolvedRestaurantId = restaurantId ?? firstDish.restaurantId;
    const restaurant = catalogRepository.restaurantById(resolvedRestaurantId);
    if (!restaurant) {
      throw ApiError.badRequest(
        'restaurant_not_found',
        `No restaurant with id ${resolvedRestaurantId}`,
      );
    }
    const priced = items.map((item) => {
      const dish = catalogRepository.dishById(item.dishId);
      if (!dish) {
        throw ApiError.badRequest('dish_not_found', `No dish with id ${item.dishId}`);
      }
      return {
        dishId: dish.id,
        name: dish.name,
        size: item.size,
        quantity: item.quantity,
        unitPriceEgp: applyDiscount(dish.priceEgp, dish.discountPercent),
        originalUnitPriceEgp: dish.priceEgp,
        discountPercent: dish.discountPercent ?? 0,
      };
    });
    const nextNumber = 1833 + ordersRepository.all().length;
    const order = {
      id: `order-${nextNumber}`,
      userId: 'user-1',
      restaurantId: resolvedRestaurantId,
      addressId: addressId ?? 'home',
      paymentMethodId: paymentMethodId ?? 'card-1',
      status: 'preparing',
      placedAt: new Date().toISOString(),
      items: priced,
    };
    ordersRepository.insert(order);
    ordersRepository.setCart([]);
    return this.withTotals(order);
  },
};

module.exports = ordersService;
