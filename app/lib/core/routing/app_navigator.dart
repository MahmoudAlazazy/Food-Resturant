import 'package:material_ui/material_ui.dart';

/// The app's navigator. A session that ends on any screen has to be able to
/// leave that screen, and the widgets that notice are not the ones routing.
final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();
