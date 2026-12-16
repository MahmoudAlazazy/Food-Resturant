'use strict';

const DELIVERY_FEE_EGP = 200;

function orderTotals(items) {
  const subtotalEgp = items.reduce((total, item) => total + item.unitPriceEgp * item.quantity, 0);
  return { subtotalEgp, deliveryFeeEgp: DELIVERY_FEE_EGP, totalEgp: subtotalEgp + DELIVERY_FEE_EGP };
}

module.exports = { DELIVERY_FEE_EGP, orderTotals };
