import 'local_image.dart';
import 'local_image_picker_stub.dart'
    if (dart.library.js_interop) 'local_image_picker_web.dart' as impl;

export 'local_image.dart';

/// Opens the browser file chooser and returns the picked image, or null.
Future<LocalImage?> pickLocalImage() => impl.pickLocalImage();

/// Opens the browser file chooser for several images at once, in the order the
/// owner picked them. A paper menu is photographed page by page.
Future<List<LocalImage>> pickLocalImages() => impl.pickLocalImages();
