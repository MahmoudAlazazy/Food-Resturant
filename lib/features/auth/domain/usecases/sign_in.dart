import '../entities/auth_session.dart';
import '../repositories/auth_repository.dart';

/// Signs an existing account in.
class SignIn {
  const SignIn(this._repository);

  final AuthRepository _repository;

  Future<AuthSession> call({required String email, required String password}) =>
      _repository.signIn(email: email, password: password);
}
