import { request } from '../api.js?v=4';
import { session } from '../session.js?v=4';
import * as ui from '../ui.js?v=4';
import * as fmt from '../format.js?v=4';

const { heading, banner, emptyState, ICON, toast, mark } = ui;
const { esc, nf, dash, initials, isArabic } = fmt;

export function render() {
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

export function bind() {
  const form = document.getElementById('login-form');
  const errorBox = document.getElementById('login-error');
  const submit = document.getElementById('login-submit');

  form.addEventListener('submit', async (event) => {
    event.preventDefault();
    errorBox.style.display = 'none';
    submit.disabled = true;
    submit.textContent = 'Signing in…';
    try {
      const res = await request('/admin/auth/login', {
        method: 'POST',
        body: { email: form.email.value.trim(), password: form.password.value },
      });
      const payload = res.data || res;
      session.signedIn(payload.token, payload.owner);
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
    session.enterPreview();
    location.hash = '#/overview';
  });
}
