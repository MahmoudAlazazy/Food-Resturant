import '../entities/auth_session.dart';
import '../repositories/auth_repository.dart';

/// Creates a new account.
class RegisterAccount {
  const RegisterAccount(this._repository);

  final AuthRepository _repository;

  Future<AuthSession> call({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) => _repository.register(
    name: name,
    email: email,
    phone: phone,
    password: password,
  );
}
