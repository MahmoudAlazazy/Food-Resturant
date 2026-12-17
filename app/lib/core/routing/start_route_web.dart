import 'package:web/web.dart' as web;

/// The address bar's fragment exactly as the browser holds it, `#` included.
///
/// Read from `window.location` rather than `Uri.base`: this is the value the
/// page was opened with, before anything in the app has had a chance to
/// rewrite it.
String rawHashFromBrowser() => web.window.location.hash;
