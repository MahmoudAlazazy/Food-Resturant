import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// One of the two cells of the preparation time / cuisine card.
class ProductInfoTile extends StatelessWidget {
  const ProductInfoTile({
    required this.icon,
    required this.label,
    required this.value,
    super.key,
  });

  final Widget icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 34,
          height: 34,
          decoration: const BoxDecoration(
            color: AppColors.surfaceMuted,
            shape: BoxShape.circle,
          ),
          child: IconTheme(
            data: const IconThemeData(
              size: 17,
              color: AppColors.textPrimary,
            ),
            child: icon,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              label,
              style: AppTypography.caption.copyWith(fontSize: 11),
            ),
            const SizedBox(height: 2),
            Text(value, style: AppTypography.bodyStrong),
          ],
        ),
      ],
    );
  }
}
