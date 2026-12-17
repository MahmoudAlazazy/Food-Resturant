import { request } from '../api.js?v=7';
import { session } from '../session.js?v=7';
import * as ui from '../ui.js?v=7';
import * as fmt from '../format.js?v=7';

const { heading, banner, emptyState, ICON, toast, mark } = ui;
const { esc, nf, dash, initials, isArabic } = fmt;
import { store, loadCatalog, loadGovernorates } from '../store.js?v=7';

const merchantState = { rows: [], q: '', page: 1, pageSize: 8, fromAdmin: false, error: null };


async function loadMerchants() {
  merchantState.error = null;
  try {
    const res = await request('/admin/merchants?page=1&pageSize=100');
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
  if (!visible.length) return '';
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

export async function load() {
  await loadMerchants();
  const govNames = await loadGovernorates().catch(() => ({}));
  merchantState.rows.forEach((m) => { if (!m.governorateName) m.governorateName = govNames[m.governorateId] || ''; });
}

export function render() {
  const total = merchantState.rows.length;
  const count = merchantCount();
  const pages = Math.max(1, Math.ceil(count / merchantState.pageSize));
  if (merchantState.page > pages) merchantState.page = pages;
  const rangeStart = count ? (merchantState.page - 1) * merchantState.pageSize + 1 : 0;
  const rangeEnd = Math.min(merchantState.page * merchantState.pageSize, count);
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
      <table class="fixed" id="merchant-table"${count ? '' : ' class-hidden'}><thead><tr><th style="width:30%">Merchant</th><th style="width:14%">Governorate</th><th style="width:9%">Rating</th><th style="width:9%">Reviews</th><th style="width:12%">Delivery</th><th style="width:14%">Status</th>${merchantState.fromAdmin ? '<th style="width:15%">Action</th>' : ''}</tr></thead>
        <tbody id="merchant-rows">${merchantRowsHtml()}</tbody></table>
      <div class="table-empty" id="merchant-empty"${count ? ' class-hidden' : ''}>${emptyState('No merchants match that search.', 'Clear the search to see the full list.', '')}</div>
      <div class="pager">
        <div class="info" id="merchant-range">Showing <b>${rangeStart}–${rangeEnd}</b> of <b>${nf(count)}</b> merchants</div>
        <div class="sp"></div>
        <div class="pg${merchantState.page > 1 ? '' : ' mut'}" id="m-prev">‹</div><div class="pg on" id="m-page">${merchantState.page}</div><div class="pg${merchantState.page < pages ? '' : ' mut'}" id="m-next">›</div>
        <span class="info" id="merchant-pages" style="margin-left:8px">page ${merchantState.page} of ${pages}</span>
      </div>
    </div>`;
}

export function bind() {
  const search = document.getElementById('merchant-search');
  const rows = document.getElementById('merchant-rows');
  const count = document.getElementById('merchant-count');
  const range = document.getElementById('merchant-range');
  const pageEl = document.getElementById('m-page');
  const pagesEl = document.getElementById('merchant-pages');
  const prevEl = document.getElementById('m-prev');
  const nextEl = document.getElementById('m-next');
  // resetPage: a new search starts on page 1; paging keeps the page it moved to.
  const refresh = (resetPage) => {
    if (resetPage) merchantState.page = 1;
    const n = merchantCount();
    const pages = Math.max(1, Math.ceil(n / merchantState.pageSize));
    if (merchantState.page > pages) merchantState.page = pages;
    rows.innerHTML = merchantRowsHtml();
    const tableEl = document.getElementById('merchant-table');
    const emptyEl = document.getElementById('merchant-empty');
    if (tableEl) tableEl.classList.toggle('class-hidden', !n);
    if (emptyEl) emptyEl.classList.toggle('class-hidden', !!n);
    count.textContent = `${nf(n)} results${merchantState.fromAdmin ? ' · suspended merchants stop taking orders immediately' : ''}`;
    const start = n ? (merchantState.page - 1) * merchantState.pageSize + 1 : 0;
    const end = Math.min(merchantState.page * merchantState.pageSize, n);
    range.innerHTML = `Showing <b>${start}–${end}</b> of <b>${nf(n)}</b> merchants`;
    pageEl.textContent = merchantState.page;
    if (pagesEl) pagesEl.textContent = `page ${merchantState.page} of ${pages}`;
    if (prevEl) prevEl.classList.toggle('mut', merchantState.page <= 1);
    if (nextEl) nextEl.classList.toggle('mut', merchantState.page >= pages);
  };
  if (search) search.addEventListener('input', (e) => { merchantState.q = e.target.value; refresh(true); });
  if (prevEl) prevEl.addEventListener('click', () => {
    if (merchantState.page > 1) { merchantState.page -= 1; refresh(false); }
  });
  if (nextEl) nextEl.addEventListener('click', () => {
    const pages = Math.max(1, Math.ceil(merchantCount() / merchantState.pageSize));
    if (merchantState.page < pages) { merchantState.page += 1; refresh(false); }
  });
  document.getElementById('export-merchants').addEventListener('click', () => {
    const q = merchantState.q.trim().toLowerCase();
    const shown = merchantState.rows.filter((m) => !q || String(m.name || '').toLowerCase().includes(q) || String(m.address || '').toLowerCase().includes(q));
    const rowsCsv = [['name', 'address', 'governorate', 'rating', 'reviews', 'delivery_fee_egp', 'status']]
      .concat(shown.map((m) => [m.name, m.address, m.governorateName || '', m.rating, m.reviewCount, m.deliveryFeeEgp, m.status]));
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
        await request('/admin/merchants/' + encodeURIComponent(id), { method: 'PATCH', body: { status: next } });
        row.status = next;
        toast(next === 'suspended' ? 'Merchant suspended.' : 'Merchant activated.');
        document.getElementById('merchant-rows').innerHTML = merchantRowsHtml();
        bind();
      } catch (e) {
        toast(e.message, true);
        btn.disabled = false;
      }
    });
  });
}
