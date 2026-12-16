import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/repository_providers.dart';
import '../../../../core/errors/app_failure.dart';
import '../../domain/usecases/cancel_order.dart';
import 'orders_providers.dart';

final cancelOrderUseCaseProvider = Provider<CancelOrder>(
  (ref) => CancelOrder(ref.watch(ordersRepositoryProvider)),
);

/// Busy flag and last failure of the cancel action.
class CancelOrderState {
  const CancelOrderState({this.busy = false, this.error});

  final bool busy;
  final String? error;
}

final cancelOrderProvider =
    NotifierProvider<CancelOrderController, CancelOrderState>(
      CancelOrderController.new,
    );

class CancelOrderController extends Notifier<CancelOrderState> {
  @override
  CancelOrderState build() => const CancelOrderState();

  /// Cancels the order, then reloads the feed so the tabs and the detail
  /// screen both show it as cancelled.
  Future<bool> cancel(String id) async {
    state = const CancelOrderState(busy: true);
    try {
      await ref.read(cancelOrderUseCaseProvider)(id);
      ref.invalidate(ordersProvider);
      state = const CancelOrderState();
      return true;
    } on AppFailure catch (failure) {
      state = CancelOrderState(error: failure.message);
      return false;
    }
  }

  /// Drops a message the shopper has already read.
  void clearError() {
    if (state.error != null) {
      state = CancelOrderState(busy: state.busy);
    }
  }
}
