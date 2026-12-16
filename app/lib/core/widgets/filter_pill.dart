import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Filter pill of the restaurants list.
class FilterPill extends StatelessWidget {
  const FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.height = 42,
    this.textStyle,
    this.horizontalPadding = AppSpacing.xl,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final double height;
  final TextStyle? textStyle;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: height,
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surfaceMuted,
          borderRadius: AppRadii.pillRadius,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: (textStyle ?? AppTypography.listTitle).copyWith(
            color: selected ? AppColors.black : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
