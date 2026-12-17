import 'dart:typed_data';

import 'image_share_stub.dart'
    if (dart.library.js_interop) 'image_share_web.dart' as platform;

/// What became of the product picture the shopper asked to share.
enum ImageShareOutcome {
  /// The share sheet took the picture.
  shared,

  /// This browser has no share sheet, so the picture was downloaded.
  saved,

  /// The shopper closed the share sheet.
  dismissed,

  /// This platform can do neither yet.
  unsupported,
}

/// Hands a rendered PNG to the platform: the share sheet where the browser
/// has one, a download everywhere else.
Future<ImageShareOutcome> shareImageBytes({
  required Uint8List bytes,
  required String fileName,
  required String title,
}) {
  return platform.shareImageBytes(
    bytes: bytes,
    fileName: fileName,
    title: title,
  );
}
