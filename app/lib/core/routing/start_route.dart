import 'app_routes.dart';

/// The route the browser asked for, captured before the app starts.
///
/// Flutter rewrites the address bar as soon as it builds its first route, so the
/// fragment has to be read before `runApp` - after that, every read sees the
/// route the app itself put there.
String startRoute = AppRoutes.splash;

/// Reads the address bar once. Call this first thing in `main`.
void captureStartRoute() {
  startRoute = AppRoutes.fromUrl(Uri.base);
}
