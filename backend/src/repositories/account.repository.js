'use strict';

const { store } = require('./store');
const ApiError = require('../errors/ApiError');

/** Profile, addresses and cards of one account. */
const accountRepository = {
  account(userId) {
    const account = store.accounts[userId];
    if (!account) {
      throw ApiError.notFound('account_not_found', 'No such account');
    }
    return account;
  },
  profile(userId) {
    return this.account(userId).profile;
  },
  updateProfile(userId, patch) {
    const account = this.account(userId);
    account.profile = { ...account.profile, ...patch };
    return account.profile;
  },
  addresses(userId) {
    return this.account(userId).addresses;
  },
  paymentMethods(userId) {
    return this.account(userId).paymentMethods;
  },
  /** The one address with the given id, or a 404 the API can answer with. */
  address(userId, addressId) {
    const address = this.account(userId).addresses.find((row) => row.id === addressId);
    if (!address) {
      throw ApiError.notFound('address_not_found', 'No such address');
    }
    return address;
  },
  addAddress(userId, input) {
    const account = this.account(userId);
    const address = {
      id: this.nextAddressId(account),
      userId,
      label: input.label,
      line: input.line,
      city: input.city,
      details: input.details ?? '',
      notes: input.notes ?? '',
      lat: input.lat ?? null,
      lng: input.lng ?? null,
      isDefault: account.addresses.length === 0,
    };
    if (input.isDefault === true || address.isDefault) {
      this.markDefault(account, address);
    }
    account.addresses.push(address);
    return address;
  },
  updateAddress(userId, addressId, patch) {
    const account = this.account(userId);
    const address = this.address(userId, addressId);
    Object.assign(address, patch);
    if (patch.isDefault === true) {
      this.markDefault(account, address);
    } else if (patch.isDefault === false && address.isDefault) {
      // An account always keeps one default: dropping the flag on the only
      // default address would leave checkout with nothing to preselect.
      address.isDefault = true;
    }
    return address;
  },
  deleteAddress(userId, addressId) {
    const account = this.account(userId);
    const address = this.address(userId, addressId);
    account.addresses = account.addresses.filter((row) => row.id !== addressId);
    if (address.isDefault && account.addresses.length > 0) {
      this.markDefault(account, account.addresses[0]);
    }
  },
  /** Makes one address the default and clears the flag on the others. */
  markDefault(account, address) {
    for (const row of account.addresses) {
      row.isDefault = row.id === address.id;
    }
    address.isDefault = true;
  },
  nextAddressId(account) {
    const taken = new Set(account.addresses.map((row) => row.id));
    let n = account.addresses.length + 1;
    while (taken.has(`address-${n}`)) {
      n += 1;
    }
    return `address-${n}`;
  },
  addPaymentMethod(userId, { brand, last4 = '' }) {
    const account = this.account(userId);
    const paymentMethod = {
      id: `card-${account.paymentMethods.length + 1}`,
      userId,
      brand,
      last4,
      isDefault: account.paymentMethods.length === 0,
    };
    account.paymentMethods.push(paymentMethod);
    return paymentMethod;
  },
};

module.exports = accountRepository;
