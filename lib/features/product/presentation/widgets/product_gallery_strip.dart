import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_image.dart';

/// The thumbnail strip that overlaps the bottom of the hero photo.
class ProductGalleryStrip extends StatelessWidget {
  const ProductGalleryStrip({
    required this.images,
    required this.selectedIndex,
    required this.onSelect,
    super.key,
  });

  final List<String> images;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenHorizontal,
        ),
        itemCount: images.length,
        separatorBuilder: (BuildContext context, int index) =>
            const SizedBox(width: AppSpacing.sm),
        itemBuilder: (BuildContext context, int index) {
          final bool selected = index == selectedIndex;
          return GestureDetector(
            onTap: () => onSelect(index),
            child: Container(
              width: 60,
              decoration: BoxDecoration(
                borderRadius: AppRadii.smRadius,
                border: Border.all(
                  color: selected ? AppColors.primary : Colors.transparent,
                  width: 2,
                ),
              ),
              padding: const EdgeInsets.all(2),
              child: AppImage(
                asset: images[index],
                borderRadius: const BorderRadius.all(Radius.circular(8)),
              ),
            ),
          );
        },
      ),
    );
  }
}
