import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_image.dart';
import '../../../../core/widgets/circle_icon_button.dart';
import '../../../catalog/domain/entities/product_detail.dart';
import 'product_gallery_strip.dart';

/// The product photo, the gallery strip over it and the round controls on top.
class ProductHero extends StatelessWidget {
  const ProductHero({
    required this.detail,
    required this.height,
    required this.galleryIndex,
    required this.onGallerySelected,
    required this.onShare,
    super.key,
  });

  final ProductDetail detail;
  final double height;
  final int galleryIndex;
  final ValueChanged<int> onGallerySelected;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Stack(
        children: <Widget>[
          Positioned.fill(child: AppImage(asset: _photo)),
          Positioned(
            top: AppSpacing.sm,
            left: AppSpacing.screenHorizontal,
            right: AppSpacing.screenHorizontal,
            child: Row(
              children: <Widget>[
                AppBackButton(
                  onTap: () => Navigator.of(context).pop(),
                  background: AppColors.overlay,
                ),
                const Spacer(),
                CircleIconButton(
                  icon: Icons.ios_share,
                  iconSize: 17,
                  background: AppColors.overlay,
                  onTap: onShare,
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: AppSpacing.md,
            child: ProductGalleryStrip(
              images: detail.gallery,
              selectedIndex: galleryIndex,
              onSelect: onGallerySelected,
            ),
          ),
        ],
      ),
    );
  }

  /// The picture the shopper picked in the strip under the hero.
  String get _photo {
    if (detail.gallery.isEmpty) {
      return detail.heroImage;
    }
    return detail.gallery[galleryIndex.clamp(0, detail.gallery.length - 1)];
  }
}
