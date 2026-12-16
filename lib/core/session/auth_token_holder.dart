/// Keeps the current session token where the HTTP client can read it, without
/// the client depending on the auth feature.
class AuthTokenHolder {
  String? _token;

  /// Called when the API answers 401, so the app can drop the session and send
  /// the shopper back to the sign in screen.
  void Function()? onUnauthorized;

  String? get token => _token;

  void set(String? token) => _token = token;
}
