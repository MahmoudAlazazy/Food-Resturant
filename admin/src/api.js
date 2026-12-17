/* The one API client. Every screen goes through this; nothing else calls fetch. */
import { session } from './session.js?v=7';

const API_BASE = 'https://madar-food-api.onrender.com/api';

export class ApiError extends Error {
  constructor(status, code, message) { super(message); this.status = status; this.code = code; }
}

export async function request(path, options = {}) {
  const headers = {};
  if (session.token) headers.Authorization = 'Bearer ' + session.token;
  if (options.body !== undefined) headers['Content-Type'] = 'application/json';
  let res;
  try {
    res = await fetch(API_BASE + path, {
      method: options.method || 'GET',
      headers,
      body: options.body === undefined ? undefined : JSON.stringify(options.body),
    });
  } catch (e) {
    throw new ApiError(0, 'network_error', 'The API could not be reached.');
  }
  let payload = null;
  try { payload = await res.json(); } catch (_) { /* empty body */ }
  if (!res.ok) {
    const err = (payload && (payload.error || payload)) || {};
    throw new ApiError(res.status, err.code || 'http_error', err.message || ('Request failed (' + res.status + ')'));
  }
  return payload;
}
