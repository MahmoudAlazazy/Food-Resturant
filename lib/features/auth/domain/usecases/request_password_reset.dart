import '../repositories/auth_repository.dart';

/// Asks the account to send a verification code.
class RequestPasswordReset {
  const RequestPasswordReset(this._repository);

  final AuthRepository _repository;

  Future<void> call({required String email}) =>
      _repository.requestPasswordReset(email: email);
}
