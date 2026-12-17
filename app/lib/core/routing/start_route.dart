import 'app_routes.dart';
import 'start_route_stub.dart'
    if (dart.library.js_interop) 'start_route_web.dart';

/// The route the browser asked for, captured before the app starts.
///
/// Flutter rewrites the address bar as soon as it builds its first route, so the
/// fragment has to be read before `runApp` - after that, every read sees the
/// route the app itself put there. The browser's own `location.hash` is read
/// first and `Uri.base` only answers for it, because a link opened from another
/// page is not always visible to `Uri.base` by the time `main` runs.
String startRoute = AppRoutes.splash;

/// Reads the address bar once. Call this first thing in `main`.
void captureStartRoute() {
  String raw = rawHashFromBrowser();
  if (raw.startsWith('#')) {
    raw = raw.substring(1);
  }
  if (raw.isEmpty) {
    final Uri base = Uri.base;
    raw = base.fragment.isNotEmpty ? base.fragment : base.path;
  }
  startRoute = AppRoutes.fromPath(raw);
}
