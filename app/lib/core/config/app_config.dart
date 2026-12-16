/// Build time configuration. The API address comes from
/// `--dart-define=API_BASE_URL=...` so a deploy only changes the build
/// command, never the code.
abstract final class AppConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8080/api',
  );

  /// Render's free instance sleeps and needs about 50 seconds to wake, so the
  /// timeout is generous on purpose.
  static const Duration requestTimeout = Duration(seconds: 30);
}
