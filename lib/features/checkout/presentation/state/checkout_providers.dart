import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_failure.dart';
import '../../data/repositories/local_checkout_repository.dart';
import '../../domain/entities/checkout_options.dart';
import '../../domain/entities/delivery_address.dart';
import '../../domain/entities/payment_method.dart';
import '../../domain/repositories/checkout_repository.dart';
import '../../domain/usecases/get_checkout_options.dart';
import '../../domain/usecases/place_order.dart';

final checkoutRepositoryProvider = Provider<CheckoutRepository>(
  (ref) => const LocalCheckoutRepository(),
);

final getCheckoutOptionsUseCaseProvider = Provider<GetCheckoutOptions>(
  (ref) => GetCheckoutOptions(ref.watch(checkoutRepositoryProvider)),
);

final placeOrderUseCaseProvider = Provider<PlaceOrder>(
  (ref) => PlaceOrder(ref.watch(checkoutRepositoryProvider)),
);

final checkoutOptionsProvider = Provider<CheckoutOptions>(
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

final checkoutControllerProvider =
    NotifierProvider<CheckoutController, CheckoutState>(CheckoutController.new);

class CheckoutController extends Notifier<CheckoutState> {
  @override
  CheckoutState build() => const CheckoutState();

  Future<String?> place({required int totalDzd, required int itemCount}) async {
    state = const CheckoutState(busy: true);
    try {
      final String number = await ref.read(placeOrderUseCaseProvider)(
        totalDzd: totalDzd,
        itemCount: itemCount,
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
  String build() {
    final List<DeliveryAddress> addresses = ref
        .watch(checkoutOptionsProvider)
        .addresses;
    if (addresses.isEmpty) {
      return '';
    }
    return addresses
        .firstWhere(
          (DeliveryAddress address) => address.isDefault,
          orElse: () => addresses.first,
        )
        .id;
  }

  void select(String id) => state = id;
}

class SelectedPayment extends Notifier<String> {
  @override
  String build() {
    final List<PaymentMethod> payments = ref
        .watch(checkoutOptionsProvider)
        .payments;
    if (payments.isEmpty) {
      return '';
    }
    return payments
        .firstWhere(
          (PaymentMethod payment) => payment.isDefault,
          orElse: () => payments.first,
        )
        .id;
  }

  void select(String id) => state = id;
}
