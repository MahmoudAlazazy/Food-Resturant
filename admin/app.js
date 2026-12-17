/* Madar Admin — owner panel for the Madar marketplace.
   Plain browser app: hash routes, fetch, no build step. */
'use strict';

const API = 'https://madar-food-api.onrender.com/api';
const TOKEN_KEY = 'madar-admin-token';
const PREVIEW_KEY = 'madar-admin-preview';

const state = {
  token: sessionStorage.getItem(TOKEN_KEY) || '',
  owner: null,
  preview: sessionStorage.getItem(PREVIEW_KEY) === '1',
  catalog: null,
  catalogError: null,
  catalogPromise: null,
  governorates: null,
  stats: null,
  statsError: null,
  adminApiMissing: false,
  route: '',
};

class ApiError extends Error {
  constructor(status, code, message) { super(message); this.status = status; this.code = code; }
}

async function api(path, options = {}) {
  const headers = {};
  if (state.token) headers.Authorization = 'Bearer ' + state.token;
  if (options.body !== undefined) headers['Content-Type'] = 'application/json';
  let res;
  try {
    res = await fetch(API + path, {
      method: options.method || 'GET',
      headers,
      body: options.body === undefined ? undefined : JSON.stringify(options.body),
    });
  } catch (e) {
    throw new ApiError(0, 'network_error', 'The API could not be reached.');
  }
  let payload = null;
  try { payload = await res.json(); } catch (_) { /* empty body */ }
  if (!res.ok) {
    const err = (payload && (payload.error || payload)) || {};
    throw new ApiError(res.status, err.code || 'http_error', err.message || ('Request failed (' + res.status + ')'));
  }
  return payload;
}

const esc = (s) => String(s == null ? '' : s).replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
const nf = (n) => (n == null || Number.isNaN(Number(n)) ? '—' : Number(n).toLocaleString('en-US'));

function toast(message, isError) {
  const el = document.createElement('div');
  el.className = 'toast' + (isError ? ' err' : '');
  el.textContent = message;
  document.body.appendChild(el);
  setTimeout(() => el.remove(), 3200);
}

const ICON = {
  overview: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="3" width="7" height="9" rx="2"/><rect x="14" y="3" width="7" height="5" rx="2"/><rect x="14" y="12" width="7" height="9" rx="2"/><rect x="3" y="16" width="7" height="5" rx="2"/></svg>',
  merchants: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M3 9.5 5 4h14l2 5.5"/><path d="M4 9.5h16v9a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2z"/><path d="M9 20v-5h6v5"/></svg>',
  customers: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><circle cx="9" cy="8" r="3.4"/><path d="M3 20c0-3.2 2.7-5.4 6-5.4s6 2.2 6 5.4"/><path d="M16 5.2a3.4 3.4 0 0 1 0 5.6"/><path d="M17.5 14.9c2.1.6 3.5 2.3 3.5 4.6"/></svg>',
  messages: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M20 14.5a2 2 0 0 1-2 2H8l-4 3.5V6a2 2 0 0 1 2-2h12a2 2 0 0 1 2 2z"/><path d="M8.5 8.5h7M8.5 12h4.5"/></svg>',
  pages: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M6 3h9l4 4v14H6z"/><path d="M14 3v5h5"/><path d="M9 13h6M9 17h4"/></svg>',
  bell: '<svg width="23" height="23" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M18 8a6 6 0 1 0-12 0c0 6-2 7-2 7h16s-2-1-2-7"/><path d="M10.5 20a2 2 0 0 0 3 0"/></svg>',
  search: '<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round"><circle cx="11" cy="11" r="6.5"/><path d="M16 16l4.5 4.5"/></svg>',
  star: '<svg viewBox="0 0 24 24" fill="currentColor"><path d="M12 3l2.6 5.6 6.1.9-4.4 4.3 1 6.1L12 17l-5.3 2.9 1-6.1L3.3 9.5l6.1-.9z"/></svg>',
  chevron: '<svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg>',
  warning: '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round"><path d="M12 4l9 16H3z"/><path d="M12 10v4M12 17h.01"/></svg>',
};

const mark = (size) => `<svg width="${size}" height="${size}" viewBox="0 0 48 48" fill="none" stroke="url(#mk)" stroke-width="4.6" stroke-linecap="round" stroke-linejoin="round">
  <defs><linearGradient id="mk" x1="0" y1="0" x2="48" y2="48"><stop stop-color="#6BD16A"/><stop offset="1" stop-color="#0D8548"/></linearGradient></defs>
  <circle cx="24" cy="24" r="18"/><path d="M7 23q17-10 34 0"/><path d="M18 23q5 8 1 18"/><path d="M30 23q-5 8-1 18"/></svg>`;

/* ---------- shared catalog read (public endpoints, real data) ---------- */

async function loadCatalog() {
  if (state.catalog) return state.catalog;
  if (!state.catalogPromise) {
    state.catalogPromise = (async () => {
      const rows = [];
      let page = 1;
      let totalPages = 1;
      do {
        const res = await api('/user/restaurants?page=' + page + '&pageSize=100');
        (res.data || []).forEach((r) => rows.push(r));
        totalPages = (res.meta && res.meta.totalPages) || 1;
        page += 1;
      } while (page <= totalPages && page <= 10);
      state.catalog = rows;
      return rows;
    })().catch((e) => { state.catalogError = e; throw e; });
  }
  return state.catalogPromise;
}

async function loadGovernorates() {
  if (state.governorates) return state.governorates;
  const res = await api('/user/locations');
  const map = {};
  (res.data || []).forEach((g) => { map[g.id] = g.nameEn; });
  state.governorates = map;
  return map;
}

async function loadStats() {
  if (state.stats || state.statsError) return;
  try {
    state.stats = await api('/admin/stats');
  } catch (e) {
    state.statsError = e;
    if (e.status === 404 || e.status === 401) state.adminApiMissing = true;
  }
}

/* ---------- chrome ---------- */

function sidebar(active) {
  const counts = state.stats ? state.stats.merchants : null;
  const customers = state.stats ? state.stats.customers : null;
  const link = (key, label, icon, badge) => `
    <a href="#/${key}" class="${active === key ? 'on' : ''}">${icon}${label}${badge ? `<span class="badge">${badge}</span>` : ''}</a>`;
  const merchantBadge = counts ? nf(counts.total) : (state.catalog ? nf(state.catalog.length) : '');
  const customerBadge = customers ? nf(customers.total) : '';
  return `<aside class="side">
    <div class="lights"><i style="background:#F04444"></i><i style="background:#FFC544"></i><i style="background:#65C854"></i></div>
    <div class="logo">${mark(42)}<div class="word"><b>Madar</b><br>Admin</div></div>
    <nav class="nav">
      <div class="sec">Platform</div>
      ${link('overview', 'Overview', ICON.overview)}
      ${link('merchants', 'Merchants', ICON.merchants, merchantBadge)}
      ${link('customers', 'Customers', ICON.customers, customerBadge)}
      ${link('messages', 'Messages', ICON.messages)}
      ${link('pages', 'Pages', ICON.pages)}
    </nav>
    <div class="spacer"></div>
    ${state.preview ? '<div class="status-card" style="background:#FFF8EC;border-color:#F3E3C4"><div class="row1" style="color:#9A6209"><i style="background:#D9A441;box-shadow:0 0 0 3px #FBEFD9"></i>Preview mode</div><div class="row2">The admin API is not connected, so nothing here can change data.</div></div>' : ''}
    <div class="owner-card">
      <div class="av">MM</div>
      <div><div class="nm">${esc(state.owner ? state.owner.name : 'Mahmoud Mohamed')}</div><div class="rl">Platform owner</div></div>
      <svg class="out" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M15 17l5-5-5-5"/><path d="M20 12H9"/><path d="M12 4H6a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2h6"/></svg>
    </div>
  </aside>`;
}

function topbar(options) {
  const search = options.search
    ? `<label class="search">${ICON.search}<input id="top-search" type="search" placeholder="${esc(options.placeholder || 'Search...')}" value="${esc(options.value || '')}" autocomplete="off"></label>`
    : '<div class="search" style="background:transparent"></div>';
  const who = state.preview
    ? `<span class="chip-preview">Preview</span>`
    : `<div class="person"><div class="av">MM</div><span class="nm">${esc((state.owner && state.owner.name) || 'Owner')}</span>
        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#535E71" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M6 9l6 6 6-6"/></svg></div>`;
  return `<div class="topbar">${search}<div class="top-right">
    ${state.preview ? who : `<div class="icon-btn" title="Signed in">${ICON.bell}</div>` + who}
    <button class="linkbtn" id="sign-out" style="margin-left:6px">${state.preview ? 'Exit preview' : 'Sign out'}</button>
  </div></div>`;
}

function shell(active, content, options = {}) {
  return `<div class="shell">${sidebar(active)}
    <div class="main">${topbar(options)}<div class="content">${content}</div></div>
  </div>`;
}

function heading(title, subtitle, icon, action) {
  return `<div class="head"><div class="tile">${icon}</div>
    <div class="tx"><h1>${esc(title)}</h1><p>${esc(subtitle)}</p></div>
    ${action ? `<div class="actions">${action}</div>` : ''}</div>`;
}

/* ---------- login ---------- */

function loginView() {
  return `<div class="light">
    <section class="left"><div style="width:380px">
      <div style="display:flex;align-items:center;gap:11px;margin-bottom:52px">${mark(36)}
        <div style="font-size:16px;font-weight:800;letter-spacing:.01em">Madar <span style="color:#0D8548">Admin</span></div></div>
      <div style="font-size:11px;font-weight:700;letter-spacing:.16em;text-transform:uppercase;color:#0D8548">Platform owner</div>
      <h1 style="font-size:34px;line-height:1.12;letter-spacing:-1px;font-weight:800;margin-top:12px">Sign in to run the marketplace.</h1>
      <p style="color:#535E71;font-size:13.5px;line-height:1.6;margin-top:12px">Merchants, customers and reviews for all of Madar, in one panel.</p>
      <form id="login-form" style="margin-top:30px">
        <div class="field" style="margin-top:0"><label for="email">Email</label>
          <div class="input focus">
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="5" width="18" height="14" rx="3"/><path d="M4 7l8 6 8-6"/></svg>
            <input id="email" name="email" type="email" required autocomplete="username" placeholder="owner@madar.food"
              style="border:none;outline:none;flex:1;font:inherit;color:var(--ink);background:transparent">
          </div></div>
        <div class="field"><label for="password">Password</label>
          <div class="input">
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><rect x="4" y="10" width="16" height="10" rx="3"/><path d="M8 10V7.5a4 4 0 0 1 8 0V10"/></svg>
            <input id="password" name="password" type="password" required autocomplete="current-password" placeholder="Your password"
              style="border:none;outline:none;flex:1;font:inherit;color:var(--ink);background:transparent">
          </div></div>
        <div class="row"><span class="cb"><span class="box"><svg width="11" height="11" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3.4" stroke-linecap="round" stroke-linejoin="round"><path d="M5 12.5l4.5 4.5L19 7"/></svg></span>Keep me signed in</span></div>
        <div id="login-error" style="display:none;margin-top:12px;background:#FDECEC;border:1px solid #F6D2D2;color:#8C1D18;border-radius:10px;padding:9px 11px;font-size:12px;line-height:1.5"></div>
        <button class="btn" type="submit" id="login-submit" style="border:none;width:100%;cursor:pointer;font-family:inherit">
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round"><path d="M14 4h3a3 3 0 0 1 3 3v10a3 3 0 0 1-3 3h-3"/><path d="M10 8l4 4-4 4"/><path d="M14 12H4"/></svg>
          Sign in</button>
      </form>
      <div id="preview-block" style="margin-top:14px;text-align:center">
        <button class="linkbtn" id="preview-enter" type="button">Preview the panel without signing in</button>
        <div style="font-size:11px;color:#8792A4;margin-top:5px;line-height:1.5">Read-only, public catalog data. Owner sign-in loads customers, orders and the platform totals.</div>
      </div>
      <div class="foot">Owner access only. Merchants sign in from the <b>Madar POS</b>.</div>
      <div style="display:flex;gap:18px;margin-top:44px;font-size:11.5px;color:#8792A4"><span>© 2026 Madar Food</span><span>Cairo, Egypt</span></div>
    </div></section>
    <section class="right"><div class="frame">
      <div class="photo"></div><div class="wash"></div>
      <div class="cap"><h3>Every merchant on the platform, in one list.</h3>
      </div>
    </div></section>
  </div>`;
}

function bindLogin() {
  const form = document.getElementById('login-form');
  const errorBox = document.getElementById('login-error');
  const submit = document.getElementById('login-submit');

  form.addEventListener('submit', async (event) => {
    event.preventDefault();
    errorBox.style.display = 'none';
    submit.disabled = true;
    submit.textContent = 'Signing in…';
    try {
      const res = await api('/admin/auth/login', {
        method: 'POST',
        body: { email: form.email.value.trim(), password: form.password.value },
      });
      const payload = res.data || res;
      state.token = payload.token;
      state.owner = payload.owner || null;
      state.preview = false;
      sessionStorage.setItem(TOKEN_KEY, state.token);
      sessionStorage.removeItem(PREVIEW_KEY);
      location.hash = '#/overview';
    } catch (e) {
      errorBox.style.display = 'block';
      if (e.status === 404 || e.status === 0) {
        errorBox.textContent = 'The admin API could not be reached. You can preview the panel in the meantime.';
      } else if (e.status === 401) {
        errorBox.textContent = 'That email and password did not match the owner account.';
      } else {
        errorBox.textContent = e.message;
      }
    } finally {
      submit.disabled = false;
      submit.innerHTML = 'Sign in';
    }
  });

  document.getElementById('preview-enter').addEventListener('click', () => {
    state.preview = true;
    sessionStorage.setItem(PREVIEW_KEY, '1');
    location.hash = '#/overview';
  });
}

function bindChrome() {
  const out = document.getElementById('sign-out');
  if (!out) return;
  out.addEventListener('click', () => {
    state.token = '';
    state.owner = null;
    state.preview = false;
    sessionStorage.removeItem(TOKEN_KEY);
    sessionStorage.removeItem(PREVIEW_KEY);
    location.hash = '#/login';
  });
}

/* ---------- helpers for data-backed views ---------- */

const dash = '<span class="dash">—</span>';

function banner(text, kind) {
  return `<div class="banner ${kind === 'grey' ? 'grey' : ''}">${ICON.warning}<span>${esc(text)}</span></div>`;
}

function emptyState(title, subtitle, endpoint) {
  return `<div class="empty"><div class="ic">${ICON.warning}</div>
    <div class="t">${esc(title)}</div>
    <div class="s">${esc(subtitle)}${endpoint ? ` <code>${esc(endpoint)}</code>` : ''}</div></div>`;
}

function initials(name) {
  const parts = String(name || '').trim().split(/\s+/).filter(Boolean);
  if (!parts.length) return '—';
  if (/[\u0600-\u06FF]/.test(parts[0])) return parts[0].slice(0, 2);
  return (parts[0][0] + (parts[1] ? parts[1][0] : '')).toUpperCase();
}

function isArabic(text) { return /[\u0600-\u06FF]/.test(String(text || '')); }

async function catalogSummary() {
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

/* ---------- overview ---------- */

async function overviewView() {
  const stats = state.stats;
  const summary = await catalogSummary().catch(() => null);
  const merchantsTotal = stats ? stats.merchants.total : summary ? summary.total : null;
  const customersTotal = stats ? stats.customers.total : null;
  const ordersTotal = stats ? stats.orders.total : null;
  const reviewsTotal = stats ? stats.reviews.total : summary ? summary.reviews : null;

  const sub = stats
    ? `${nf(stats.merchants.total)} merchants across ${nf(stats.governorates.length)} governorates`
    : summary
      ? `${nf(summary.total)} merchants in the public catalog`
      : 'The platform at a glance';

  const kpi = (label, value, subline, icon) => `<div class="card kpi">
    <div class="top"><span class="lab">${label}</span><span class="ico">${icon}</span></div>
    <div class="val">${value == null ? dash : nf(value)}</div>
    <div class="sub">${subline}</div></div>`;

  const merchantsSub = stats
    ? `${nf(stats.merchants.active)} active · ${nf(stats.merchants.suspended)} suspended`
    : summary ? `${nf(summary.open)} open for orders · ${nf(summary.closed)} closed for orders` : 'No data yet';

  const govRows = stats
    ? stats.governorates.slice(0, 6)
    : summary ? summary.governorates.slice(0, 6) : [];
  const maxGov = govRows.reduce((m, g) => Math.max(m, g.count), 1);

  const topRows = stats ? stats.topMerchants.slice(0, 4) : summary ? summary.top : [];

  const content = `
    ${heading('Platform Overview', sub, `<svg width="40" height="40" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><path d="M4 19a8 8 0 1 1 16 0"/><path d="M12 19l4-5.5"/><circle cx="12" cy="19" r="1.3" fill="currentColor" stroke="none"/><path d="M4 19h16"/></svg>`)}
    ${stats ? '' : banner(state.statsError && state.statsError.status === 401
      ? 'Signed-out view: merchant figures come from the public catalog. Sign in as the owner to load customers, orders and the platform review total.'
      : 'The platform stats endpoint is not live yet. Merchant figures below come from the public catalog; orders and customers show a dash until /admin/stats answers.', 'grey')}
    <div class="kpis" style="margin-top:10px">
      ${kpi('Merchants', merchantsTotal, merchantsSub, ICON.merchants)}
      ${kpi('Customers', customersTotal, stats ? nf(stats.customers.newThisMonth) + ' joined this month' : 'Waiting for the stats endpoint', ICON.customers)}
      ${kpi('Orders', ordersTotal, stats ? nf(stats.orders.last7Days) + ' in the last 7 days' : 'Waiting for the stats endpoint', '<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M5 8h14l-1.2 11a2 2 0 0 1-2 1.8H8.2a2 2 0 0 1-2-1.8z"/><path d="M9 8V6a3 3 0 0 1 6 0v2"/></svg>')}
      ${kpi('Reviews', reviewsTotal, stats ? 'average ' + (stats.reviews.averageRating || 0).toFixed(1) + ' across the platform' : 'Merchant review counts, from the catalog', ICON.star.replace('<svg', '<svg width="20" height="20"'))}
    </div>

    <div class="grid">
      <div class="card chart-card">
        <div class="card-head"><div><h3>Orders this week</h3><p>Daily orders across all merchants</p></div>
          <div class="right"><div class="big">${stats ? nf(stats.orders.last7Days) : dash}</div><div class="cap">orders · last 7 days</div></div></div>
        <div style="height:186px;display:grid;place-items:center">
          <div class="empty" style="padding:0"><div class="t">No daily order series yet</div>
            <div class="s">The stats endpoint returns totals, not a per-day breakdown.</div></div>
        </div>
      </div>
      <div class="card gov">
        <div class="card-head"><div><h3>Merchants by governorate</h3><p>Top ${govRows.length || 6} of ${stats ? stats.governorates.length : summary ? summary.governorates.length : '—'}</p></div></div>
        ${govRows.length ? govRows.map((g) => `<div class="gov-row"><span class="nm ${isArabic(g.name) ? 'ar' : ''}">${esc(g.name)}</span>
          <span class="track"><span class="fill" style="width:${Math.round((g.count / maxGov) * 100)}%"></span></span>
          <span class="n">${nf(g.count)}</span></div>`).join('') : emptyState('No governorate data', 'It arrives with the merchant list.', '')}
      </div>

      <div class="card table-card">
        <div class="hd"><div><h3>Top merchants</h3><p>Ranked by number of reviews</p></div>
          <a href="#/merchants">View all merchants ${ICON.chevron}</a></div>
        <table class="fixed"><thead><tr><th style="width:38%">Merchant</th><th style="width:16%">Governorate</th><th style="width:14%">Rating</th><th style="width:14%">Reviews</th><th style="width:18%">Status</th></tr></thead>
        <tbody>
        ${topRows.length ? topRows.map((m) => `<tr>
          <td><div class="merch"><div class="av ${isArabic(m.name) ? 'ar' : ''}">${esc(initials(m.name))}</div>
            <div><div class="nm ${isArabic(m.name) ? 'ar' : ''}">${esc(m.name)}</div><div class="ad ${isArabic(m.address) ? 'ar' : ''}">${esc(m.address || '')}</div></div></div></td>
          <td><span class="gov-name">${esc((summary && summary.governorates.find((g) => g.id === m.governorateId) || {}).name || m.governorateName || '—')}</span></td>
          <td><span class="rate">${ICON.star}${(m.rating || 0).toFixed(1)}</span></td>
          <td>${nf(m.reviewCount)}</td>
          <td><span class="status ${m.status === 'suspended' ? 'off' : ''}"><i></i>${m.status === 'suspended' ? 'Suspended' : 'Active'}</span></td></tr>`).join('')
        : '<tr class="row-empty"><td colspan="5">No merchants yet.</td></tr>'}
        </tbody></table>
      </div>

      <div class="card att">
        <div class="card-head" style="margin-bottom:4px"><div><h3>Needs attention</h3><p>From the catalog data</p></div></div>
        <div class="att-row"><div class="ico amber"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round"><circle cx="12" cy="12" r="8.5"/><path d="M12 7.5V12l3 1.8"/></svg></div>
          <div><div class="tt">${stats ? nf(stats.merchants.suspended) + ' merchants are suspended' : summary ? nf(summary.closed) + ' merchants are closed for orders' : '—'}</div><div class="ss">${stats ? 'Blocked from taking orders' : 'The merchant has switched ordering off'}</div></div>
          <a class="go" href="#/merchants">Review ${ICON.chevron}</a></div>
        <div class="att-row"><div class="ico blue">${ICON.star.replace('<svg', '<svg width="18" height="18"')}</div>
          <div><div class="tt">${summary ? nf(summary.rows.filter((r) => !r.reviewCount).length) : '—'} merchants have no reviews</div><div class="ss">No rating shown in the app</div></div>
          <a class="go" href="#/merchants">View ${ICON.chevron}</a></div>
        <div class="att-row"><div class="ico mintbg"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round"><path d="M4 12h16"/><path d="M12 4v16"/></svg></div>
          <div><div class="tt">${summary ? nf(summary.governorates.length) : '—'} governorates covered</div><div class="ss">Across the public catalog</div></div></div>
      </div>
    </div>`;
  return content;
}

/* ---------- merchants ---------- */

const merchantState = { rows: [], q: '', page: 1, pageSize: 8, fromAdmin: false, error: null };

async function loadMerchants() {
  merchantState.error = null;
  try {
    const res = await api('/admin/merchants?page=1&pageSize=100');
    merchantState.rows = res.data || [];
    merchantState.fromAdmin = true;
  } catch (e) {
    merchantState.error = e;
    const rows = await loadCatalog();
    merchantState.rows = rows.map((r) => ({ ...r, status: r.isOpen === false ? 'closed' : 'active' }));
    merchantState.fromAdmin = false;
  }
}

function merchantRowsHtml() {
  const q = merchantState.q.trim().toLowerCase();
  const rows = merchantState.rows.filter((m) => !q || String(m.name || '').toLowerCase().includes(q) || String(m.address || '').toLowerCase().includes(q));
  const start = (merchantState.page - 1) * merchantState.pageSize;
  const visible = rows.slice(start, start + merchantState.pageSize);
  if (!visible.length) return '<tr class="row-empty"><td colspan="6">No merchants match that search.</td></tr>';
  return visible.map((m) => {
    const suspended = m.status === 'suspended' || m.status === 'closed';
    return `<tr class="${suspended ? 'susp' : ''}">
      <td><div class="merch"><div class="av ${isArabic(m.name) ? 'ar' : ''}">${esc(initials(m.name))}</div>
        <div><div class="nm ${isArabic(m.name) ? 'ar' : ''}">${esc(m.name)}</div><div class="ad ${isArabic(m.address) ? 'ar' : ''}">${esc(m.address || '')}</div></div></div></td>
      <td><span class="gov-name">${esc(m.governorateName || m.governorateId || '—')}</span></td>
      <td><span class="rate">${ICON.star}${(m.rating || 0).toFixed(1)}</span></td>
      <td>${nf(m.reviewCount)}</td>
      <td>${m.deliveryFeeEgp == null ? '—' : (m.deliveryFeeEgp === 0 ? 'Free' : nf(m.deliveryFeeEgp) + ' EGP')}<div class="two">${m.deliveryMinutes ? m.deliveryMinutes + ' min' : ''}</div></td>
      <td>${merchantState.fromAdmin
        ? `<span class="status ${suspended ? 'susp' : ''}"><i></i>${suspended ? 'Suspended' : 'Active'}</span>`
        : `<span class="status ${suspended ? 'off' : ''}"><i></i>${suspended ? 'Closed for orders' : 'Open for orders'}</span>`}</td>
      ${merchantState.fromAdmin ? `<td><button class="act ${suspended ? 'on' : 'sus'}" data-toggle="${esc(m.id)}">${suspended ? 'Activate' : 'Suspend'}</button></td>` : ''}
    </tr>`;
  }).join('');
}

function merchantCount() {
  const q = merchantState.q.trim().toLowerCase();
  return merchantState.rows.filter((m) => !q || String(m.name || '').toLowerCase().includes(q) || String(m.address || '').toLowerCase().includes(q)).length;
}

async function merchantsView() {
  await loadMerchants();
  const total = merchantState.rows.length;
  const govNames = await loadGovernorates().catch(() => ({}));
  merchantState.rows.forEach((m) => { if (!m.governorateName) m.governorateName = govNames[m.governorateId] || ''; });
  const count = merchantCount();
  const pages = Math.max(1, Math.ceil(count / merchantState.pageSize));
  return `
    ${heading('Merchants', merchantState.fromAdmin ? `${nf(total)} merchants on the platform` : `${nf(total)} merchants in the public catalog`,
      ICON.merchants,
      `<button class="btn-green" id="export-merchants"><svg width="19" height="19" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M12 4v11"/><path d="M8 11l4 4 4-4"/><path d="M4 19h16"/></svg>Export CSV</button>`)}
    ${merchantState.fromAdmin ? '' : banner('Read-only for now: this list comes from the public catalog because /admin/merchants is not live yet, so suspend and activate are not shown.', 'grey')}
    <div class="filters">
      <div class="fsearch" style="max-width:none">
        ${ICON.search}
        <input id="merchant-search" type="search" placeholder="Search by merchant name or address..." value="${esc(merchantState.q)}"
          style="border:none;outline:none;background:transparent;font:inherit;color:var(--ink);flex:1">
      </div>
    </div>
    <div class="card table-card" style="margin-top:12px">
      <div class="hd"><div><h3>All merchants</h3><div class="cnt" id="merchant-count">${nf(count)} results${merchantState.fromAdmin ? ' · suspended merchants stop taking orders immediately' : ''}</div></div></div>
      <table class="fixed"><thead><tr><th style="width:30%">Merchant</th><th style="width:14%">Governorate</th><th style="width:9%">Rating</th><th style="width:9%">Reviews</th><th style="width:12%">Delivery</th><th style="width:14%">Status</th>${merchantState.fromAdmin ? '<th style="width:15%">Action</th>' : ''}</tr></thead>
        <tbody id="merchant-rows">${merchantRowsHtml()}</tbody></table>
      <div class="pager">
        <div class="info" id="merchant-range">Showing <b>${count ? 1 : 0}–${Math.min(merchantState.pageSize, count)}</b> of <b>${nf(count)}</b> merchants</div>
        <div class="sp"></div>
        <div class="pg" id="m-prev">‹</div><div class="pg on" id="m-page">${merchantState.page}</div><div class="pg" id="m-next">›</div>
        <span class="info" style="margin-left:8px">page ${merchantState.page} of ${pages}</span>
      </div>
    </div>`;
}

function bindMerchants() {
  const search = document.getElementById('merchant-search');
  const rows = document.getElementById('merchant-rows');
  const count = document.getElementById('merchant-count');
  const range = document.getElementById('merchant-range');
  const pageEl = document.getElementById('m-page');
  const refresh = () => {
    merchantState.page = 1;
    rows.innerHTML = merchantRowsHtml();
    const n = merchantCount();
    count.textContent = `${nf(n)} results${merchantState.fromAdmin ? ' · suspended merchants stop taking orders immediately' : ''}`;
    range.innerHTML = `Showing <b>${n ? 1 : 0}–${Math.min(merchantState.pageSize, n)}</b> of <b>${nf(n)}</b> merchants`;
    pageEl.textContent = merchantState.page;
  };
  if (search) search.addEventListener('input', (e) => { merchantState.q = e.target.value; refresh(); });
  document.getElementById('m-prev').addEventListener('click', () => {
    if (merchantState.page > 1) { merchantState.page -= 1; refresh(); }
  });
  document.getElementById('m-next').addEventListener('click', () => {
    const pages = Math.max(1, Math.ceil(merchantCount() / merchantState.pageSize));
    if (merchantState.page < pages) { merchantState.page += 1; refresh(); }
  });
  document.getElementById('export-merchants').addEventListener('click', () => {
    const rowsCsv = [['name', 'address', 'governorate', 'rating', 'reviews', 'delivery_fee_egp', 'status']]
      .concat(merchantState.rows.map((m) => [m.name, m.address, m.governorateName || '', m.rating, m.reviewCount, m.deliveryFeeEgp, m.status]));
    const csv = rowsCsv.map((r) => r.map((v) => `"${String(v == null ? '' : v).replace(/"/g, '""')}"`).join(',')).join('\n');
    const url = URL.createObjectURL(new Blob([csv], { type: 'text/csv' }));
    const a = document.createElement('a');
    a.href = url; a.download = 'madar-merchants.csv'; a.click();
    URL.revokeObjectURL(url);
  });
  document.querySelectorAll('[data-toggle]').forEach((btn) => {
    btn.addEventListener('click', async () => {
      const id = btn.getAttribute('data-toggle');
      const row = merchantState.rows.find((m) => m.id === id);
      if (!row) return;
      const next = row.status === 'suspended' ? 'active' : 'suspended';
      btn.disabled = true;
      try {
        await api('/admin/merchants/' + encodeURIComponent(id), { method: 'PATCH', body: { status: next } });
        row.status = next;
        toast(next === 'suspended' ? 'Merchant suspended.' : 'Merchant activated.');
        document.getElementById('merchant-rows').innerHTML = merchantRowsHtml();
        bindMerchants();
      } catch (e) {
        toast(e.message, true);
        btn.disabled = false;
      }
    });
  });
}

/* ---------- customers ---------- */

async function customersView() {
  let rows = null;
  let error = null;
  try {
    const res = await api('/admin/customers?page=1&pageSize=50');
    rows = res.data || [];
  } catch (e) { error = e; }

  const body = rows && rows.length
    ? rows.map((c) => `<tr>
        <td><div class="merch"><div class="av">${esc(initials(c.name))}</div>
          <div><div class="nm">${esc(c.name)}</div><div class="ad">${esc(c.email || '')}</div></div></div></td>
        <td>${esc(c.phone || '—')}</td><td><span class="gov-name">${esc(c.city || '—')}</span></td>
        <td>${nf(c.ordersCount)}</td><td><span class="gov-name">${esc(c.joinedAt ? new Date(c.joinedAt).toLocaleDateString('en-GB', { day: '2-digit', month: 'short', year: 'numeric' }) : '—')}</span></td>
        <td><span class="status ${c.status === 'blocked' ? 'susp' : ''}"><i></i>${c.status === 'blocked' ? 'Blocked' : 'Active'}</span></td></tr>`).join('')
    : '';

  return `
    ${heading('Customers', rows ? `${nf(rows.length)} customers` : 'The people ordering on Madar', ICON.customers)}
    ${error ? banner('The customer list is not live yet: /admin/customers does not answer. This screen fills in as soon as it does.', 'grey') : ''}
    <div class="filters">
      <div class="fsearch" style="max-width:none">${ICON.search}
        <input id="customer-search" type="search" placeholder="Search by name, email or phone..." ${rows ? '' : 'disabled'}
          style="border:none;outline:none;background:transparent;font:inherit;color:var(--ink);flex:1"></div>
    </div>
    <div class="card table-card" style="margin-top:12px">
      <div class="hd"><div><h3>All customers</h3><div class="cnt">${rows ? nf(rows.length) + ' results · newest accounts first' : 'Waiting for the customers endpoint'}</div></div></div>
      <table class="fixed"><thead><tr><th style="width:34%">Customer</th><th style="width:19%">Phone</th><th style="width:13%">City</th><th style="width:10%">Orders</th><th style="width:14%">Joined</th><th style="width:10%">Status</th></tr></thead>
        <tbody>${body || `<tr class="row-empty"><td colspan="6">${emptyState('Customers are not connected yet', 'The panel reads them from', '/admin/customers')}</td></tr>`}</tbody></table>
      ${rows ? '' : `<div class="pager"><div class="info">No rows to page yet</div></div>`}
    </div>`;
}

function bindCustomers() {
  const search = document.getElementById('customer-search');
  if (!search) return;
  search.addEventListener('input', (e) => {
    const q = e.target.value.trim().toLowerCase();
    document.querySelectorAll('.table-card tbody tr').forEach((tr) => {
      tr.style.display = !q || tr.textContent.toLowerCase().includes(q) ? '' : 'none';
    });
  });
}

/* ---------- messages ---------- */

const messageState = { recipient: null, recipients: [], subject: '', body: '', history: [], canSend: false };

async function loadRecipients() {
  const list = [];
  try {
    const rows = await loadCatalog();
    rows.slice(0, 60).forEach((r) => list.push({ id: r.id, name: r.name, type: 'merchant', detail: r.address || '' }));
  } catch (_) { /* catalog unavailable */ }
  try {
    const res = await api('/admin/customers?page=1&pageSize=40');
    (res.data || []).forEach((c) => list.push({ id: c.id, name: c.name, type: 'customer', detail: c.city || c.email || '' }));
  } catch (_) { /* customers not live yet */ }
  messageState.recipients = list;
}

async function messagesView() {
  await loadRecipients();
  try {
    const res = await api('/admin/messages?page=1&pageSize=5');
    messageState.history = res.data || [];
    messageState.canSend = true;
  } catch (_) { messageState.canSend = false; }

  const recipient = messageState.recipient;
  return `
    ${heading('Messages', 'Send a notice to one merchant or one customer', ICON.messages)}
    <div class="grid-msg">
      <div class="card composer">
        <div class="ch"><h3>New message</h3><p>One recipient at a time${messageState.history.length ? ' · ' + nf(messageState.history.length) + ' sent recently' : ''}</p></div>
        <div class="body">
          <div class="picker">
            <div class="lab">Recipients</div>
            <div class="ps">${ICON.search}<input id="recipient-search" type="search" placeholder="Search" style="border:none;outline:none;background:transparent;font:inherit;color:var(--ink);flex:1"></div>
            <div class="plist" id="recipient-list">${recipientListHtml('')}</div>
          </div>
          <div class="form2">
            <div class="fld"><label>To</label>
              <div class="selrec" id="recipient-chip" style="${recipient ? '' : 'border-style:dashed;background:#fff;color:#9AA4B2'}">
                ${recipient ? `<div class="av ${isArabic(recipient.name) ? 'ar' : ''}">${esc(initials(recipient.name))}</div><span class="nm ${isArabic(recipient.name) ? 'ar' : ''}">${esc(recipient.name)}</span>
                  <span class="badge-t ${recipient.type === 'merchant' ? 'm' : 'c'}">${recipient.type === 'merchant' ? 'Merchant' : 'Customer'}</span>
                  <button class="x" id="clear-recipient" style="background:none;border:none;cursor:pointer">✕</button>`
                : '<span style="font-size:12.5px">Choose a recipient on the left</span>'}
              </div></div>
            <div class="fld"><label for="msg-subject">Subject</label>
              <input id="msg-subject" class="tin" maxlength="120" placeholder="What is this about?" value="${esc(messageState.subject)}" style="width:100%;outline:none;font-family:inherit"></div>
            <div class="fld"><label for="msg-body">Message</label>
              <textarea id="msg-body" class="tarea" maxlength="500" placeholder="Write the notice..." style="width:100%;outline:none;resize:none;font-family:inherit">${esc(messageState.body)}</textarea>
              <div class="counter" id="msg-count">${messageState.body.length} / 500</div></div>
            <div class="note">${ICON.bell} Lands in the bell, and as a notification when the app is closed. On iPhone that needs Madar added to the Home Screen.</div>
            <div class="cfoot">
              <button class="ghost" id="msg-cancel" style="cursor:pointer;font-family:inherit">Cancel</button>
              <button class="send" id="msg-send" ${messageState.canSend ? '' : 'disabled title="Sending is not connected yet"'}>
                <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M20 4L10.5 13.5"/><path d="M20 4l-6 16-3.5-6.5L4 10z"/></svg>
                ${messageState.canSend ? 'Send message' : 'Sending not connected yet'}</button>
            </div>
          </div>
        </div>
      </div>
      <div>
        <div class="card prev">
          <h3>How it lands</h3><p class="sub">Bell notification, and a background one when the app is closed</p>
          <div class="bellhead"><span class="d"></span>${recipient ? (recipient.type === 'merchant' ? 'Madar POS · ' + esc(recipient.name) : 'Madar app · ' + esc(recipient.name)) : 'Preview'}</div>
          <div class="bellcard"><div class="ico">${ICON.messages}</div>
            <div><div class="tt" id="prev-subject">${esc(messageState.subject) || 'Your subject'}</div>
              <div class="bd" id="prev-body">${esc(messageState.body) || 'The message body appears here, exactly as the recipient reads it.'}</div>
              <div class="tm">From Madar Admin · just now</div></div></div>
        </div>
        <div class="card sent" style="margin-top:12px">
          <div class="hd"><div><h3>Recently sent</h3><p class="sub">${messageState.history.length ? 'Last ' + messageState.history.length : 'Nothing sent yet'}</p></div></div>
          ${messageState.history.length ? messageState.history.map((m) => `<div class="srow"><div class="av">${esc(initials(m.recipientName))}</div>
            <div><div class="nm">${esc(m.recipientName || '—')} <span class="badge-t ${m.recipientType === 'merchant' ? 'm' : 'c'}">${m.recipientType === 'merchant' ? 'Merchant' : 'Customer'}</span></div>
              <div class="tt">${esc(m.subject)}</div><div class="mt">${esc(m.status || 'Sent')}${m.sentAt ? ' · ' + new Date(m.sentAt).toLocaleString('en-GB', { day: '2-digit', month: 'short', hour: '2-digit', minute: '2-digit' }) : ''}</div></div></div>`).join('')
          : emptyState('Nothing sent yet', 'Messages you send show up here.', '')}
        </div>
      </div>
    </div>`;
}

function recipientListHtml(q) {
  const query = q.trim().toLowerCase();
  const rows = messageState.recipients.filter((r) => !query || r.name.toLowerCase().includes(query));
  if (!rows.length) return '<div class="empty" style="padding:18px 8px"><div class="s">No recipients match.</div></div>';
  return rows.slice(0, 8).map((r) => `<div class="pitem ${messageState.recipient && messageState.recipient.id === r.id ? 'on' : ''}" data-recipient="${esc(r.id)}">
    <div class="av ${isArabic(r.name) ? 'ar' : ''}">${esc(initials(r.name))}</div>
    <div><div class="nm ${isArabic(r.name) ? 'ar' : ''}">${esc(r.name)}</div><div class="tp">${r.type === 'merchant' ? 'Merchant' : 'Customer'}${r.detail ? ' · ' + esc(r.detail) : ''}</div></div>
    ${messageState.recipient && messageState.recipient.id === r.id ? '<svg class="tick" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"><path d="M5 12.5l4.5 4.5L19 7"/></svg>' : ''}
  </div>`).join('');
}

function bindMessages() {
  const search = document.getElementById('recipient-search');
  const list = document.getElementById('recipient-list');
  const subject = document.getElementById('msg-subject');
  const body = document.getElementById('msg-body');
  const count = document.getElementById('msg-count');
  const prevSubject = document.getElementById('prev-subject');
  const prevBody = document.getElementById('prev-body');

  if (search) search.addEventListener('input', (e) => { list.innerHTML = recipientListHtml(e.target.value); bindRecipientRows(); });
  bindRecipientRows();

  if (subject) subject.addEventListener('input', (e) => { messageState.subject = e.target.value; prevSubject.textContent = e.target.value || 'Your subject'; });
  if (body) body.addEventListener('input', (e) => {
    messageState.body = e.target.value;
    prevBody.textContent = e.target.value || 'The message body appears here, exactly as the recipient reads it.';
    count.textContent = e.target.value.length + ' / 500';
  });
  const clear = document.getElementById('clear-recipient');
  if (clear) clear.addEventListener('click', () => { messageState.recipient = null; render(); });
  document.getElementById('msg-cancel').addEventListener('click', () => {
    messageState.subject = ''; messageState.body = ''; messageState.recipient = null; render();
  });
  const send = document.getElementById('msg-send');
  if (send && messageState.canSend) send.addEventListener('click', sendMessage);
}

function bindRecipientRows() {
  document.querySelectorAll('[data-recipient]').forEach((row) => {
    row.addEventListener('click', () => {
      const id = row.getAttribute('data-recipient');
      messageState.recipient = messageState.recipients.find((r) => r.id === id) || null;
      render();
    });
  });
}

async function sendMessage() {
  if (!messageState.recipient) { toast('Choose a recipient first.', true); return; }
  if (!messageState.subject.trim() || !messageState.body.trim()) { toast('A subject and a message are required.', true); return; }
  if (!window.confirm(`Send to ${messageState.recipient.name}? Only this recipient gets it, and it cannot be unsent.`)) return;
  const btn = document.getElementById('msg-send');
  btn.disabled = true;
  try {
    await api('/admin/messages', {
      method: 'POST',
      body: {
        recipientType: messageState.recipient.type,
        recipientId: messageState.recipient.id,
        subject: messageState.subject.trim(),
        body: messageState.body.trim(),
      },
    });
    messageState.subject = ''; messageState.body = ''; messageState.recipient = null;
    toast('Message sent.');
    render();
  } catch (e) {
    toast(e.message, true);
    btn.disabled = false;
  }
}

/* ---------- pages ---------- */

const pageState = { rows: [], selected: null, error: null, saving: false };

async function pagesView() {
  let rows = [];
  let error = null;
  try {
    const res = await api('/admin/pages');
    rows = res.data || [];
    pageState.rows = rows;
    if (!pageState.selected && rows.length) pageState.selected = rows[0];
  } catch (e) { error = e; pageState.error = e; }

  const selected = pageState.selected;
  return `
    ${heading('Pages', 'The static content customers read in the app', '<svg width="40" height="40" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><path d="M6 3h9l4 4v14H6z"/><path d="M14 3v5h5"/><path d="M9 13h6M9 17h4"/></svg>')}
    ${error ? banner('Pages are not live yet: /admin/pages does not answer. The editor fills in as soon as it does.', 'grey') : ''}
    <div class="grid-pages">
      <div class="card pagelist">
        <div class="ph"><h3>Pages</h3><p>${rows.length ? nf(rows.length) + ' pages · ' + nf(rows.filter((p) => p.published).length) + ' published' : 'Waiting for the pages endpoint'}</p></div>
        <div class="prows">${rows.length ? rows.map((p) => `<div class="prow ${selected && selected.slug === p.slug ? 'on' : ''}" data-page="${esc(p.slug)}">
          <div class="ic"><svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M6 3h9l4 4v14H6z"/><path d="M14 3v5h5"/></svg></div>
          <div><div class="tt">${esc(p.title)}</div><div class="sl">/pages/${esc(p.slug)}</div></div>
          <span class="st"><span class="pill-pub ${p.published ? 'on' : 'off'}">${p.published ? 'Published' : 'Hidden'}</span></span></div>`).join('')
        : `<div class="empty" style="padding:26px 14px">${emptyState('Pages are not connected yet', 'They arrive with', '/admin/pages')}</div>`}</div>
      </div>
      <div class="card editor">
        ${selected ? `
        <div class="eh"><div class="lft"><div class="ttl" contenteditable="true" id="page-title">${esc(selected.title)}</div>
          <div class="slug">/pages/${esc(selected.slug)} · shown under Profile in the customer app</div></div>
          <div class="right"><div class="toggle"><span class="sw" id="page-toggle" style="cursor:pointer;background:${selected.published ? '#0D8548' : '#C9D0DA'}"><i></i></span>
            <div><div class="lb" style="color:${selected.published ? '#0D8548' : '#6B7280'}">${selected.published ? 'Published' : 'Hidden'}</div><div class="sub">${selected.published ? 'Visible in the app' : 'Not visible in the app'}</div></div></div></div></div>
        <div class="toolbar"><div class="tb">H2</div><div class="tb">H3</div><div class="tb sep"></div><div class="tb"><b>B</b></div><div class="tb"><i>I</i></div><div class="tb sep"></div><div class="tb">•</div><div class="tb">1.</div><div class="tb">🔗</div></div>
        <div class="doc" id="page-body" contenteditable="true" style="flex:1;overflow:auto">${selected.body || '<p>Start writing…</p>'}</div>
        <div class="efoot"><span>Last saved <b>${selected.updatedAt ? new Date(selected.updatedAt).toLocaleString('en-GB', { day: '2-digit', month: 'short', hour: '2-digit', minute: '2-digit' }) : '—'}</b></span>
          <span>·</span><span><b id="page-words">0</b> words</span>
          <button class="save" id="page-save" style="border:none;cursor:pointer;font-family:inherit">Save changes</button></div>`
        : `<div class="empty" style="margin:auto">${emptyState('Choose a page to edit', 'The list fills in when /admin/pages answers.', '')}</div>`}
      </div>
    </div>`;
}

function bindPages() {
  document.querySelectorAll('[data-page]').forEach((row) => {
    row.addEventListener('click', () => {
      const slug = row.getAttribute('data-page');
      pageState.selected = pageState.rows.find((p) => p.slug === slug) || null;
      render();
    });
  });
  const body = document.getElementById('page-body');
  const words = document.getElementById('page-words');
  if (body && words) {
    const count = () => { words.textContent = (body.innerText.trim().match(/\S+/g) || []).length; };
    count();
    body.addEventListener('input', count);
  }
  const toggle = document.getElementById('page-toggle');
  if (toggle) toggle.addEventListener('click', () => {
    if (!pageState.selected) return;
    pageState.selected.published = !pageState.selected.published;
    render();
  });
  const save = document.getElementById('page-save');
  if (save) save.addEventListener('click', async () => {
    const selected = pageState.selected;
    const titleEl = document.getElementById('page-title');
    const bodyEl = document.getElementById('page-body');
    save.disabled = true;
    try {
      const res = await api('/admin/pages/' + encodeURIComponent(selected.slug), {
        method: 'PATCH',
        body: { title: titleEl.textContent.trim(), body: bodyEl.innerHTML, published: selected.published },
      });
      Object.assign(selected, res || {});
      selected.updatedAt = (res && res.updatedAt) || new Date().toISOString();
      toast('Page saved.');
      render();
    } catch (e) {
      toast(e.message, true);
      save.disabled = false;
    }
  });
}

/* ---------- router ---------- */

const views = { overview: overviewView, merchants: merchantsView, customers: customersView, messages: messagesView, pages: pagesView };
const app = document.getElementById('app');

function currentRoute() {
  const hash = location.hash.replace(/^#\/?/, '').trim();
  return hash || '';
}

async function render() {
  const route = currentRoute();
  if (!route || route === 'login') {
    if (state.token || state.preview) { location.hash = '#/overview'; return; }
    app.innerHTML = loginView();
    bindLogin();
    return;
  }
  if (!state.token && !state.preview) { location.hash = '#/login'; return; }
  if (!views[route]) { location.hash = '#/overview'; return; }

  app.innerHTML = shell(route, '<div class="empty"><div class="t">Loading…</div></div>', { search: false });
  bindChrome();
  await loadStats();
  let html;
  try {
    html = await views[route]();
  } catch (e) {
    html = `<div class="empty"><div class="t">This page could not load</div><div class="s">${esc(e.message)}</div></div>`;
  }
  app.innerHTML = shell(route, html, { search: false });
  bindChrome();
  if (route === 'merchants') bindMerchants();
  if (route === 'customers') bindCustomers();
  if (route === 'messages') bindMessages();
  if (route === 'pages') bindPages();
}

window.addEventListener('hashchange', render);
window.addEventListener('DOMContentLoaded', render);
