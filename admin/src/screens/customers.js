import { request } from '../api.js?v=4';
import { session } from '../session.js?v=4';
import * as ui from '../ui.js?v=4';
import * as fmt from '../format.js?v=4';

const { heading, banner, emptyState, ICON, toast, mark } = ui;
const { esc, nf, dash, initials, isArabic } = fmt;

const customerState = { rows: null, error: null };

export async function load() {
  try {
    const res = await request('/admin/customers?page=1&pageSize=50');
    customerState.rows = res.data || [];
    customerState.error = null;
  } catch (e) {
    customerState.rows = null;
    customerState.error = e;
  }
}

export function render() {
  const rows = customerState.rows;
  const error = customerState.error;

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

export function bindCustomers() {
  const search = document.getElementById('customer-search');
  if (!search) return;
  search.addEventListener('input', (e) => {
    const q = e.target.value.trim().toLowerCase();
    document.querySelectorAll('.table-card tbody tr').forEach((tr) => {
      tr.style.display = !q || tr.textContent.toLowerCase().includes(q) ? '' : 'none';
    });
  });
}
