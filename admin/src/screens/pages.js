import { request } from '../api.js?v=7';
import { session } from '../session.js?v=7';
import * as ui from '../ui.js?v=7';
import * as fmt from '../format.js?v=7';
import { repaint, repaintLocal } from '../view.js?v=7';

const { heading, banner, emptyState, ICON, toast, mark } = ui;
const { esc, nf, dash, initials, isArabic } = fmt;

const pageState = { rows: [], selected: null, error: null, saving: false };


export async function load() {
  try {
    const res = await request('/admin/pages');
    const keep = pageState.selected && pageState.selected.slug;
    pageState.rows = res.data || [];
    pageState.error = null;
    pageState.selected = (keep && pageState.rows.find((p) => p.slug === keep)) || pageState.rows[0] || null;
  } catch (e) {
    pageState.rows = [];
    pageState.error = e;
  }
}

export function render() {
  const rows = pageState.rows;
  const error = pageState.error;
  const selected = pageState.selected;
  return `
    ${heading('Pages', 'The static content customers read in the app', '<svg width="40" height="40" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><path d="M6 3h9l4 4v14H6z"/><path d="M14 3v5h5"/><path d="M9 13h6M9 17h4"/></svg>')}
    ${error ? banner('Pages are not live yet: /admin/pages does not answer. The editor fills in as soon as it does.', 'grey') : ''}
    <div class="grid-pages${rows.length ? '' : ' one'}">
      <div class="card pagelist">
        <div class="ph"><h3>Pages</h3><p>${rows.length ? nf(rows.length) + ' pages · ' + nf(rows.filter((p) => p.published).length) + ' published' : ''}</p></div>
        <div class="prows">${rows.length ? rows.map((p) => `<div class="prow ${selected && selected.slug === p.slug ? 'on' : ''}" data-page="${esc(p.slug)}">
          <div class="ic"><svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M6 3h9l4 4v14H6z"/><path d="M14 3v5h5"/></svg></div>
          <div><div class="tt">${esc(p.title)}</div><div class="sl">/pages/${esc(p.slug)}</div></div>
          <span class="st"><span class="pill-pub ${p.published ? 'on' : 'off'}">${p.published ? 'Published' : 'Hidden'}</span></span></div>`).join('')
        : `<div class="empty" style="padding:26px 14px">${error ? emptyState('Pages are not connected yet', 'They arrive with', '/admin/pages') : emptyState('No pages yet', 'Pages you add appear here.', '')}</div>`}</div>
      </div>
      ${selected ? `<div class="card editor">
        <div class="eh"><div class="lft"><div class="ttl" contenteditable="true" id="page-title">${esc(selected.title)}</div>
          <div class="slug">/pages/${esc(selected.slug)} · shown under Profile in the customer app</div></div>
          <div class="right"><div class="toggle"><span class="sw" id="page-toggle" style="cursor:pointer;background:${selected.published ? '#0D8548' : '#C9D0DA'}"><i></i></span>
            <div><div class="lb" style="color:${selected.published ? '#0D8548' : '#6B7280'}">${selected.published ? 'Published' : 'Hidden'}</div><div class="sub">${selected.published ? 'Visible in the app' : 'Not visible in the app'}</div></div></div></div></div>
        <div class="toolbar"><div class="tb">H2</div><div class="tb">H3</div><div class="tb sep"></div><div class="tb"><b>B</b></div><div class="tb"><i>I</i></div><div class="tb sep"></div><div class="tb">•</div><div class="tb">1.</div><div class="tb">🔗</div></div>
        <div class="doc" id="page-body" contenteditable="true" style="flex:1;overflow:auto">${selected.body || '<p>Start writing…</p>'}</div>
        <div class="efoot"><span>Last saved <b>${selected.updatedAt ? new Date(selected.updatedAt).toLocaleString('en-GB', { day: '2-digit', month: 'short', hour: '2-digit', minute: '2-digit' }) : '—'}</b></span>
          <span>·</span><span><b id="page-words">0</b> words</span>
          <button class="save" id="page-save" style="border:none;cursor:pointer;font-family:inherit">Save changes</button></div>
      </div>` : ''}
    </div>`;
}

export function bind() {
  document.querySelectorAll('[data-page]').forEach((row) => {
    row.addEventListener('click', () => {
      const slug = row.getAttribute('data-page');
      pageState.selected = pageState.rows.find((p) => p.slug === slug) || null;
      repaintLocal();
    });
  });
  const titleEl = document.getElementById('page-title');
  if (titleEl && pageState.selected) {
    titleEl.addEventListener('input', () => { pageState.selected.title = titleEl.textContent.trim(); });
  }
  const body = document.getElementById('page-body');
  if (body && pageState.selected) {
    body.addEventListener('input', () => { pageState.selected.body = body.innerHTML; });
  }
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
    repaintLocal();
  });
  const save = document.getElementById('page-save');
  if (save) save.addEventListener('click', async () => {
    const selected = pageState.selected;
    const titleEl = document.getElementById('page-title');
    const bodyEl = document.getElementById('page-body');
    save.disabled = true;
    try {
      const res = await request('/admin/pages/' + encodeURIComponent(selected.slug), {
        method: 'PATCH',
        body: { title: titleEl.textContent.trim(), body: bodyEl.innerHTML, published: selected.published },
      });
      Object.assign(selected, res || {});
      selected.updatedAt = (res && res.updatedAt) || new Date().toISOString();
      toast('Page saved.');
      repaint();
    } catch (e) {
      toast(e.message, true);
      save.disabled = false;
    }
  });
}
