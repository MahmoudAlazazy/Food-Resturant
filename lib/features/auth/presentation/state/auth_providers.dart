import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/repository_providers.dart';
import '../../../../core/errors/app_failure.dart';
import '../../data/datasources/session_storage.dart';
import '../../data/repositories/api_auth_repository.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/register_account.dart';
import '../../domain/usecases/request_password_reset.dart';
import '../../domain/usecases/reset_password.dart';
import '../../domain/usecases/sign_in.dart';
import '../../domain/usecases/verify_reset_code.dart';

final sessionStorageProvider = Provider<SessionStorage>(
  (ref) => const SessionStorage(),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => ApiAuthRepository(ref.watch(apiClientProvider)),
);

final signInUseCaseProvider = Provider<SignIn>(
  (ref) => SignIn(ref.watch(authRepositoryProvider)),
);

final registerAccountUseCaseProvider = Provider<RegisterAccount>(
  (ref) => RegisterAccount(ref.watch(authRepositoryProvider)),
);

final requestPasswordResetUseCaseProvider = Provider<RequestPasswordReset>(
  (ref) => RequestPasswordReset(ref.watch(authRepositoryProvider)),
);

final verifyResetCodeUseCaseProvider = Provider<VerifyResetCode>(
  (ref) => VerifyResetCode(ref.watch(authRepositoryProvider)),
);

final resetPasswordUseCaseProvider = Provider<ResetPassword>(
  (ref) => ResetPassword(ref.watch(authRepositoryProvider)),
);

/// Busy flag, last failure and the signed in account.
class AuthState {
  const AuthState({this.busy = false, this.error, this.user, this.restoring = false});

  final bool busy;
  final String? error;
  final AuthUser? user;

  /// True while the saved session is being read at launch.
  final bool restoring;

  bool get isSignedIn => user != null;

  AuthState copyWith({
    bool? busy,
    String? error,
    AuthUser? user,
    bool clearError = false,
  }) {
    return AuthState(
      busy: busy ?? this.busy,
      error: clearError ? null : (error ?? this.error),
      user: user ?? this.user,
    );
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);

/// True only once a session has been read and a user is signed in; screens that
/// fetch account data watch this instead of firing at boot.
final signedInProvider = Provider<bool>((ref) {
  final AuthState state = ref.watch(authControllerProvider);
  return !state.restoring && state.isSignedIn;
});

final sessionUserProvider = Provider<AuthUser?>(
  (ref) => ref.watch(authControllerProvider).user,
);

class AuthController extends Notifier<AuthState> {
  final Completer<void> _ready = Completer<void>();

  /// Completes once the saved session has been read, so the splash screen can
  /// wait for it instead of guessing before it lands.
  Future<void> get ready => _ready.future;

  @override
  AuthState build() {
    ref.read(authTokenHolderProvider).onUnauthorized = expireSession;
    unawaited(_restore());
    return const AuthState(restoring: true);
  }

  /// Reads the session saved on the device, so a reload opens the app instead
  /// of the sign in screen.
  Future<void> _restore() async {
    try {
      final AuthSession? session = await ref.read(sessionStorageProvider).read();
      if (session == null) {
        state = const AuthState();
        return;
      }
      ref.read(authTokenHolderProvider).set(session.token);
      state = AuthState(user: session.user);
    } finally {
      ref.read(authTokenHolderProvider).markReady();
      if (!_ready.isCompleted) {
        _ready.complete();
      }
    }
  }

  Future<bool> signIn({required String email, required String password}) {
    return _run(() => ref.read(signInUseCaseProvider)(email: email, password: password));
  }

  Future<bool> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) {
    return _run(
      () => ref.read(registerAccountUseCaseProvider)(
        name: name,
        email: email,
        phone: phone,
        password: password,
      ),
    );
  }

  Future<bool> requestResetCode({required String email}) {
    return _runVoid(
      () => ref.read(requestPasswordResetUseCaseProvider)(email: email),
    );
  }

  Future<bool> verifyCode({required String email, required String code}) {
    return _runVoid(
      () => ref.read(verifyResetCodeUseCaseProvider)(email: email, code: code),
    );
  }

  Future<bool> resetPassword({
    required String email,
    required String code,
    required String password,
  }) {
    return _runVoid(
      () => ref.read(resetPasswordUseCaseProvider)(
        email: email,
        code: code,
        password: password,
      ),
    );
  }

  /// Clears a failure left over from another screen, so the sign in and sign
  /// up screens open clean.
  void clearError() {
    if (state.error != null) {
      state = state.copyWith(clearError: true);
    }
  }

  /// Drops the session and everything saved with it.
  void signOut() {
    ref.read(authTokenHolderProvider).set(null);
    state = const AuthState();
    unawaited(ref.read(sessionStorageProvider).clear());
  }

  /// The API answered 401: the token is gone or expired. A 401 that lands
  /// while the saved session is still being read is not a signed in shopper
  /// being refused, so it must not throw the session away.
  void expireSession() {
    if (!state.restoring && state.isSignedIn) {
      signOut();
    }
  }

  Future<bool> _run(Future<AuthSession> Function() action) async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      final AuthSession session = await action();
      await ref.read(sessionStorageProvider).write(session);
      ref.read(authTokenHolderProvider).set(session.token);
      state = AuthState(user: session.user);
      return true;
    } on AppFailure catch (failure) {
      state = state.copyWith(busy: false, error: failure.message);
      return false;
    }
  }

  Future<bool> _runVoid(Future<void> Function() action) async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      await action();
      state = state.copyWith(busy: false, clearError: true);
      return true;
    } on AppFailure catch (failure) {
      state = state.copyWith(busy: false, error: failure.message);
      return false;
    }
  }
}
