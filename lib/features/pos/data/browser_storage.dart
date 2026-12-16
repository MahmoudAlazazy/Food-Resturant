import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'remote_catalog.dart';

class BrowserAdminSession implements AdminSession {
  static const _key = 'madar-pos.admin-session';
  String? _fallback;

  @override
  String? read() {
    try {
      return web.window.sessionStorage.getItem(_key) ?? _fallback;
    } on Object {
      return _fallback;
    }
  }

  @override
  void write(String? value) {
    _fallback = value;
    try {
      final storage = web.window.sessionStorage;
      if (value == null) {
        storage.removeItem(_key);
      } else {
        storage.setItem(_key, value);
      }
    } on Object {
      /* Restricted contexts use memory for this tab only. */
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
