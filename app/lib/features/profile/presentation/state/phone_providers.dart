import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/repository_providers.dart';
import '../../../../core/errors/app_failure.dart';
import '../../domain/phone_number.dart';
import 'profile_providers.dart';

/// Busy flag, failure and saved flag of the phone field.
class PhoneFormState {
  const PhoneFormState({
    this.busy = false,
    this.error,
    this.invalid = false,
    this.saved = false,
  });

  final bool busy;
  final String? error;

  /// The typed number is not a mobile this app can call.
  final bool invalid;
  final bool saved;
}

final phoneFormProvider =
    NotifierProvider<PhoneFormController, PhoneFormState>(
      PhoneFormController.new,
    );

class PhoneFormController extends Notifier<PhoneFormState> {
  @override
  PhoneFormState build() => const PhoneFormState();

  /// Validates, saves, then reloads the profile so every screen sees it.
  Future<bool> save(String raw) async {
    final String? phone = PhoneNumber.normalize(raw);
    if (phone == null) {
      state = const PhoneFormState(invalid: true);
      return false;
    }
    state = const PhoneFormState(busy: true);
    try {
      await ref.read(profileRepositoryProvider).savePhone(phone);
      ref.invalidate(profileProvider);
      state = const PhoneFormState(saved: true);
      return true;
    } on AppFailure catch (failure) {
      state = PhoneFormState(error: failure.message);
      return false;
    }
  }

  /// Drops the message once the shopper starts typing again.
  void clearMessage() {
    if (state.error != null || state.saved || state.invalid) {
      state = const PhoneFormState();
    }
  }
}
