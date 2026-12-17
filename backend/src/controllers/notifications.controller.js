'use strict';

const notificationsService = require('../services/notifications.service');

/** The same five answers for the customer app and for the merchant POS. */
function surface(recipientType, recipientIdOf) {
  return {
    list(req, res) {
      res.json(notificationsService.list(recipientType, recipientIdOf(req), req.query));
    },
    markRead(req, res) {
      res.json({ data: notificationsService.markRead(recipientType, recipientIdOf(req), req.params.id) });
    },
    markAllRead(req, res) {
      res.json({ data: notificationsService.markAllRead(recipientType, recipientIdOf(req)) });
    },
    publicKey(req, res) {
      res.json({ data: { publicKey: notificationsService.publicKey() } });
    },
    subscribe(req, res) {
      res.status(201).json({
        data: notificationsService.subscribe(recipientType, recipientIdOf(req), req.body),
      });
    },
    unsubscribe(req, res) {
      const endpoint = req.query.endpoint ?? req.body?.endpoint;
      res.json({ data: notificationsService.unsubscribe(endpoint) });
    },
  };
}

const userNotifications = surface('user', (req) => req.userId);
const merchantNotifications = surface('merchant', (req) => req.restaurant.restaurantId ?? req.restaurant.id);

module.exports = {
  user: userNotifications,
  merchant: merchantNotifications,
  send(req, res) {
    res.status(201).json({ data: notificationsService.send(req.body) });
  },
  pushStatus(req, res) {
    res.json({ data: { pushEnabled: notificationsService.pushEnabled() } });
  },
};
