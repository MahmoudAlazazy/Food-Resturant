import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Circular icon button used in headers, on hero images and inside cards.
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    required this.icon,
    required this.onTap,
    this.size = 40,
    this.iconSize = 18,
    this.background = AppColors.surface,
    this.iconColor = AppColors.textPrimary,
    this.borderColor,
    this.showBadge = false,
    super.key,
  });

  final IconData icon;
  final VoidCallback onTap;
  final double size;
  final double iconSize;
  final Color background;
  final Color iconColor;
  final Color? borderColor;
  final bool showBadge;

  @override
  Widget build(BuildContext context) {
    final Color? border = borderColor;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: background,
                shape: BoxShape.circle,
                border: border == null ? null : Border.all(color: border),
              ),
              child: Icon(icon, size: iconSize, color: iconColor),
            ),
            if (showBadge)
              Positioned(
                top: size * 0.14,
                right: size * 0.16,
                child: Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
