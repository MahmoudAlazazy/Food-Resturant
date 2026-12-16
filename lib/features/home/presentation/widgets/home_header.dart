import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_image.dart';

/// Avatar and the delivery area, which opens the place picker.
class HomeHeader extends StatelessWidget {
  const HomeHeader({required this.place, required this.onTap, super.key});

  final String place;
  final VoidCallback onTap;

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
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(10),
            child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                AppStrings.deliverTo,
                style: AppTypography.caption.copyWith(fontSize: 11),
              ),
              const SizedBox(height: 3),
              Row(
                children: <Widget>[
                  const Icon(
                    Icons.location_on,
                    size: 15,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      place,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.listTitle,
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(
                    Icons.keyboard_arrow_down,
                    size: 18,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ],
          ),
          ),
        ),
      ],
    );
  }
}
