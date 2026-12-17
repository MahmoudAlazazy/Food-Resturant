import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/repository_providers.dart';
import '../../../../core/errors/app_failure.dart';
import '../../../auth/presentation/state/auth_providers.dart';
import '../../../profile/domain/entities/user_profile.dart';
import '../../../profile/presentation/state/profile_providers.dart';
import '../../data/repositories/api_checkout_repository.dart';
import '../../domain/entities/checkout_options.dart';
import '../../domain/entities/payment_method.dart';
import '../../domain/entities/place_order_line.dart';
import '../../domain/repositories/checkout_repository.dart';
import '../../domain/usecases/get_checkout_options.dart';
import '../../domain/usecases/place_order.dart';

final checkoutRepositoryProvider = Provider<CheckoutRepository>(
  (ref) => ApiCheckoutRepository(ref.watch(apiClientProvider)),
);

final getCheckoutOptionsUseCaseProvider = Provider<GetCheckoutOptions>(
  (ref) => GetCheckoutOptions(ref.watch(checkoutRepositoryProvider)),
);

final placeOrderUseCaseProvider = Provider<PlaceOrder>(
  (ref) => PlaceOrder(ref.watch(checkoutRepositoryProvider)),
);

final checkoutOptionsProvider = FutureProvider<CheckoutOptions>((ref) {
  // Cards belong to the signed in shopper; a different account reloads them.
  if (ref.watch(sessionUserProvider)?.email == null) {
    return const CheckoutOptions(payments: <PaymentMethod>[]);
  }
  return ref.watch(getCheckoutOptionsUseCaseProvider)();
});

final selectedPaymentProvider = NotifierProvider<SelectedPayment, String>(
  SelectedPayment.new,
);

/// Busy flag, the placed order number and the last failure.
class CheckoutState {
  const CheckoutState({
    this.busy = false,
    this.orderNumber,
    this.error,
    this.needsPhone = false,
  });

  final bool busy;
  final String? orderNumber;
  final String? error;

  /// The order stopped because the account has no phone to call.
  final bool needsPhone;
}

/// Adds the first address or payment method, then refreshes the options.
final checkoutSetupProvider =
    NotifierProvider<CheckoutSetupController, CheckoutSetupState>(
      CheckoutSetupController.new,
    );

class CheckoutSetupState {
  const CheckoutSetupState({this.busy = false, this.error});

  final bool busy;
  final String? error;
}

class CheckoutSetupController extends Notifier<CheckoutSetupState> {
  @override
  CheckoutSetupState build() => const CheckoutSetupState();

  /// Drops a message the shopper has already acted on.
  void clearError() {
    if (state.error != null) {
      state = CheckoutSetupState(busy: state.busy);
    }
  }

  Future<bool> addCashOnDelivery(String brand) {
    return _run(
      () => ref.read(checkoutRepositoryProvider).addPaymentMethod(brand: brand),
    );
  }

  Future<bool> _run(Future<void> Function() action) async {
    state = const CheckoutSetupState(busy: true);
    try {
      await action();
      ref.invalidate(checkoutOptionsProvider);
      state = const CheckoutSetupState();
      return true;
    } on AppFailure catch (failure) {
      state = CheckoutSetupState(error: failure.message);
      return false;
    }
  }
}

final checkoutControllerProvider =
    NotifierProvider<CheckoutController, CheckoutState>(CheckoutController.new);

class CheckoutController extends Notifier<CheckoutState> {
  @override
  CheckoutState build() => const CheckoutState();

  Future<String?> place({
    required List<PlaceOrderLine> lines,
    String restaurantId = '',
  }) async {
    // The kitchen cannot call a customer without a number, so the order stops
    // here and the screen points at the profile instead.
    final String phone = await _phone();
    if (phone.isEmpty) {
      state = const CheckoutState(
        error: AppStrings.phoneRequiredForOrder,
        needsPhone: true,
      );
      return null;
    }
    state = const CheckoutState(busy: true);
    try {
      final String number = await ref.read(placeOrderUseCaseProvider)(
        lines: lines,
        restaurantId: restaurantId,
      );
      state = CheckoutState(orderNumber: number);
      return number;
    } on AppFailure catch (failure) {
      state = CheckoutState(error: failure.message);
      return null;
    }
  }

  /// The saved number, or a marker that it could not be read: the API still
  /// refuses the order itself, so an unreachable profile must not block it.
  Future<String> _phone() async {
    try {
      final UserProfile profile = await ref.read(profileProvider.future);
      return profile.phone.trim();
    } on AppFailure {
      return 'unverified';
    }
  }
}

class SelectedPayment extends Notifier<String> {
  @override
  String build() => '';

  void select(String id) => state = id;
}

/// The card the user picked, or the default one.
String resolvePaymentId(CheckoutOptions options, String selected) {
  if (selected.isNotEmpty) {
    return selected;
  }
  if (options.payments.isEmpty) {
    return '';
  }
  return options.payments
      .firstWhere(
        (PaymentMethod payment) => payment.isDefault,
        orElse: () => options.payments.first,
      )
      .id;
}
