/* The route table and the render cycle: load, render, bind. */
import { session } from './session.js';
import { shell, bindChrome } from './shell.js';
import { loadStats } from './store.js';
import { esc } from './format.js';
import * as login from './screens/login.js';
import * as overview from './screens/overview.js';
import * as merchants from './screens/merchants.js';
import * as customers from './screens/customers.js';
import * as messages from './screens/messages.js';
import * as pages from './screens/pages.js';

const app = document.getElementById('app');

const routes = { overview, merchants, customers, messages, pages };

function currentRoute() {
  const hash = location.hash.replace(/^#\/?/, '').trim();
  return hash || '';
}

function loadingShell(route) {
  return shell(route, '<div class="empty"><div class="t">Loading…</div></div>', { search: false });
}

async function render() {
  const route = currentRoute();

  if (!route || route === 'login') {
    if (session.active) { location.hash = '#/overview'; return; }
    app.innerHTML = login.render();
    login.bind();
    return;
  }

  if (!session.active) { location.hash = '#/login'; return; }

  const screen = routes[route];
  if (!screen) { location.hash = '#/overview'; return; }

  app.innerHTML = loadingShell(route);
  bindChrome();

  await loadStats();

  try {
    await screen.load();
  } catch (e) {
    app.innerHTML = shell(route, `<div class="empty"><div class="t">This page could not load</div><div class="s">${esc(e.message)}</div></div>`, { search: false });
    bindChrome();
    return;
  }

  app.innerHTML = shell(route, screen.render(), { search: false });
  bindChrome();
  if (screen.bind) screen.bind();
}

export function start() {
  window.addEventListener('hashchange', render);
  render();
}
