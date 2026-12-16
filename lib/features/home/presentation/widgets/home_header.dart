import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_image.dart';
import '../../../../core/widgets/circle_icon_button.dart';

/// Avatar, delivery address and the notification bell.
class HomeHeader extends StatelessWidget {
  const HomeHeader({required this.onNotificationTap, super.key});

  final VoidCallback onNotificationTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        const ClipOval(
          child: SizedBox(
            width: 44,
            height: 44,
            child: AppImage(asset: AppAssets.avatar),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                AppStrings.deliverTo,
                style: AppTypography.caption.copyWith(fontSize: 11),
              ),
              const SizedBox(height: 3),
              const Row(
                children: <Widget>[
                  Icon(
                    Icons.location_on,
                    size: 15,
                    color: AppColors.primary,
                  ),
                  SizedBox(width: 4),
                  Text(
                    AppStrings.placeAudin,
                    style: AppTypography.listTitle,
                  ),
                  SizedBox(width: 2),
                  Icon(
                    Icons.keyboard_arrow_down,
                    size: 18,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ],
          ),
        ),
        CircleIconButton(
          icon: Icons.notifications_none,
          size: 44,
          iconSize: 22,
          showBadge: true,
          onTap: onNotificationTap,
        ),
      ],
    );
  }
}
