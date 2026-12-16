import 'package:material_ui/material_ui.dart';

import '../constants/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'cloche_icon.dart';

/// Green cloche plus the two-line Madar Food wordmark.
class AppLogo extends StatelessWidget {
  const AppLogo({this.iconSize = 30, this.textSize = 17, super.key});

  final double iconSize;
  final double textSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ClocheIcon(color: AppColors.primary, size: iconSize, strokeWidth: 2.2),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              AppStrings.appNameFirstLine,
              style: AppTypography.bodyStrong.copyWith(
                fontSize: textSize,
                height: 1.05,
              ),
            ),
            Text(
              AppStrings.appNameSecondLine,
              style: AppTypography.bodyStrong.copyWith(
                fontSize: textSize,
                height: 1.05,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
