'use strict';

const { store } = require('./store');
const persist = require('../db/persist');

/** Messages the owner sends, and the devices that can receive them. */
const notificationsRepository = {
  all() {
    return store.notifications;
  },
  forRecipient(recipientType, recipientId) {
    return store.notifications
      .filter((row) => row.recipientType === recipientType && row.recipientId === recipientId)
      .sort((a, b) => String(b.sentAt).localeCompare(String(a.sentAt)));
  },
  byId(id) {
    return store.notifications.find((row) => row.id === id) ?? null;
  },
  insert(notification) {
    store.notifications = [notification, ...store.notifications];
    persist.saveNotification(notification);
    return notification;
  },
  update(notification) {
    store.notifications = store.notifications.map((row) =>
      row.id === notification.id ? notification : row,
    );
    persist.saveNotification(notification);
    return notification;
  },
  subscriptionsFor(recipientType, recipientId) {
    return store.pushSubscriptions.filter(
      (row) => row.recipientType === recipientType && row.recipientId === recipientId,
    );
  },
  subscriptionByEndpoint(endpoint) {
    return store.pushSubscriptions.find((row) => row.endpoint === endpoint) ?? null;
  },
  saveSubscription(subscription) {
    const existing = this.subscriptionByEndpoint(subscription.endpoint);
    store.pushSubscriptions = existing
      ? store.pushSubscriptions.map((row) => (row.endpoint === subscription.endpoint ? subscription : row))
      : [...store.pushSubscriptions, subscription];
    persist.savePushSubscription(subscription);
    return subscription;
  },
  removeSubscription(endpoint) {
    const before = store.pushSubscriptions.length;
    store.pushSubscriptions = store.pushSubscriptions.filter((row) => row.endpoint !== endpoint);
    persist.deletePushSubscription(endpoint);
    return store.pushSubscriptions.length < before;
  },
};

module.exports = notificationsRepository;
