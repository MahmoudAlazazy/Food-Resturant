import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import 'circle_icon_button.dart';

class AppBackButton extends StatelessWidget {
  const AppBackButton({
    required this.onTap,
    this.background = AppColors.surface,
    this.size = 40,
    super.key,
  });

  final VoidCallback onTap;
  final Color background;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CircleIconButton(
      icon: Icons.chevron_left,
      iconSize: size * 0.58,
      size: size,
      background: background,
      onTap: onTap,
    );
  }
}
