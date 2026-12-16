import 'package:material_ui/material_ui.dart';

import '../constants/app_strings.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Section title with the green "See all" action on the right.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    required this.title,
    this.onSeeAll,
    super.key,
  });

  final String title;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(title, style: AppTypography.sectionTitle),
        ),
        if (onSeeAll != null)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onSeeAll,
            child: const Text(AppStrings.seeAll, style: AppTypography.seeAll),
          ),
      ],
    );
  }
}

/// Spacer that keeps the vertical rhythm between home and explore sections.
class SectionGap extends StatelessWidget {
  const SectionGap({this.height = AppSpacing.xxl, super.key});

  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(height: height);
}
