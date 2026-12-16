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
    if (files == null || files.length == 0) {
      finish(null);
      return;
    }
    final file = files.item(0);
    if (file == null) {
      finish(null);
      return;
    }
    final reader = web.FileReader();
    reader.onload = ((web.Event _) {
      final result = reader.result;
      final dataUrl = result == null ? '' : (result as JSString).toDart;
      finish(
        LocalImage(
          name: file.name,
          dataUrl: dataUrl,
          size: file.size.toInt(),
        ),
      );
    }).toJS;
    reader.onerror = ((web.Event _) => finish(null)).toJS;
    reader.readAsDataURL(file);
  }).toJS;

  web.document.body?.append(input);
  input.click();
  return completer.future;
}
