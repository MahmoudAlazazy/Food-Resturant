import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// One short line at the bottom of the screen saying what just happened.
void showAppNotice(BuildContext context, String message) {
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(message, style: AppTypography.body),
      backgroundColor: AppColors.surfaceMuted,
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.all(AppSpacing.screenHorizontal),
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.tile),
      duration: const Duration(seconds: 3),
    ),
  );
}
