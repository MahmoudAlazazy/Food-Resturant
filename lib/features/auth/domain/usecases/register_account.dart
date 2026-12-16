import '../entities/auth_user.dart';
import '../repositories/auth_repository.dart';

/// Creates a new account.
class RegisterAccount {
  const RegisterAccount(this._repository);

  final AuthRepository _repository;

  Future<AuthUser> call({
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
