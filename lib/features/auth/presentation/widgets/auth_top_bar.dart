import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/circle_icon_button.dart';

/// Round back button and the notification bell with its green dot.
class AuthTopBar extends StatelessWidget {
  const AuthTopBar({required this.onBack, this.showBell = true, super.key});

  final VoidCallback onBack;
  final bool showBell;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        CircleIconButton(
          icon: Icons.arrow_back_ios_new,
          onTap: onBack,
          size: 42,
          iconSize: 15,
          background: AppColors.surfaceMuted.withValues(alpha: 0.72),
        ),
        const Spacer(),
        if (showBell)
          CircleIconButton(
            icon: Icons.notifications_none,
            onTap: () {},
            size: 42,
            iconSize: 20,
            background: AppColors.surfaceMuted.withValues(alpha: 0.72),
            showBadge: true,
          ),
      ],
    );
  }
}
