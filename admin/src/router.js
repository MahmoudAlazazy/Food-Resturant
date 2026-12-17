/* The route table and the render cycle: load, render, bind. */
import { session } from './session.js?v=7';
import { shell, bindChrome } from './shell.js?v=7';
import { loadStats } from './store.js?v=7';
import { esc } from './format.js?v=7';
import { setPainter } from './view.js?v=7';
import * as login from './screens/login.js?v=7';
import * as overview from './screens/overview.js?v=7';
import * as merchants from './screens/merchants.js?v=7';
import * as customers from './screens/customers.js?v=7';
import * as messages from './screens/messages.js?v=7';
import * as pages from './screens/pages.js?v=7';

const app = document.getElementById('app');

const routes = { overview, merchants, customers, messages, pages };

function currentRoute() {
  const hash = location.hash.replace(/^#\/?/, '').trim();
  return hash || '';
}

function loadingShell(route) {
  return shell(route, '<div class="empty"><div class="t">Loading…</div></div>', { search: false });
}

async function render(options) {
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
  if (typeof screen.bind !== 'function') {
    console.error('Screen "' + route + '" exports no bind(); its controls would be dead.');
    app.innerHTML = shell(route, `<div class="empty"><div class="t">This screen is wired wrong</div>
      <div class="s">screens/${esc(route)}.js exports no bind(), so nothing on it could work.</div></div>`, { search: false });
    bindChrome();
    return;
  }

  app.innerHTML = loadingShell(route);
  bindChrome();

  const reload = !options || options.reload !== false;
  if (reload) {
    await loadStats();
    try {
      await screen.load();
    } catch (e) {
      app.innerHTML = shell(route, `<div class="empty"><div class="t">This page could not load</div><div class="s">${esc(e.message)}</div></div>`, { search: false });
      bindChrome();
      return;
    }
  }

  app.innerHTML = shell(route, screen.render(), { search: false });
  bindChrome();
  screen.bind();
}

export function start() {
  setPainter(render);
  window.addEventListener('hashchange', render);
  render();
}
