/* The owner's session: the bearer token from sign-in, and the read-only preview flag. */

const TOKEN_KEY = 'madar-admin-token';
const PREVIEW_KEY = 'madar-admin-preview';

export const session = {
  token: sessionStorage.getItem(TOKEN_KEY) || '',
  owner: null,
  preview: sessionStorage.getItem(PREVIEW_KEY) === '1',

  signedIn(token, owner) {
    this.token = token;
    this.owner = owner || null;
    this.preview = false;
    sessionStorage.setItem(TOKEN_KEY, token);
    sessionStorage.removeItem(PREVIEW_KEY);
  },

  enterPreview() {
    this.token = '';
    this.owner = null;
    this.preview = true;
    sessionStorage.removeItem(TOKEN_KEY);
    sessionStorage.setItem(PREVIEW_KEY, '1');
  },

  clear() {
    this.token = '';
    this.owner = null;
    this.preview = false;
    sessionStorage.removeItem(TOKEN_KEY);
    sessionStorage.removeItem(PREVIEW_KEY);
  },

  get active() { return Boolean(this.token || this.preview); },
};
