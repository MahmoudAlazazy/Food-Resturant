'use strict';

const config = require('../config');
const notificationsRepository = require('../repositories/notifications.repository');
const usersRepository = require('../repositories/users.repository');
const restaurantAccountsRepository = require('../repositories/restaurantAccounts.repository');
const catalogRepository = require('../repositories/catalog.repository');
const ApiError = require('../errors/ApiError');

/**
 * Web Push, if and only if the server was given VAPID keys.
 *
 * Push is the second step, never the first: the notification is already stored
 * when this runs, so a push service that is down, a subscription that died, or
 * a missing key changes nothing about what the recipient sees in the app.
 */
let webpush = null;
let pushReady = false;
try {
  if (config.vapidPublicKey && config.vapidPrivateKey) {
    webpush = require('web-push');
    webpush.setVapidDetails(config.vapidSubject, config.vapidPublicKey, config.vapidPrivateKey);
    pushReady = true;
  }
} catch (error) {
  pushReady = false;
}

const DEAD_SUBSCRIPTION = new Set([404, 410]);

const notificationsService = {
  /** True when this server can actually deliver a push. */
  pushEnabled: () => pushReady,

  publicKey() {
    return config.vapidPublicKey || null;
  },

  /** The owner sends one message to one customer or one merchant. */
  send({ recipientType, recipientId, title, body }) {
    // A customer is a user row. A merchant is addressed by its restaurant id,
    // which is what the admin panel lists; an account id is accepted too.
    const exists =
      recipientType === 'user'
        ? Boolean(usersRepository.byId(recipientId))
        : Boolean(catalogRepository.restaurantById(recipientId)) ||
          Boolean(restaurantAccountsRepository.byId(recipientId));
    if (!exists) {
      throw ApiError.notFound('recipient_not_found', `No ${recipientType} with id ${recipientId}`);
    }
    const notification = {
      id: `notification-${store.nextId()}`,
      recipientType,
      recipientId,
      title,
      body,
      sentBy: 'owner',
      sentAt: new Date().toISOString(),
      readAt: null,
      deliveredPushAt: null,
    };
    notificationsRepository.insert(notification);
    // Fire and forget: the in-app path must not wait on a push service.
    this.deliver(notification).catch(() => {});
    return notification;
  },

  /** Pushes one notification to every device registered for its recipient. */
  async deliver(notification) {
    if (!pushReady) return { pushed: 0, removed: 0 };
    const subscriptions = notificationsRepository.subscriptionsFor(
      notification.recipientType,
      notification.recipientId,
    );
    let pushed = 0;
    let removed = 0;
    for (const subscription of subscriptions) {
      const payload = JSON.stringify({
        id: notification.id,
        title: notification.title,
        body: notification.body,
        sentAt: notification.sentAt,
      });
      try {
        await webpush.sendNotification(
          {
            endpoint: subscription.endpoint,
            keys: { p256dh: subscription.p256dh, auth: subscription.auth },
          },
          payload,
        );
        pushed += 1;
      } catch (error) {
        const status = error?.statusCode;
        if (DEAD_SUBSCRIPTION.has(status)) {
          // The browser is gone: drop the row instead of retrying forever.
          notificationsRepository.removeSubscription(subscription.endpoint);
          removed += 1;
        }
      }
    }
    if (pushed > 0) {
      const updated = {
        ...notification,
        deliveredPushAt: new Date().toISOString(),
      };
      notificationsRepository.update(updated);
    }
    return { pushed, removed };
  },

  /** One page of a recipient's messages, with the unread count for the bell. */
  list(recipientType, recipientId, { page = 1, pageSize = 20 } = {}) {
    const rows = notificationsRepository.forRecipient(recipientType, recipientId);
    const unreadCount = rows.filter((row) => !row.readAt).length;
    const start = (page - 1) * pageSize;
    return {
      data: rows.slice(start, start + pageSize).map((row) => ({
        id: row.id,
        title: row.title,
        body: row.body,
        sentAt: row.sentAt,
        readAt: row.readAt,
      })),
      meta: {
        page,
        pageSize,
        total: rows.length,
        totalPages: Math.max(1, Math.ceil(rows.length / pageSize)),
        unreadCount,
      },
    };
  },

  markRead(recipientType, recipientId, id) {
    const notification = notificationsRepository.byId(id);
    if (!notification || notification.recipientType !== recipientType || notification.recipientId !== recipientId) {
      throw ApiError.notFound('notification_not_found', `No notification with id ${id}`);
    }
    if (notification.readAt) return { id: notification.id, readAt: notification.readAt };
    const updated = { ...notification, readAt: new Date().toISOString() };
    notificationsRepository.update(updated);
    return { id: updated.id, readAt: updated.readAt };
  },

  markAllRead(recipientType, recipientId) {
    const now = new Date().toISOString();
    let marked = 0;
    for (const row of notificationsRepository.forRecipient(recipientType, recipientId)) {
      if (row.readAt) continue;
      notificationsRepository.update({ ...row, readAt: now });
      marked += 1;
    }
    return { marked, readAt: marked > 0 ? now : null };
  },

  /** A browser registers its push endpoint for one recipient. */
  subscribe(recipientType, recipientId, { endpoint, keys, userAgent }) {
    if (!endpoint || !keys?.p256dh || !keys?.auth) {
      throw ApiError.badRequest(
        'validation_failed',
        'A subscription needs an endpoint and its two keys',
        [{ field: 'endpoint', message: 'endpoint, keys.p256dh and keys.auth are required' }],
      );
    }
    const subscription = {
      id: `push-${endpoint.replace(/[^a-zA-Z0-9]/g, '').slice(-40)}`,
      recipientType,
      recipientId,
      endpoint,
      p256dh: keys.p256dh,
      auth: keys.auth,
      userAgent: userAgent ?? '',
      createdAt: new Date().toISOString(),
    };
    notificationsRepository.saveSubscription(subscription);
    return { endpoint, registered: true };
  },

  unsubscribe(endpoint) {
    const removed = notificationsRepository.removeSubscription(endpoint);
    return { endpoint, removed };
  },
};

// A tiny counter so ids never collide with a row that is already stored.
const store = {
  nextId() {
    const { store: memory } = require('../repositories/store');
    memory.nextNotificationId = (memory.nextNotificationId ?? 1) + 1;
    return String(Date.now()) + '-' + memory.nextNotificationId;
  },
};

module.exports = notificationsService;
