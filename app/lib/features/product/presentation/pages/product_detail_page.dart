import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/formatting/price_formatter.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_confirm_dialog.dart';
import '../../../../core/widgets/app_image.dart';
import '../../../../core/widgets/async_view.dart';
import '../../../../core/widgets/cloche_icon.dart';
import '../../../../core/widgets/discount_badge.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/quantity_stepper.dart';
import '../../../../core/widgets/rating_label.dart';
import '../../../../core/widgets/size_tile.dart';
import '../../../cart/domain/cart_state.dart';
import '../../../cart/presentation/state/cart_providers.dart';
import '../../../catalog/domain/entities/dish_size.dart';
import '../../../catalog/domain/entities/product_detail.dart';
import '../../../catalog/presentation/state/catalog_providers.dart';
import '../../../favorites/presentation/state/favorites_providers.dart';
import '../widgets/product_gallery_strip.dart';
import '../widgets/product_info_tile.dart';

/// Product screen: hero gallery, restaurant card, portion tiles and the add
/// to cart bar.
class ProductDetailPage extends ConsumerStatefulWidget {
  const ProductDetailPage({required this.dishId, super.key});

  final String dishId;

  @override
  ConsumerState<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends ConsumerState<ProductDetailPage> {
  int _sizeIndex = 0;
  int _quantity = 1;
  int _galleryIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: AsyncView<ProductDetail>(
        value: ref.watch(productDetailProvider(widget.dishId)),
        onRetry: () => ref.invalidate(productDetailProvider(widget.dishId)),
        builder: (ProductDetail detail) => _ProductBody(
          detail: detail,
          sizeIndex: _sizeIndex,
          quantity: _quantity,
          galleryIndex: _galleryIndex,
          onSizeSelected: (int index) => setState(() => _sizeIndex = index),
          onGallerySelected: (int index) =>
              setState(() => _galleryIndex = index),
          onIncrement: () => setState(() => _quantity++),
          onDecrement: () => setState(() {
            if (_quantity > 1) {
              _quantity--;
            }
          }),
          onAdd: () => _addToCart(detail),
        ),
      ),
    );
  }

  Future<void> _addToCart(ProductDetail detail) async {
    final DishSize? size =
        detail.sizes.isEmpty ? null : detail.sizes[_sizeIndex];
    final CartLine line = CartLine(
      dishId: detail.dish.id,
      restaurantId: detail.restaurantId,
      name: detail.dish.name,
      image: detail.dish.image,
      sizeLabel: size?.label ?? '',
      variantLabel: '',
      unitPriceEgp: size?.finalPriceEgp ?? detail.dish.finalPriceEgp,
      quantity: _quantity,
    );
    final CartNotifier cart = ref.read(cartProvider.notifier);
    if (!cart.add(line)) {
      // One delivery comes from one kitchen, so the shopper chooses.
      final bool startNew = await showAppConfirmDialog(
        context,
        title: AppStrings.newCartTitle,
        body: AppStrings.newCartBody(
          ref.read(cartValueProvider).restaurantName,
          detail.restaurantName,
        ),
        confirmLabel: AppStrings.startNewCart,
        cancelLabel: AppStrings.keepCart,
      );
      if (!startNew) {
        return;
      }
      cart.replaceWith(line);
    }
    if (!mounted) {
      return;
    }
    Navigator.of(context).pushReplacementNamed(AppRoutes.mainCart);
  }
}

class _ProductBody extends StatelessWidget {
  const _ProductBody({
    required this.detail,
    required this.sizeIndex,
    required this.quantity,
    required this.galleryIndex,
    required this.onSizeSelected,
    required this.onGallerySelected,
    required this.onIncrement,
    required this.onDecrement,
    required this.onAdd,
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

  @override
  Widget build(BuildContext context) {
    final int price = detail.sizes.isEmpty
        ? detail.dish.finalPriceEgp
        : detail.sizes[sizeIndex].finalPriceEgp;
    return Column(
      children: <Widget>[
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _Hero(
                  detail: detail,
                  galleryIndex: galleryIndex,
                  onGallerySelected: onGallerySelected,
                ),
                Padding(
                  padding: AppSpacing.screen,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const SizedBox(height: 16),
                      _BadgeRow(detail: detail),
                      const SizedBox(height: 12),
                      _TitleRow(detail: detail),
                      const SizedBox(height: 16),
                      const Divider(color: AppColors.divider, height: 1),
                      const SizedBox(height: 14),
                      _RestaurantRow(detail: detail),
                      const SizedBox(height: 14),
                      const Divider(color: AppColors.divider, height: 1),
                      const SizedBox(height: 16),
                      _InfoCard(detail: detail),
                      if (detail.sizes.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 20),
                        Text(
                          AppStrings.selectSize,
                          style: AppTypography.sectionTitle.copyWith(
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: <Widget>[
                            for (int index = 0;
                                index < detail.sizes.length;
                                index++) ...<Widget>[
                              if (index > 0)
                                const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: SizeTile(
                                  size: detail.sizes[index],
                                  selected: index == sizeIndex,
                                  onTap: () => onSizeSelected(index),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        _AddToCartBar(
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

class _Hero extends StatelessWidget {
  const _Hero({
    required this.detail,
    required this.galleryIndex,
    required this.onGallerySelected,
  });

  final ProductDetail detail;
  final int galleryIndex;
  final ValueChanged<int> onGallerySelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 383,
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: AppImage(
              asset: detail.gallery.isEmpty
                  ? detail.heroImage
                  : detail.gallery[
                      galleryIndex.clamp(0, detail.gallery.length - 1)],
            ),
          ),
          Positioned(
            top: 8,
            left: AppSpacing.screenHorizontal,
            right: AppSpacing.screenHorizontal,
            child: Row(
              children: <Widget>[
                AppBackButton(
                  onTap: () => Navigator.of(context).pop(),
                  background: AppColors.overlay,
                ),
                const Spacer(),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 12,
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
}

class _BadgeRow extends StatelessWidget {
  const _BadgeRow({required this.detail});

  final ProductDetail detail;

  @override
  Widget build(BuildContext context) {
    final String? discount = detail.dish.discountLabel;
    return Row(
      children: <Widget>[
        if (discount != null) DiscountBadge(label: discount),
        const Spacer(),
        RatingLabel(
          rating: detail.dish.shownRating,
          reviewCount: detail.dish.reviewCount,
          textStyle: AppTypography.caption.copyWith(fontSize: 13),
          iconSize: 16,
        ),
      ],
    );
  }
}

class _TitleRow extends ConsumerWidget {
  const _TitleRow({required this.detail});

  final ProductDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool saved = ref.watch(favoriteDishIdsProvider).contains(detail.dish.id);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Expanded(
          child: Text(
            detail.dish.name,
            style: AppTypography.display.copyWith(
              fontSize: 30,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => ref.read(favoritesProvider.notifier).toggleDish(
                dishId: detail.dish.id,
                name: detail.dish.name,
                image: detail.dish.image,
                rating: detail.dish.shownRating,
                reviewCount: detail.dish.reviewCount ?? 0,
                priceLabel: detail.restaurantName,
              ),
          child: Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.all(Radius.circular(7)),
              border: Border.all(color: AppColors.primary, width: 1.5),
            ),
            child: Icon(
              saved ? Icons.bookmark : Icons.bookmark_border,
              size: 15,
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }
}

class _RestaurantRow extends StatelessWidget {
  const _RestaurantRow({required this.detail});

  final ProductDetail detail;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        SizedBox(
          width: 70,
          height: 50,
          child: AppImage(
            asset: detail.restaurantImage,
            borderRadius: AppRadii.smRadius,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(detail.restaurantName, style: AppTypography.cardTitle),
              const SizedBox(height: 4),
              Row(
                children: <Widget>[
                  const Icon(
                    Icons.location_on,
                    size: 14,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      detail.address,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const Icon(
          Icons.chevron_right,
          size: 22,
          color: AppColors.textSecondary,
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.detail});

  final ProductDetail detail;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: 14,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadii.tile,
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: ProductInfoTile(
              icon: const Icon(Icons.access_time),
              label: AppStrings.preparationTime,
              value: '${detail.preparationMinutes} min',
            ),
          ),
          Container(
            width: 1,
            height: 34,
            color: AppColors.divider,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: ProductInfoTile(
              icon: const ClocheIcon(
                color: AppColors.textPrimary,
                size: 17,
              ),
              label: AppStrings.cuisine,
              value: detail.cuisine,
            ),
          ),
        ],
      ),
    );
  }
}

class _AddToCartBar extends StatelessWidget {
  const _AddToCartBar({
    required this.price,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
    required this.onAdd,
    this.originalPrice,
    this.discountPercent = 0,
  });

  final int price;

  /// The price before the dish discount; only shown when there is one.
  final int? originalPrice;
  final int discountPercent;

  final int quantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
      child: SafeArea(
        top: false,
        child: Row(
          children: <Widget>[
            QuantityStepper(
              quantity: quantity,
              onIncrement: onIncrement,
              onDecrement: onDecrement,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (discountPercent > 0 && originalPrice != null)
                    Padding(
                      padding: const EdgeInsets.only(left: 4, bottom: 4),
                      child: Row(
                        children: <Widget>[
                          Text(
                            formatEgp(originalPrice! * quantity),
                            style: AppTypography.caption.copyWith(
                              decoration: TextDecoration.lineThrough,
                              color: AppColors.textTertiary,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '$discountPercent% OFF',
                            style: AppTypography.captionStrong.copyWith(
                              fontSize: 11,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  PrimaryButton(
                    label: AppStrings.add,
                    trailingLabel:
                        '\u00b7 ${formatEgp(price * quantity)}',
                    height: 48,
                    onTap: onAdd,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
