import 'dart:async';

/// Keeps the current session token where the HTTP client can read it, without
/// the client depending on the auth feature.
class AuthTokenHolder {
  String? _token;
  final Completer<void> _ready = Completer<void>();

  /// Completes once the saved session has been read from the device. Until
  /// then a request that needs a token would go out bare and come back 401,
  /// so the client waits for this instead.
  Future<void> get ready => _ready.future;

  bool get isReady => _ready.isCompleted;

  /// Called when the session is known: restored from the device or signed in.
  void markReady() {
    if (!_ready.isCompleted) {
      _ready.complete();
    }
  }

  /// Called when the API answers 401, so the app can drop the session and send
  /// the shopper back to the sign in screen.
  void Function()? onUnauthorized;

  String? get token => _token;

  void set(String? token) {
    _token = token;
    markReady();
  }
}
