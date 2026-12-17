import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'image_share.dart';

/// Shares the product picture through the browser's share sheet when it takes
/// files, and downloads it when it does not.
Future<ImageShareOutcome> shareImageBytes({
  required Uint8List bytes,
  required String fileName,
  required String title,
}) async {
  final web.Navigator navigator = web.window.navigator;
  final web.ShareData payload = web.ShareData(
    files: <web.File>[_file(bytes, fileName)].toJS,
    title: title,
  );
  if (_takesFiles(navigator, payload)) {
    try {
      await navigator.share(payload).toDart;
      return ImageShareOutcome.shared;
    } on Object {
      // Closing the sheet rejects the promise: nothing was shared, and
      // nothing should be downloaded behind the shopper's back either.
      return ImageShareOutcome.dismissed;
    }
  }
  _download(bytes, fileName);
  return ImageShareOutcome.saved;
}

/// Browsers without a share sheet do not even define `canShare`, so asking
/// them is what decides between the sheet and a download.
bool _takesFiles(web.Navigator navigator, web.ShareData payload) {
  if (!navigator.has('canShare')) {
    return false;
  }
  try {
    return navigator.canShare(payload);
  } on Object {
    return false;
  }
}

web.File _file(Uint8List bytes, String fileName) {
  return web.File(
    <JSAny>[bytes.toJS].toJS,
    fileName,
    web.FilePropertyBag(type: 'image/png'),
  );
}

void _download(Uint8List bytes, String fileName) {
  final web.Blob blob = web.Blob(
    <JSAny>[bytes.toJS].toJS,
    web.BlobPropertyBag(type: 'image/png'),
  );
  final String url = web.URL.createObjectURL(blob);
  final web.HTMLAnchorElement anchor =
      web.document.createElement('a') as web.HTMLAnchorElement;
  anchor.href = url;
  anchor.download = fileName;
  anchor.click();
  web.URL.revokeObjectURL(url);
}
