'use strict';

const { store } = require('./store');
const persist = require('../db/persist');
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
    persist.saveAccount(userId, account.profile);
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
    this.saveAddresses(userId, account);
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
    this.saveAddresses(userId, account);
    return address;
  },
  deleteAddress(userId, addressId) {
    const account = this.account(userId);
    const address = this.address(userId, addressId);
    account.addresses = account.addresses.filter((row) => row.id !== addressId);
    persist.deleteAddress(userId, addressId);
    if (address.isDefault && account.addresses.length > 0) {
      this.markDefault(account, account.addresses[0]);
    }
    this.saveAddresses(userId, account);
  },
  /** A default change touches several rows, so every address of the account is written. */
  saveAddresses(userId, account) {
    for (const row of account.addresses) {
      persist.saveAddress(userId, row);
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
  paymentMethod(userId, paymentMethodId) {
    const method = this.account(userId).paymentMethods.find((row) => row.id === paymentMethodId);
    if (!method) {
      throw ApiError.notFound('payment_method_not_found', 'No such payment method');
    }
    return method;
  },
  updatePaymentMethod(userId, paymentMethodId, patch) {
    const account = this.account(userId);
    const method = this.paymentMethod(userId, paymentMethodId);
    Object.assign(method, patch);
    if (patch.isDefault === true) {
      this.markDefaultPayment(account, method);
    } else if (patch.isDefault === false && method.isDefault) {
      method.isDefault = true;
    }
    this.savePaymentMethods(userId, account);
    return method;
  },
  deletePaymentMethod(userId, paymentMethodId) {
    const account = this.account(userId);
    const method = this.paymentMethod(userId, paymentMethodId);
    account.paymentMethods = account.paymentMethods.filter((row) => row.id !== paymentMethodId);
    persist.deletePaymentMethod(userId, paymentMethodId);
    if (method.isDefault && account.paymentMethods.length > 0) {
      this.markDefaultPayment(account, account.paymentMethods[0]);
    }
    this.savePaymentMethods(userId, account);
  },
  savePaymentMethods(userId, account) {
    for (const row of account.paymentMethods) {
      persist.savePaymentMethod(userId, row);
    }
  },
  markDefaultPayment(account, method) {
    for (const row of account.paymentMethods) {
      row.isDefault = row.id === method.id;
    }
    method.isDefault = true;
  },
  addPaymentMethod(userId, { brand, last4 = '' }) {
    const account = this.account(userId);
    const taken = new Set(account.paymentMethods.map((row) => row.id));
    let n = account.paymentMethods.length + 1;
    while (taken.has(`card-${n}`)) {
      n += 1;
    }
    const paymentMethod = {
      id: `card-${n}`,
      userId,
      brand,
      last4,
      isDefault: account.paymentMethods.length === 0,
    };
    account.paymentMethods.push(paymentMethod);
    persist.savePaymentMethod(userId, paymentMethod);
    return paymentMethod;
  },
};

module.exports = accountRepository;
