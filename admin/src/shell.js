/* The panel's frame: sidebar, top bar, owner card. */
import { session } from './session.js?v=3';
import * as ui from './ui.js?v=3';
import * as fmt from './format.js?v=3';
import { store } from './store.js?v=3';

const { ICON, mark } = ui;
const { nf, esc } = fmt;

export function sidebar(active) {
  const counts = store.stats ? store.stats.merchants : null;
  const customers = store.stats ? store.stats.customers : null;
  const link = (key, label, icon, badge) => `
    <a href="#/${key}" class="${active === key ? 'on' : ''}">${icon}${label}${badge ? `<span class="badge">${badge}</span>` : ''}</a>`;
  const merchantBadge = counts ? nf(counts.total) : (store.catalog ? nf(store.catalog.length) : '');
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
    ${session.preview ? '<div class="status-card" style="background:#FFF8EC;border-color:#F3E3C4"><div class="row1" style="color:#9A6209"><i style="background:#D9A441;box-shadow:0 0 0 3px #FBEFD9"></i>Preview mode</div><div class="row2">The admin API is not connected, so nothing here can change data.</div></div>' : ''}
    <div class="owner-card">
      <div class="av">MM</div>
      <div><div class="nm">${esc(session.owner ? session.owner.name : 'Mahmoud Mohamed')}</div><div class="rl">Platform owner</div></div>
      <svg class="out" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M15 17l5-5-5-5"/><path d="M20 12H9"/><path d="M12 4H6a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2h6"/></svg>
    </div>
  </aside>`;
}

export function topbar(options) {
  const search = options.search
    ? `<label class="search">${ICON.search}<input id="top-search" type="search" placeholder="${esc(options.placeholder || 'Search...')}" value="${esc(options.value || '')}" autocomplete="off"></label>`
    : '<div class="search" style="background:transparent"></div>';
  const who = session.preview
    ? `<span class="chip-preview">Preview</span>`
    : `<div class="person"><div class="av">MM</div><span class="nm">${esc((session.owner && session.owner.name) || 'Owner')}</span>
        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#535E71" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M6 9l6 6 6-6"/></svg></div>`;
  return `<div class="topbar">${search}<div class="top-right">
    ${session.preview ? who : `<div class="icon-btn" title="Signed in">${ICON.bell}</div>` + who}
    <button class="linkbtn" id="sign-out" style="margin-left:6px">${session.preview ? 'Exit preview' : 'Sign out'}</button>
  </div></div>`;
}

export function shell(active, content, options = {}) {
  return `<div class="shell">${sidebar(active)}
    <div class="main">${topbar(options)}<div class="content">${content}</div></div>
  </div>`;
}

export function bindChrome() {
  const out = document.getElementById('sign-out');
  if (!out) return;
  out.addEventListener('click', () => {
    session.clear();
    location.hash = '#/login';
  });
}
