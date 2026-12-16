import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'local_image.dart';

Future<LocalImage?> pickLocalImage() {
  final completer = Completer<LocalImage?>();
  final input = web.document.createElement('input') as web.HTMLInputElement
    ..type = 'file'
    ..accept = 'image/jpeg,image/png,image/webp'
    ..setAttribute('data-madar-picker', 'product-image');
  input.style.display = 'none';

  void finish(LocalImage? value) {
    if (!completer.isCompleted) completer.complete(value);
    input.remove();
  }

  input.onchange = ((web.Event event) {
    final files = input.files;
    final file = files == null || files.length == 0 ? null : files.item(0);
    if (file == null) {
      finish(null);
      return;
    }
    final reader = web.FileReader();
    reader.onload = ((web.Event _) {
      final result = reader.result;
      if (result == null) {
        finish(null);
        return;
      }
      final bytes = (result as JSArrayBuffer).toDart.asUint8List();
      finish(
        LocalImage(
          name: file.name,
          bytes: bytes,
          mimeType: file.type.isEmpty ? 'image/jpeg' : file.type,
        ),
      );
    }).toJS;
    reader.onerror = ((web.Event _) => finish(null)).toJS;
    reader.readAsArrayBuffer(file);
  }).toJS;

  web.document.body?.append(input);
  input.click();
  return completer.future;
}
