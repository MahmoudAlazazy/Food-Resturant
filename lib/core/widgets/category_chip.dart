import 'package:material_ui/material_ui.dart';

import '../../features/catalog/domain/entities/category.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Category pill: green when selected, dark grey otherwise.
class CategoryChip extends StatelessWidget {
  const CategoryChip({
    required this.category,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final Category category;
  final bool selected;
  final VoidCallback onTap;

  static const Map<CategoryIcon, IconData> _icons = <CategoryIcon, IconData>{
    CategoryIcon.burger: Icons.lunch_dining,
    CategoryIcon.pizza: Icons.local_pizza,
    CategoryIcon.noodles: Icons.ramen_dining,
    CategoryIcon.salad: Icons.rice_bowl,
  };

  @override
  Widget build(BuildContext context) {
    final Color foreground = selected ? AppColors.black : AppColors.textPrimary;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surfaceMuted,
          borderRadius: AppRadii.pillRadius,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(_icons[category.icon], size: 18, color: foreground),
            const SizedBox(width: AppSpacing.sm),
            Text(
              category.label,
              style: AppTypography.listTitle.copyWith(color: foreground),
            ),
          ],
        ),
      ),
    );
  }
}
