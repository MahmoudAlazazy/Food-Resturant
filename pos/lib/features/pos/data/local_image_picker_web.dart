import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'local_image.dart';

/// Opens the browser file chooser and returns the picked images, or an empty
/// list. A paper menu is photographed page by page, so the chooser accepts
/// several files at once and keeps the order the owner picked them in.
Future<List<LocalImage>> pickLocalImages() async {
  final completer = Completer<List<LocalImage>>();
  final input = web.document.createElement('input') as web.HTMLInputElement
    ..type = 'file'
    ..multiple = true
    ..accept = 'image/jpeg,image/png,image/webp'
    ..setAttribute('data-madar-picker', 'menu-pages');
  input.style.display = 'none';

  void finish(List<LocalImage> value) {
    if (!completer.isCompleted) completer.complete(value);
    input.remove();
  }

  input.onchange = ((web.Event event) {
    final files = input.files;
    if (files == null || files.length == 0) {
      finish(const <LocalImage>[]);
      return;
    }
    final picked = <LocalImage>[];
    var pending = files.length;
    for (var index = 0; index < files.length; index += 1) {
      final file = files.item(index);
      if (file == null) {
        pending -= 1;
        if (pending == 0) finish(picked);
        continue;
      }
      final reader = web.FileReader();
      reader.onload = ((web.Event _) {
        final result = reader.result;
        if (result != null) {
          picked.add(
            LocalImage(
              name: file.name,
              bytes: (result as JSArrayBuffer).toDart.asUint8List(),
              mimeType: file.type.isEmpty ? 'image/jpeg' : file.type,
            ),
          );
        }
        pending -= 1;
        if (pending == 0) finish(picked);
      }).toJS;
      reader.onerror = ((web.Event _) {
        pending -= 1;
        if (pending == 0) finish(picked);
      }).toJS;
      reader.readAsArrayBuffer(file);
    }
  }).toJS;

  web.document.body?.append(input);
  input.click();
  return completer.future;
}

Future<LocalImage?> pickLocalImage() async {
  final images = await pickLocalImages();
  return images.isEmpty ? null : images.first;
}
