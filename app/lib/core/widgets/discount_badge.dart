import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Green pill showing the discount of a dish.
class DiscountBadge extends StatelessWidget {
  const DiscountBadge({
    required this.label,
    this.compact = false,
    super.key,
  });

  final String label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 4 : 5,
      ),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            Icons.local_offer,
            size: compact ? 10 : 12,
            color: AppColors.black,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTypography.captionStrong.copyWith(
              color: AppColors.black,
              fontSize: compact ? 10 : 12,
            ),
          ),
        ],
      ),
    );
  }
}
