import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// The small green "Default" tag next to the address checkout uses.
class DefaultBadge extends StatelessWidget {
  const DefaultBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.16),
        borderRadius: AppRadii.pillRadius,
      ),
      child: Text(
        AppStrings.defaultBadge,
        style: AppTypography.captionStrong.copyWith(
          color: AppColors.primary,
          fontSize: 11,
        ),
      ),
    );
  }
}
