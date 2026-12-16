import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'pos_http.dart';

/// Keeps the restaurant session in this browser so a reload stays signed in.
class BrowserAdminSession implements AdminSession {
  static const _key = 'madar-pos.session';
  String? _fallback;

  @override
  String? read() {
    try {
      return web.window.localStorage.getItem(_key) ?? _fallback;
    } on Object {
      return _fallback;
    }
  }

  @override
  void write(String? value) {
    _fallback = value;
    try {
      final storage = web.window.localStorage;
      if (value == null) {
        storage.removeItem(_key);
      } else {
        storage.setItem(_key, value);
      }
    } on Object {
      /* Restricted contexts keep the session for this tab only. */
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
