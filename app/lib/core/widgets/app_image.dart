import 'package:material_ui/material_ui.dart';

/// Bundled image with optional rounded corners.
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

  @override
  Widget build(BuildContext context) {
    final Widget image = Image.asset(
      asset,
      fit: fit,
      gaplessPlayback: true,
      filterQuality: FilterQuality.medium,
    );
    final BorderRadius? radius = borderRadius;
    if (radius == null) {
      return image;
    }
    return ClipRRect(borderRadius: radius, child: image);
  }
}
