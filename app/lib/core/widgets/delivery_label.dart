import 'package:material_ui/material_ui.dart';

import '../formatting/price_formatter.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Clock icon plus a delivery window such as 20-30 min.
class DeliveryLabel extends StatelessWidget {
  const DeliveryLabel({
    required this.minutes,
    required this.maxMinutes,
    this.textStyle,
    this.iconSize = 14,
    super.key,
  });

  final int minutes;
  final int maxMinutes;
  final TextStyle? textStyle;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(
          Icons.access_time,
          size: iconSize,
          color: AppColors.textSecondary,
        ),
        const SizedBox(width: 5),
        Text(
          formatDeliveryWindow(minutes, maxMinutes),
          style: textStyle ?? AppTypography.caption,
        ),
      ],
    );
  }
}
