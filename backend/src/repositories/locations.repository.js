'use strict';

const { store } = require('./store');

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
    return row;
  },
  updateGovernorate(id, patch) {
    store.governorates = store.governorates.map((row) =>
      row.id === id ? { ...row, ...patch } : row,
    );
    return store.governorates.find((row) => row.id === id);
  },
  deleteGovernorate(id) {
    store.governorates = store.governorates.filter((row) => row.id !== id);
    store.centers = store.centers.filter((row) => row.governorateId !== id);
  },
  insertCenter(row) {
    store.centers = [...store.centers, row];
    return row;
  },
  updateCenter(id, patch) {
    store.centers = store.centers.map((row) => (row.id === id ? { ...row, ...patch } : row));
    return store.centers.find((row) => row.id === id);
  },
  deleteCenter(id) {
    store.centers = store.centers.filter((row) => row.id !== id);
  },
};

module.exports = locationsRepository;
