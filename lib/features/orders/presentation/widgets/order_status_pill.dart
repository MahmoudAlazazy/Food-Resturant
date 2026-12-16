import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../domain/entities/order.dart';

/// The order's real state, shown with the same pill on every list and screen.
class OrderStatusPill extends StatelessWidget {
  const OrderStatusPill({required this.status, super.key});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    return StatusPill(label: _label, icon: _icon);
  }

  String get _label {
    switch (status) {
      case OrderStatus.preparing:
        return AppStrings.preparing;
      case OrderStatus.onTheWay:
        return AppStrings.onTheWay;
      case OrderStatus.delivered:
        return AppStrings.delivered;
      case OrderStatus.cancelled:
        return AppStrings.cancelled;
    }
  }

  IconData get _icon {
    switch (status) {
      case OrderStatus.preparing:
        return Icons.restaurant;
      case OrderStatus.onTheWay:
        return Icons.delivery_dining;
      case OrderStatus.delivered:
        return Icons.check;
      case OrderStatus.cancelled:
        return Icons.close;
    }
  }
}
