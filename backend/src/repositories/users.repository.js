'use strict';

const { store, emptyAccount } = require('./store');

/** The accounts that can sign in. Only the password hash is ever stored. */
const usersRepository = {
  byEmail(email) {
    const wanted = email.trim().toLowerCase();
    return store.users.find((user) => user.email.toLowerCase() === wanted) ?? null;
  },
  byId(id) {
    return store.users.find((user) => user.id === id) ?? null;
  },
  insert({ name, email, phone, passwordHash }) {
    const user = {
      id: `user-${store.nextUserId}`,
      name,
      email,
      phone,
      passwordHash,
      createdAt: new Date().toISOString(),
    };
    store.nextUserId += 1;
    store.users = [...store.users, user];
    store.accounts[user.id] = emptyAccount(user);
    return user;
  },
};

module.exports = usersRepository;
