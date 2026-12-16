import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

/// Tilted photo card that overlaps the intro photo.
class OnboardingDishCard extends StatelessWidget {
  const OnboardingDishCard({
    required this.asset,
    required this.angle,
    super.key,
  });

  final String asset;
  final double angle;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: AppColors.surfaceMuted,
          borderRadius: BorderRadius.circular(18),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: Image.asset(
            asset,
            fit: BoxFit.cover,
            filterQuality: FilterQuality.medium,
          ),
        ),
      ),
    );
  }
}
