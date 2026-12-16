/// Failure raised by the data layer and surfaced to the presentation layer.
sealed class AppFailure implements Exception {
  const AppFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

final class DataFailure extends AppFailure {
  const DataFailure(super.message);
}

/// Why a sign in, registration or password reset was refused.
enum AuthFailureReason {
  invalidCredentials,
  emailInUse,
  unknownEmail,
  wrongCode,
  termsNotAccepted,
}

final class AuthFailure extends AppFailure {
  const AuthFailure(this.reason, super.message);

  final AuthFailureReason reason;
}
