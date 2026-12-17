import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'pos_http.dart';

/// Keeps the restaurant session in this browser so a reload stays signed in.
///
/// "Keep me signed in" is the difference between the two stores: a remembered
/// session goes to localStorage and survives closing the browser, an ordinary
/// one goes to sessionStorage and dies with the tab.
class BrowserAdminSession implements AdminSession {
  static const _key = 'madar-pos.session';
  String? _fallback;
  bool _fallbackRemembered = true;

  @override
  String? read() {
    try {
      final remembered = web.window.localStorage.getItem(_key);
      if (remembered != null) return remembered;
      return web.window.sessionStorage.getItem(_key) ?? _fallback;
    } on Object {
      return _fallback;
    }
  }

  @override
  bool get remembered {
    try {
      return web.window.localStorage.getItem(_key) != null;
    } on Object {
      return _fallbackRemembered;
    }
  }

  @override
  void write(String? value, {bool remember = true}) {
    _fallback = value;
    _fallbackRemembered = remember;
    try {
      final local = web.window.localStorage;
      final session = web.window.sessionStorage;
      local.removeItem(_key);
      session.removeItem(_key);
      if (value == null) return;
      if (remember) {
        local.setItem(_key, value);
      } else {
        session.setItem(_key, value);
      }
    } on Object {
      /* Restricted contexts keep the session in memory for this tab. */
    }
  }
}

void downloadCsv(String csv) {
  final blob = web.Blob(
    [csv.toJS].toJS,
    web.BlobPropertyBag(type: 'text/csv;charset=utf-8'),
  );
  final url = web.URL.createObjectURL(blob);
  web.HTMLAnchorElement()
    ..href = url
    ..download = 'madar-products.csv'
    ..click();
  Future<void>.delayed(
    const Duration(seconds: 1),
    () => web.URL.revokeObjectURL(url),
  );
}

void toggleFullScreen() {
  if (web.document.fullscreenElement != null) {
    web.document.exitFullscreen();
  } else {
    web.document.documentElement?.requestFullscreen();
  }
}
