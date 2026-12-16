import '../repositories/auth_repository.dart';

/// Checks the six digit code sent to the account email.
class VerifyResetCode {
  const VerifyResetCode(this._repository);

  final AuthRepository _repository;

  Future<void> call({required String email, required String code}) =>
      _repository.verifyCode(email: email, code: code);
}
