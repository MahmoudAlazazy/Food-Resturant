'use strict';

const ordersRepository = require('../repositories/orders.repository');
const catalogRepository = require('../repositories/catalog.repository');
const accountRepository = require('../repositories/account.repository');
const ApiError = require('../errors/ApiError');
const { applyDiscount } = require('../domain/pricing');
const { publicUrl } = require('../domain/media');

const { DELIVERY_FEE_EGP, orderTotals } = require('../domain/orderTotals');

/** The three states an order moves through, in order. */
const ORDER_STATUSES = ['preparing', 'on_the_way', 'delivered'];

/** Cart and order rules: totals, status buckets and placing an order. */
const ordersService = {
  list(userId, { status }) {
    const orders = ordersRepository.all(userId);
    const withTotals = orders.map((order) => this.withTotals(order));
    if (!status) {
      return withTotals;
    }
    const bucket = status === 'active' ? 'active' : 'past';
    const active = (order) => order.status === 'preparing' || order.status === 'on_the_way';
    return withTotals.filter((order) => (bucket === 'active' ? active(order) : !active(order)));
  },

  /** Moves an order to another status; the merchant API calls this. */
  setStatus(id, status, restaurantId) {
    const found = ordersRepository.findAny(id);
    if (!found || (restaurantId && found.order.restaurantId !== restaurantId)) {
      throw ApiError.notFound('order_not_found', `No order with id ${id}`);
    }
    ordersRepository.setStatus(found.userId, id, status);
    return this.withTotals(ordersRepository.byId(found.userId, id));
  },

  /**
   * The shopper can call off an order until the kitchen sends it out. Past that
   * point the food is on its way, so the answer is a conflict, not a silent
   * status change.
   */
  cancel(userId, id) {
    const order = ordersRepository.byId(userId, id);
    if (!order) {
      throw ApiError.notFound('order_not_found', `No order with id ${id}`);
    }
    if (order.status !== 'preparing') {
      throw ApiError.conflict(
        'order_not_cancellable',
        `An order that is ${order.status} can no longer be cancelled`,
      );
    }
    ordersRepository.setStatus(userId, id, 'cancelled');
    return this.withTotals(ordersRepository.byId(userId, id));
  },

  byId(userId, id) {
    const order = ordersRepository.byId(userId, id);
    if (!order) {
      throw ApiError.notFound('order_not_found', `No order with id ${id}`);
    }
    return this.withTotals(order);
  },

  withTotals(order) {
    return {
      ...order,
      items: (order.items ?? []).map((item) => this.withItemImage(item)),
      ...orderTotals(order.items),
      restaurant: catalogRepository.restaurantById(order.restaurantId),
      ...this.accountOf(order),
    };
  },

  /**
   * An order line carries the dish photo the app draws in the history. It is
   * read from the catalog at response time, not copied into the stored order,
   * so an old order picks up the same photo the dish page shows today and a
   * dish that has since left the catalog answers null instead of a dead URL.
   */
  withItemImage(item) {
    const dish = catalogRepository.dishById(item.dishId);
    return { ...item, image: publicUrl(dish ? dish.image : null) };
  },

  /** The delivery address and the card an order was placed with, resolved for
   *  the detail screen. Seeded orders carry no id, so they fall back to the
   *  account's default, and an order with no account still lists its dishes. */
  accountOf(order) {
    let addresses = [];
    let paymentMethods = [];
    try {
      addresses = accountRepository.addresses(order.userId);
      paymentMethods = accountRepository.paymentMethods(order.userId);
    } catch (_) {
      return { address: null, paymentMethod: null };
    }
    const address =
      addresses.find((row) => row.id === order.addressId) ??
      addresses.find((row) => row.isDefault) ??
      addresses[0] ??
      null;
    const paymentMethod =
      paymentMethods.find((row) => row.id === order.paymentMethodId) ??
      paymentMethods.find((row) => row.isDefault) ??
      paymentMethods[0] ??
      null;
    return { address, paymentMethod };
  },

  cart(userId) {
    const lines = ordersRepository
      .cart(userId)
      .map((line) => this.pricedLine(line))
      .filter(Boolean);
    const subtotalEgp = lines.reduce(
      (total, line) => total + line.unitPriceEgp * line.quantity,
      0,
    );
    const restaurantId = lines.length
      ? this.assertOneRestaurant(
          ordersRepository.cart(userId).map((line) => {
            const dish = catalogRepository.dishById(line.dishId);
            return dish ? dish.restaurantId : null;
          }),
        )
      : null;
    const restaurant = restaurantId ? catalogRepository.restaurantById(restaurantId) : null;
    return {
      lines,
      restaurantId,
      restaurantName: restaurant ? restaurant.name : '',
      subtotalEgp,
      deliveryFeeEgp: DELIVERY_FEE_EGP,
      totalEgp: subtotalEgp + DELIVERY_FEE_EGP,
    };
  },

  /** A stored cart line with the catalog's name and price; null when the dish is gone. */
  pricedLine(line) {
    const dish = catalogRepository.dishById(line.dishId);
    if (!dish) {
      return null;
    }
    return {
      dishId: dish.id,
      restaurantId: dish.restaurantId,
      name: dish.name,
      // The cart shows the same photo the dish page does, so a line never
      // falls back to a placeholder while the catalog has an image.
      image: publicUrl(dish.image),
      size: line.size ?? '',
      variant: line.variant ?? '',
      quantity: line.quantity,
      unitPriceEgp: applyDiscount(dish.priceEgp, dish.discountPercent),
      originalUnitPriceEgp: dish.priceEgp,
      discountPercent: dish.discountPercent ?? 0,
    };
  },

  setCart(userId, lines) {
    const picked = lines.map((line) => {
      const dish = catalogRepository.dishById(line.dishId);
      if (!dish) {
        throw ApiError.badRequest('dish_not_found', `No dish with id ${line.dishId}`);
      }
      return {
        dishId: dish.id,
        restaurantId: dish.restaurantId,
        size: line.size ?? '',
        variant: line.variant ?? '',
        quantity: line.quantity,
      };
    });
    this.assertOneRestaurant(picked.map((line) => line.restaurantId));
    ordersRepository.setCart(userId, picked);
    return this.cart(userId);
  },

  /**
   * A delivery comes from one kitchen, so a basket that names two restaurants
   * is refused instead of being sent to whichever came first.
   */
  assertOneRestaurant(restaurantIds) {
    const distinct = [...new Set(restaurantIds.filter(Boolean))];
    if (distinct.length > 1) {
      throw ApiError.badRequest(
        'mixed_restaurant_cart',
        'An order can only hold dishes from one restaurant',
      );
    }
    return distinct[0] ?? null;
  },

  place(userId, { restaurantId, addressId, paymentMethodId, items }) {
    // The kitchen calls the customer back on this number, so an order without
    // one is refused instead of being taken and quietly lost.
    const { phone } = accountRepository.profile(userId);
    if (!String(phone ?? '').trim()) {
      throw ApiError.badRequest(
        'phone_required',
        'Add your phone number in your profile before placing an order',
      );
    }
    const fromDishes = this.assertOneRestaurant(
      items.map((item) => {
        const dish = catalogRepository.dishById(item.dishId);
        if (!dish) {
          throw ApiError.badRequest('dish_not_found', `No dish with id ${item.dishId}`);
        }
        return dish.restaurantId;
      }),
    );
    if (restaurantId && !catalogRepository.restaurantById(restaurantId)) {
      throw ApiError.badRequest(
        'restaurant_not_found',
        `No restaurant with id ${restaurantId}`,
      );
    }
    const target = catalogRepository.restaurantById(fromDishes ?? restaurantId);
    if (target && target.status === 'suspended') {
      throw new ApiError(403, 'merchant_suspended', 'This merchant is suspended and cannot take orders');
    }
    if (restaurantId && fromDishes && restaurantId !== fromDishes) {
      throw ApiError.badRequest(
        'restaurant_mismatch',
        'The order names a restaurant its dishes do not belong to',
      );
    }
    const resolvedRestaurantId = restaurantId ?? fromDishes;
    if (!resolvedRestaurantId) {
      throw ApiError.badRequest('restaurant_required', 'An order needs a restaurant');
    }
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
    const nextNumber = 1833 + ordersRepository.all(userId).length;
    const order = {
      id: `order-${nextNumber}`,
      userId,
      restaurantId: resolvedRestaurantId,
      addressId: addressId ?? 'home',
      paymentMethodId: paymentMethodId ?? 'card-1',
      status: 'preparing',
      placedAt: new Date().toISOString(),
      items: priced,
    };
    ordersRepository.insert(userId, order);
    ordersRepository.setCart(userId, []);
    return this.withTotals(order);
  },
};

module.exports = ordersService;
module.exports.ORDER_STATUSES = ORDER_STATUSES;
