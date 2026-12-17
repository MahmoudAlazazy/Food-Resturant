import 'dart:typed_data';

import 'image_share.dart';

/// Phones and desktops that are not the web build cannot hand a picture to
/// another app yet, so the product screen says so instead of failing quietly.
Future<ImageShareOutcome> shareImageBytes({
  required Uint8List bytes,
  required String fileName,
  required String title,
}) async {
  return ImageShareOutcome.unsupported;
}
