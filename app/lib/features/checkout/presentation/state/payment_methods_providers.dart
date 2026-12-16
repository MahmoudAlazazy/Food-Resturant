import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_failure.dart';
import 'checkout_providers.dart';

/// Busy flag and last failure of the card the shopper is editing.
class PaymentMethodEditState {
  const PaymentMethodEditState({this.busy = false, this.error});

  final bool busy;
  final String? error;
}

final paymentMethodEditProvider =
    NotifierProvider<PaymentMethodEditController, PaymentMethodEditState>(
      PaymentMethodEditController.new,
    );

class PaymentMethodEditController extends Notifier<PaymentMethodEditState> {
  @override
  PaymentMethodEditState build() => const PaymentMethodEditState();

  Future<bool> rename(String id, String brand) {
    return _run(
      () => ref.read(checkoutRepositoryProvider).renamePaymentMethod(id, brand),
    );
  }

  Future<bool> makeDefault(String id) {
    return _run(
      () => ref.read(checkoutRepositoryProvider).setDefaultPaymentMethod(id),
    );
  }

  Future<bool> remove(String id) {
    return _run(
      () => ref.read(checkoutRepositoryProvider).deletePaymentMethod(id),
    );
  }

  void clearError() {
    if (state.error != null) {
      state = PaymentMethodEditState(busy: state.busy);
    }
  }

  /// Runs a write, then reloads the options so every screen sees the change.
  Future<bool> _run(Future<void> Function() write) async {
    state = const PaymentMethodEditState(busy: true);
    try {
      await write();
      ref.invalidate(checkoutOptionsProvider);
      state = const PaymentMethodEditState();
      return true;
    } on AppFailure catch (failure) {
      state = PaymentMethodEditState(error: failure.message);
      return false;
    }
  }
}
