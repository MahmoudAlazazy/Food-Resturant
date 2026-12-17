import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/routing/start_route.dart';

void main() {
  // Before anything builds a route: what the address bar asked for.
  captureStartRoute();
  runApp(const ProviderScope(child: MadarFoodApp()));
}
