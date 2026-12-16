import '../repositories/auth_repository.dart';

/// Stores the new password after the code was accepted.
class ResetPassword {
  const ResetPassword(this._repository);

  final AuthRepository _repository;

  Future<void> call({
    required String email,
    required String code,
    required String password,
  }) => _repository.resetPassword(
    email: email,
    code: code,
    password: password,
  );
}
