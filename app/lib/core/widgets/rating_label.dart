import 'package:material_ui/material_ui.dart';

import '../formatting/price_formatter.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Star rating, optionally with the review count in brackets.
class RatingLabel extends StatelessWidget {
  const RatingLabel({
    required this.rating,
    this.reviewCount,
    this.textStyle,
    this.iconSize = 14,
    this.showParens = true,
    super.key,
  });

  final double rating;
  final int? reviewCount;
  final TextStyle? textStyle;
  final double iconSize;
  final bool showParens;

  /// True when there is a rating worth printing: a score above zero, or a
  /// count of reviews behind it. The API sends 0 and 0 for a dish nobody has
  /// rated, and that must read as no rating at all, never as "0.0 (0)".
  static bool shows(double rating, int? reviewCount) =>
      rating > 0 || (reviewCount ?? 0) > 0;

  @override
  Widget build(BuildContext context) {
    final TextStyle style = textStyle ?? AppTypography.caption;
    final int? count = reviewCount;
    if (!shows(rating, count)) {
      return const SizedBox.shrink();
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(Icons.star_rounded, size: iconSize, color: AppColors.star),
        const SizedBox(width: 4),
        Text(
          rating.toStringAsFixed(1),
          style: style.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (count != null) ...<Widget>[
          const SizedBox(width: 4),
          Text(
            showParens ? '(${formatCompactCount(count)})' : formatCompactCount(count),
            style: style,
          ),
        ],
      ],
    );
  }
}
