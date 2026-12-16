'use strict';

const { createHash } = require('node:crypto');
const ordersRepository = require('../repositories/orders.repository');
const accountRepository = require('../repositories/account.repository');
const ordersService = require('./orders.service');
const catalogRepository = require('../repositories/catalog.repository');
const ApiError = require('../errors/ApiError');
const { orderTotals } = require('../domain/orderTotals');

// Customer-facing order numbers are account-local and can repeat. A stable
// reference from both IDs prevents the admin details page opening another order.
function adminId({ userId, order }) {
  return createHash('sha256').update(JSON.stringify([userId, order.id])).digest('base64url');
}

/** Name and phone of the customer who placed the order, or nulls when the account is gone. */
function customerOf(userId) {
  try {
    const profile = accountRepository.profile(userId);
    return { customerName: profile.name ?? null, customerPhone: profile.phone ?? null };
  } catch (_) {
    return { customerName: null, customerPhone: null };
  }
}

/** The delivery address and the card on the order, as the detail dialog shows them. */
function deliveryOf(order) {
  const { address, paymentMethod } = ordersService.accountOf(order);
  const deliveryAddress = address
    ? [address.label, address.line, address.city].filter(Boolean).join(' · ')
    : null;
  const payment = paymentMethod
    ? [paymentMethod.brand, paymentMethod.last4 ? `···· ${paymentMethod.last4}` : '']
        .filter(Boolean)
        .join(' ')
    : null;
  return { deliveryAddress, paymentMethodLabel: payment };
}

function summary(entry) {
  const { order } = entry;
  return {
    ...customerOf(entry.userId),
    ...deliveryOf(order),
    id: adminId(entry),
    orderNumber: order.id,
    restaurantId: order.restaurantId,
    restaurantName: catalogRepository.restaurantById(order.restaurantId)?.name ?? null,
    status: order.status,
    placedAt: order.placedAt,
    itemCount: order.items.reduce((count, item) => count + item.quantity, 0),
    ...orderTotals(order.items),
  };
}

function scoped(restaurantId) {
  return ordersRepository.allForAdmin().filter(({ order }) => !restaurantId || order.restaurantId === restaurantId);
}

const adminOrdersService = {
  list({ status, page, pageSize, restaurantId }) {
    const filtered = scoped(restaurantId)
      .filter(({ order }) => !status || order.status === status)
      .sort((a, b) => Date.parse(b.order.placedAt) - Date.parse(a.order.placedAt) || adminId(a).localeCompare(adminId(b)));
    const start = (page - 1) * pageSize;
    return {
      items: filtered.slice(start, start + pageSize).map(summary),
      page, pageSize, total: filtered.length, totalPages: Math.ceil(filtered.length / pageSize),
    };
  },

  byId(id, restaurantId) {
    const records = ordersRepository.allForAdmin();
    let entry = records.find((row) => adminId(row) === id);
    if (!entry) {
      const byNumber = records.filter(({ order }) => order.id === id);
      if (byNumber.length > 1) throw ApiError.conflict('ambiguous_order_number', 'This order number is not unique. Use the ID from the admin order list.');
      [entry] = byNumber;
    }
    if (!entry || (restaurantId && entry.order.restaurantId !== restaurantId)) {
      throw ApiError.notFound('order_not_found', 'No order with this ID');
    }
    return { ...summary(entry), items: entry.order.items.map(({ dishId, name, size, quantity, unitPriceEgp }) => ({
      dishId, name, size, quantity, unitPriceEgp, lineTotalEgp: unitPriceEgp * quantity,
    })) };
  },

  stats({ restaurantId }) {
    const orders = scoped(restaurantId);
    const counts = { preparing: 0, on_the_way: 0, delivered: 0 };
    const popularity = new Map();
    let revenueEgp = 0;
    for (const { order } of orders) {
      counts[order.status] += 1;
      if (order.status !== 'delivered') continue;
      for (const item of order.items) {
        const sales = item.unitPriceEgp * item.quantity;
        revenueEgp += sales;
        const existing = popularity.get(item.dishId) ?? { dishId: item.dishId, name: item.name, quantity: 0, revenueEgp: 0 };
        existing.quantity += item.quantity;
        existing.revenueEgp += sales;
        popularity.set(item.dishId, existing);
      }
    }
    const topDishes = [...popularity.values()]
      .sort((a, b) => b.quantity - a.quantity || b.revenueEgp - a.revenueEgp || a.dishId.localeCompare(b.dishId)).slice(0, 10);
    return { orderCount: orders.length, counts, revenueEgp, topDishes };
  },
};

module.exports = adminOrdersService;
