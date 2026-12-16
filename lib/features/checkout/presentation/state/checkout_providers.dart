import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/repository_providers.dart';
import '../../../../core/errors/app_failure.dart';
import '../../data/repositories/api_checkout_repository.dart';
import '../../domain/entities/checkout_options.dart';
import '../../domain/entities/delivery_address.dart';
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

final checkoutOptionsProvider = FutureProvider<CheckoutOptions>(
  (ref) => ref.watch(getCheckoutOptionsUseCaseProvider)(),
);

final selectedAddressProvider = NotifierProvider<SelectedAddress, String>(
  SelectedAddress.new,
);

final selectedPaymentProvider = NotifierProvider<SelectedPayment, String>(
  SelectedPayment.new,
);

/// Busy flag, the placed order number and the last failure.
class CheckoutState {
  const CheckoutState({this.busy = false, this.orderNumber, this.error});

  final bool busy;
  final String? orderNumber;
  final String? error;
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

  Future<bool> addAddress({
    required String label,
    required String line,
    required String city,
  }) {
    return _run(
      () => ref
          .read(checkoutRepositoryProvider)
          .addAddress(label: label, line: line, city: city),
    );
  }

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

  Future<String?> place({required List<PlaceOrderLine> lines}) async {
    state = const CheckoutState(busy: true);
    try {
      final String number = await ref.read(placeOrderUseCaseProvider)(
        lines: lines,
      );
      state = CheckoutState(orderNumber: number);
      return number;
    } on AppFailure catch (failure) {
      state = CheckoutState(error: failure.message);
      return null;
    }
  }
}

class SelectedAddress extends Notifier<String> {
  @override
  String build() => '';

  void select(String id) => state = id;
}

class SelectedPayment extends Notifier<String> {
  @override
  String build() => '';

  void select(String id) => state = id;
}

/// The address the user picked, or the default one.
String resolveAddressId(CheckoutOptions options, String selected) {
  if (selected.isNotEmpty) {
    return selected;
  }
  if (options.addresses.isEmpty) {
    return '';
  }
  return options.addresses
      .firstWhere(
        (DeliveryAddress address) => address.isDefault,
        orElse: () => options.addresses.first,
      )
      .id;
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
