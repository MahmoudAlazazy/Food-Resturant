import { request } from '../api.js?v=6';
import { session } from '../session.js?v=6';
import * as ui from '../ui.js?v=6';
import * as fmt from '../format.js?v=6';

const { heading, banner, emptyState, ICON, toast, mark } = ui;
const { esc, nf, dash, initials, isArabic } = fmt;
import { store, loadStats, catalogSummary } from '../store.js?v=6';

let overviewSummary = null;

export async function load() {
  await loadStats();
  overviewSummary = await catalogSummary().catch(() => null);
}

export function bind() { /* the overview has no controls of its own; its links are plain anchors */ }

export function render() {
  const stats = store.stats;
  const summary = overviewSummary;
  const merchantsTotal = stats ? stats.merchants.total : summary ? summary.total : null;
  const customersTotal = stats ? stats.customers.total : null;
  const ordersTotal = stats ? stats.orders.total : null;
  const reviewsTotal = stats ? stats.reviews.total : summary ? summary.reviews : null;

  const sub = stats
    ? `${nf(stats.merchants.total)} merchants across ${nf(stats.governorates.length)} governorates`
    : summary
      ? `${nf(summary.total)} merchants in the public catalog`
      : 'The platform at a glance';

  const signedOutNote = () => `<div class="card kpi kpi-note">
    <div class="top"><span class="lab">Customers and orders</span><span class="ico">${ICON.customers}</span></div>
    <div class="note-line">Sign in as the owner to see customers, orders and the weekly order total.</div>
    <a class="note-link" href="#/login">Sign in</a></div>`;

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
    ${stats ? '' : ''}
    <div class="kpis" style="margin-top:10px">
      ${kpi('Merchants', merchantsTotal, merchantsSub, ICON.merchants)}
      ${stats
        ? kpi('Customers', customersTotal, nf(stats.customers.newThisMonth) + ' joined this month', ICON.customers) +
          kpi('Orders', ordersTotal, nf(stats.orders.last7Days) + ' in the last 7 days', '<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M5 8h14l-1.2 11a2 2 0 0 1-2 1.8H8.2a2 2 0 0 1-2-1.8z"/><path d="M9 8V6a3 3 0 0 1 6 0v2"/></svg>')
        : signedOutNote()}
      ${kpi('Reviews', reviewsTotal, stats ? 'average ' + (stats.reviews.averageRating || 0).toFixed(1) + ' across the platform' : 'Merchant review counts, from the catalog', ICON.star.replace('<svg', '<svg width="20" height="20"'))}
    </div>

    <div class="grid${stats ? '' : ' signedout'}">
      ${stats ? `<div class="card chart-card">
        <div class="card-head"><div><h3>Orders this week</h3><p>Daily orders across all merchants</p></div>
          <div class="right"><div class="big">${nf(stats.orders.last7Days)}</div><div class="cap">orders · last 7 days</div></div></div>
        <div style="height:186px;display:grid;place-items:center">
          <div class="empty" style="padding:0"><div class="t">No daily order series yet</div>
            <div class="s">The stats endpoint returns totals, not a per-day breakdown.</div></div>
        </div>
      </div>` : ''}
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
