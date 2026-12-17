/* Value formatting. No DOM, no data. */

export const esc = (s) => String(s == null ? '' : s).replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
export const nf = (n) => (n == null || Number.isNaN(Number(n)) ? '—' : Number(n).toLocaleString('en-US'));

function toast(message, isError) {
  const el = document.createElement('div');
  el.className = 'toast' + (isError ? ' err' : '');
  el.textContent = message;
  document.body.appendChild(el);
  setTimeout(() => el.remove(), 3200);
}
export const dash = '<span class="dash">—</span>';

export function initials(name) {
  const parts = String(name || '').trim().split(/\s+/).filter(Boolean);
  if (!parts.length) return '—';
  if (/[\u0600-\u06FF]/.test(parts[0])) return parts[0].slice(0, 2);
  return (parts[0][0] + (parts[1] ? parts[1][0] : '')).toUpperCase();
}
export function isArabic(text) { return /[\u0600-\u06FF]/.test(String(text || '')); }
