import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/product_layout.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../catalog/domain/entities/product_detail.dart';
import 'product_add_bar.dart';
import 'product_hero.dart';
import 'product_restaurant_section.dart';
import 'product_size_row.dart';
import 'product_title_section.dart';

/// The product screen: everything scrolls above the add bar.
///
/// The hero gives up height on a viewport shorter than the reference phone so
/// the portion row always clears the add bar instead of sitting under it.
class ProductBody extends StatelessWidget {
  const ProductBody({
    required this.detail,
    required this.sizeIndex,
    required this.quantity,
    required this.galleryIndex,
    required this.onSizeSelected,
    required this.onGallerySelected,
    required this.onIncrement,
    required this.onDecrement,
    required this.onAdd,
    required this.onShare,
    super.key,
  });

  final ProductDetail detail;
  final int sizeIndex;
  final int quantity;
  final int galleryIndex;
  final ValueChanged<int> onSizeSelected;
  final ValueChanged<int> onGallerySelected;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onAdd;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final int price = detail.sizes.isEmpty
        ? detail.dish.finalPriceEgp
        : detail.sizes[sizeIndex].finalPriceEgp;
    return Column(
      children: <Widget>[
        Expanded(
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double heroHeight = (constraints.maxHeight -
                      ProductLayout.bodyBelowHero)
                  .clamp(ProductLayout.minHeroHeight, ProductLayout.heroHeight)
                  .toDouble();
              return SingleChildScrollView(
                padding: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    ProductHero(
                      detail: detail,
                      height: heroHeight,
                      galleryIndex: galleryIndex,
                      onGallerySelected: onGallerySelected,
                      onShare: onShare,
                    ),
                    Padding(
                      padding: AppSpacing.screen,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const SizedBox(height: AppSpacing.lg),
                          ProductTitleSection(detail: detail),
                          const SizedBox(height: AppSpacing.lg),
                          const Divider(color: AppColors.divider, height: 1),
                          const SizedBox(height: 14),
                          ProductRestaurantSection(detail: detail),
                          if (detail.sizes.isNotEmpty) ...<Widget>[
                            const SizedBox(height: AppSpacing.xl),
                            ProductSizeRow(
                              sizes: detail.sizes,
                              selectedIndex: sizeIndex,
                              onSelected: onSizeSelected,
                            ),
                          ],
                          const SizedBox(height: AppSpacing.xxl),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        ProductAddBar(
          price: price,
          quantity: quantity,
          onIncrement: onIncrement,
          onDecrement: onDecrement,
          onAdd: onAdd,
          originalPrice: detail.sizes.isEmpty
              ? detail.dish.priceEgp
              : detail.sizes[sizeIndex].priceEgp,
          discountPercent: detail.dish.discountPercent,
        ),
      ],
    );
  }
}
