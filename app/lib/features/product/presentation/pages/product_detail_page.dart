import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_confirm_dialog.dart';
import '../../../../core/widgets/app_notice.dart';
import '../../../../core/widgets/async_view.dart';
import '../../../cart/domain/cart_state.dart';
import '../../../cart/presentation/state/cart_providers.dart';
import '../../../catalog/domain/entities/dish_size.dart';
import '../../../catalog/domain/entities/product_detail.dart';
import '../../../catalog/presentation/state/catalog_providers.dart';
import '../../data/image_share.dart';
import '../widgets/product_body.dart';

/// Product screen: hero gallery, restaurant card, portion tiles and the add
/// to cart bar.
class ProductDetailPage extends ConsumerStatefulWidget {
  const ProductDetailPage({required this.dishId, super.key});

  final String dishId;

  @override
  ConsumerState<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends ConsumerState<ProductDetailPage> {
  final GlobalKey _shotKey = GlobalKey();
  int _sizeIndex = 0;
  int _quantity = 1;
  int _galleryIndex = 0;
  bool _sharing = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: RepaintBoundary(
        key: _shotKey,
        child: AsyncView<ProductDetail>(
          value: ref.watch(productDetailProvider(widget.dishId)),
          onRetry: () => ref.invalidate(productDetailProvider(widget.dishId)),
          builder: (ProductDetail detail) => ProductBody(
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
            onShare: () => _sharePicture(detail),
          ),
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

  /// Sends the product screen itself to the share sheet as a picture, and
  /// says which way it went: shared, or saved when the browser cannot share.
  Future<void> _sharePicture(ProductDetail detail) async {
    if (_sharing) {
      return;
    }
    setState(() => _sharing = true);
    try {
      final RenderObject? object = _shotKey.currentContext?.findRenderObject();
      if (object is! RenderRepaintBoundary) {
        return;
      }
      final ui.Image image = await object.toImage(pixelRatio: 2);
      final ByteData? data =
          await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (data == null) {
        _report(AppStrings.shareImageFailed);
        return;
      }
      final ImageShareOutcome outcome = await shareImageBytes(
        bytes: data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        fileName: 'madar-${detail.dish.id}.png',
        title: detail.dish.name,
      );
      _report(switch (outcome) {
        ImageShareOutcome.shared => AppStrings.shareImageShared,
        ImageShareOutcome.saved => AppStrings.shareImageSaved,
        ImageShareOutcome.dismissed => AppStrings.shareImageDismissed,
        ImageShareOutcome.unsupported => AppStrings.shareImageUnsupported,
      });
    } on Object {
      // A platform that cannot render or hand over the picture still has to
      // tell the shopper instead of doing nothing at all.
      _report(AppStrings.shareImageFailed);
    } finally {
      if (mounted) {
        setState(() => _sharing = false);
      }
    }
  }

  void _report(String message) {
    if (mounted) {
      showAppNotice(context, message);
    }
  }
}
