import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Asks before an action that cannot be undone, on the same surface and with
/// the same type as the rest of the app.
Future<bool> showAppConfirmDialog(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
  required String cancelLabel,
}) async {
  final bool? answer = await showDialog<bool>(
    context: context,
    barrierColor: AppColors.overlay,
    builder: (BuildContext context) => Dialog(
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.card),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(title, style: AppTypography.sectionTitle),
            const SizedBox(height: AppSpacing.sm),
            Text(
              body,
              style: AppTypography.body.copyWith(height: 1.5),
            ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                _DialogAction(
                  label: cancelLabel,
                  color: AppColors.textSecondary,
                  onTap: () => Navigator.of(context).pop(false),
                ),
                const SizedBox(width: AppSpacing.lg),
                _DialogAction(
                  label: confirmLabel,
                  color: AppColors.danger,
                  onTap: () => Navigator.of(context).pop(true),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  return answer ?? false;
}

class _DialogAction extends StatelessWidget {
  const _DialogAction({
    required this.label,
    required this.color,
    required this.onTap,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Text(
        label,
        style: AppTypography.button.copyWith(color: color),
      ),
    );
  }
}
