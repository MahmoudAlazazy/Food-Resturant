'use strict';

const bcrypt = require('bcryptjs');

/** Hashes and checks the account password. Only the hash is ever stored. */
const passwordService = {
  hash(plain) {
    return bcrypt.hashSync(plain, 10);
  },
  matches(plain, hash) {
    if (!hash) return false;
    return bcrypt.compareSync(plain, hash);
  },
};

module.exports = passwordService;
