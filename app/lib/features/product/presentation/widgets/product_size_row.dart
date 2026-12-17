import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/size_tile.dart';
import '../../../catalog/domain/entities/dish_size.dart';

/// The portion heading and its tiles: equal width, one row, name over price.
class ProductSizeRow extends StatelessWidget {
  const ProductSizeRow({
    required this.sizes,
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  });

  final List<DishSize> sizes;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          AppStrings.selectSize,
          style: AppTypography.sectionTitle.copyWith(fontSize: 18),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: <Widget>[
            for (int index = 0; index < sizes.length; index++) ...<Widget>[
              if (index > 0) const SizedBox(width: AppSpacing.md),
              Expanded(
                child: SizeTile(
                  size: sizes[index],
                  selected: index == selectedIndex,
                  onTap: () => onSelected(index),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
