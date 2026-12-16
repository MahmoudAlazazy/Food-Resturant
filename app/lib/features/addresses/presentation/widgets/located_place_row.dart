import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// What the map found under the pin, with the way to look it up again.
class LocatedPlaceRow extends StatelessWidget {
  const LocatedPlaceRow({
    required this.text,
    required this.busy,
    required this.onChange,
    super.key,
  });

  final String text;
  final bool busy;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadii.card,
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.location_on_rounded,
              size: 20,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  text.isEmpty ? AppStrings.addressPickOnMap : text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyStrong,
                ),
                const SizedBox(height: 2),
                Text(
                  busy ? AppStrings.addressLooking : AppStrings.addressDragPin,
                  style: AppTypography.caption,
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: busy ? null : onChange,
            child: Text(
              AppStrings.addressChange,
              style: AppTypography.bodyStrong.copyWith(
                color: AppColors.primary,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
