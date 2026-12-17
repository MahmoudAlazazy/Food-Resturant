import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../catalog/domain/entities/restaurant.dart';

/// Info tab: where the restaurant is and how long delivery takes.
class RestaurantInfoTab extends StatelessWidget {
  const RestaurantInfoTab({
    required this.restaurant,
    required this.address,
    super.key,
  });

  final Restaurant restaurant;
  final String address;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (address.isNotEmpty) _InfoRow(label: 'Address', value: address),
        _InfoRow(label: 'Cuisine', value: restaurant.cuisine),
        _InfoRow(
          label: 'Delivery time',
          value: '${restaurant.deliveryMin}-${restaurant.deliveryMax} min',
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(value, style: AppTypography.body),
        ],
      ),
    );
  }
}
