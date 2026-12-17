'use strict';

const { store } = require('./store');
const persist = require('../db/persist');

/** Governorates and the centers inside them. */
const locationsRepository = {
  governorates() {
    return store.governorates;
  },
  governorateById(id) {
    return store.governorates.find((row) => row.id === id) ?? null;
  },
  centers(governorateId) {
    return governorateId
      ? store.centers.filter((row) => row.governorateId === governorateId)
      : store.centers;
  },
  centerById(id) {
    return store.centers.find((row) => row.id === id) ?? null;
  },
  insertGovernorate(row) {
    store.governorates = [...store.governorates, row];
    persist.saveGovernorate(row, 'last');
    return row;
  },
  updateGovernorate(id, patch) {
    store.governorates = store.governorates.map((row) =>
      row.id === id ? { ...row, ...patch } : row,
    );
    const updated = store.governorates.find((row) => row.id === id);
    if (updated) persist.saveGovernorate(updated);
    return updated;
  },
  deleteGovernorate(id) {
    store.governorates = store.governorates.filter((row) => row.id !== id);
    store.centers = store.centers.filter((row) => row.governorateId !== id);
    persist.deleteGovernorate(id);
  },
  insertCenter(row) {
    store.centers = [...store.centers, row];
    persist.saveCenter(row, 'last');
    return row;
  },
  updateCenter(id, patch) {
    store.centers = store.centers.map((row) => (row.id === id ? { ...row, ...patch } : row));
    const updated = store.centers.find((row) => row.id === id);
    if (updated) persist.saveCenter(updated);
    return updated;
  },
  deleteCenter(id) {
    store.centers = store.centers.filter((row) => row.id !== id);
    persist.deleteCenter(id);
  },
};

module.exports = locationsRepository;
