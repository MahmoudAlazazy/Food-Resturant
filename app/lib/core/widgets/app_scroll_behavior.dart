import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

/// Lets every list be dragged with a mouse or a trackpad, not only a finger.
/// Without this a desktop browser can only scroll with the wheel, which reads
/// as a page that does not move.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => <PointerDeviceKind>{
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.stylus,
    PointerDeviceKind.trackpad,
  };
}
