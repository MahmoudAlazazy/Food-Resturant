import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_image.dart';

/// Restaurant cover image with the back button over it.
class RestaurantHero extends StatelessWidget {
  const RestaurantHero({required this.image, super.key});

  final String image;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 329,
      child: Stack(
        children: <Widget>[
          Positioned.fill(child: AppImage(asset: image)),
          Positioned(
            top: 44,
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
        ],
      ),
    );
  }
}
