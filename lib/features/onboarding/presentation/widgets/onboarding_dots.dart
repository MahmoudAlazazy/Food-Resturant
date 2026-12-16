import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

/// Page indicator of the intro carousel.
class OnboardingDots extends StatelessWidget {
  const OnboardingDots({required this.count, required this.index, super.key});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        for (int dot = 0; dot < count; dot++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: dot == index ? 22 : 7,
            height: 7,
            decoration: BoxDecoration(
              color: dot == index ? AppColors.primary : AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    );
  }
}
