import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_logo.dart';

/// Logo, optional top bar and the headline that sits over the photo.
class AuthHeaderBlock extends StatelessWidget {
  const AuthHeaderBlock({
    this.headline,
    this.showUnderline = false,
    this.topBar,
    this.topPadding = 10,
    super.key,
  });

  final String? headline;
  final bool showUnderline;
  final Widget? topBar;
  final double topPadding;

  @override
  Widget build(BuildContext context) {
    final Widget? bar = topBar;
    final String? title = headline;
    return Padding(
      padding: EdgeInsets.fromLTRB(21, topPadding, 21, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (bar != null) ...<Widget>[
            bar,
            const SizedBox(height: AppSpacing.xxl),
          ],
          const AppLogo(iconSize: 44, textSize: 26),
          if (title != null) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            Text(title, style: AppTypography.authPhotoTitle),
            if (showUnderline) ...<Widget>[
              const SizedBox(height: AppSpacing.xs),
              Container(
                width: 58,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
