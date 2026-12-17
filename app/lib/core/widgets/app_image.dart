import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// An image from the API (http url) or from the bundled assets.
///
/// Anything that does not load falls back to a neutral placeholder, never to
/// another shop's or another dish's photo.
class AppImage extends StatelessWidget {
  const AppImage({
    required this.asset,
    this.borderRadius,
    this.fit = BoxFit.cover,
    super.key,
  });

  final String asset;
  final BorderRadius? borderRadius;
  final BoxFit fit;

  bool get _isRemote =>
      asset.startsWith('http://') || asset.startsWith('https://');

  @override
  Widget build(BuildContext context) {
    if (asset.trim().isEmpty) {
      final BorderRadius? emptyRadius = borderRadius;
      const Widget placeholder = AppImagePlaceholder();
      return emptyRadius == null
          ? placeholder
          : ClipRRect(borderRadius: emptyRadius, child: placeholder);
    }
    final Widget image = _isRemote
        ? Image.network(
            asset,
            fit: fit,
            gaplessPlayback: true,
            filterQuality: FilterQuality.medium,
            errorBuilder: (_, _, _) => const AppImagePlaceholder(),
          )
        : Image.asset(
            asset,
            fit: fit,
            gaplessPlayback: true,
            filterQuality: FilterQuality.medium,
            errorBuilder: (_, _, _) => const AppImagePlaceholder(),
          );
    final BorderRadius? radius = borderRadius;
    if (radius == null) {
      return image;
    }
    return ClipRRect(borderRadius: radius, child: image);
  }
}

/// What shows when an image is missing: a neutral tile with a dish mark.
class AppImagePlaceholder extends StatelessWidget {
  const AppImagePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppColors.surfaceMuted,
      child: Center(
        child: Icon(
          Icons.restaurant_rounded,
          size: 28,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}
