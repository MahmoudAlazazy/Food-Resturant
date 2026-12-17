import { request } from '../api.js?v=6';
import { session } from '../session.js?v=6';
import * as ui from '../ui.js?v=6';
import * as fmt from '../format.js?v=6';
import { repaint, repaintLocal } from '../view.js?v=6';

const { heading, banner, emptyState, ICON, toast, mark } = ui;
const { esc, nf, dash, initials, isArabic } = fmt;

const messageState = { recipient: null, recipients: [], subject: '', body: '', history: [], canSend: false };

import { loadCatalog } from '../store.js?v=6';

async function loadRecipients() {
  const list = [];
  try {
    const rows = await loadCatalog();
    rows.slice(0, 60).forEach((r) => list.push({ id: r.id, name: r.name, type: 'merchant', detail: r.address || '' }));
  } catch (_) { /* catalog unavailable */ }
  try {
    const res = await request('/admin/customers?page=1&pageSize=40');
    (res.data || []).forEach((c) => list.push({ id: c.id, name: c.name, type: 'customer', detail: c.city || c.email || '' }));
  } catch (_) { /* customers not live yet */ }
  messageState.recipients = list;
}

export async function load() {
  await loadRecipients();
  try {
    const res = await request('/admin/messages?page=1&pageSize=5');
    messageState.history = res.data || [];
  } catch (_) { /* no history endpoint yet: the list stays as it is */ }
  messageState.canSend = Boolean(session.token);
}

export function render() {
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

export function bind() {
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
  if (clear) clear.addEventListener('click', () => { messageState.recipient = null; repaintLocal(); });
  document.getElementById('msg-cancel').addEventListener('click', () => {
    messageState.subject = ''; messageState.body = ''; messageState.recipient = null; repaintLocal();
  });
  const send = document.getElementById('msg-send');
  if (send && messageState.canSend) send.addEventListener('click', sendMessage);
}

function bindRecipientRows() {
  document.querySelectorAll('[data-recipient]').forEach((row) => {
    row.addEventListener('click', () => {
      const id = row.getAttribute('data-recipient');
      messageState.recipient = messageState.recipients.find((r) => r.id === id) || null;
      repaintLocal();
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
    await request('/admin/messages', {
      method: 'POST',
      body: {
        recipientType: messageState.recipient.type,
        recipientId: messageState.recipient.id,
        subject: messageState.subject.trim(),
        body: messageState.body.trim(),
      },
    });
    messageState.history.unshift({
      recipientName: messageState.recipient.name,
      recipientType: messageState.recipient.type,
      subject: messageState.subject.trim(),
      status: 'Sent',
      sentAt: new Date().toISOString(),
    });
    messageState.subject = ''; messageState.body = ''; messageState.recipient = null;
    toast('Message sent.');
    repaintLocal();
  } catch (e) {
    toast(e.message, true);
    btn.disabled = false;
  }
}
