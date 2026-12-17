/* The reads more than one screen needs, cached in one place. */
import { request } from './api.js?v=5';
import { esc } from './format.js?v=5';

const store = { catalog: null, catalogError: null, catalogPromise: null, governorates: null, stats: null, statsError: null };

export async function loadCatalog() {
  if (store.catalog) return store.catalog;
  if (!store.catalogPromise) {
    store.catalogPromise = (async () => {
      const rows = [];
      let page = 1;
      let totalPages = 1;
      do {
        const res = await request('/user/restaurants?page=' + page + '&pageSize=100');
        (res.data || []).forEach((r) => rows.push(r));
        totalPages = (res.meta && res.meta.totalPages) || 1;
        page += 1;
      } while (page <= totalPages && page <= 10);
      store.catalog = rows;
      return rows;
    })().catch((e) => { store.catalogError = e; throw e; });
  }
  return store.catalogPromise;
}

export async function loadGovernorates() {
  if (store.governorates) return store.governorates;
  const res = await request('/user/locations');
  const map = {};
  (res.data || []).forEach((g) => { map[g.id] = g.nameEn; });
  store.governorates = map;
  return map;
}

export async function loadStats() {
  if (store.stats || store.statsError) return;
  try {
    store.stats = await request('/admin/stats');
  } catch (e) {
    store.statsError = e;
    if (e.status === 404 || e.status === 401) store.adminApiMissing = true;
  }
}

export async function catalogSummary() {
  const rows = await loadCatalog();
  const gov = await loadGovernorates().catch(() => ({}));
  const reviews = rows.reduce((sum, r) => sum + (r.reviewCount || 0), 0);
  const rated = rows.filter((r) => (r.rating || 0) > 0);
  const avg = rated.length ? rated.reduce((s, r) => s + r.rating, 0) / rated.length : 0;
  const open = rows.filter((r) => r.isOpen).length;
  const byGov = {};
  rows.forEach((r) => { byGov[r.governorateId] = (byGov[r.governorateId] || 0) + 1; });
  const governorates = Object.entries(byGov)
    .map(([id, count]) => ({ id, name: gov[id] || id, count }))
    .sort((a, b) => b.count - a.count);
  const top = rows.slice().sort((a, b) => (b.reviewCount || 0) - (a.reviewCount || 0)).slice(0, 4);
  return { rows, total: rows.length, open, closed: rows.length - open, reviews, avg, governorates, top };
}

export { store };
