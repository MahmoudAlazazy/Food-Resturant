import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_logo.dart';

/// Brand screen shown while the app boots.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  static const Duration _hold = Duration(milliseconds: 1500);

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(_hold, _continueToOnboarding);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _continueToOnboarding() {
    if (!mounted) {
      return;
    }
    Navigator.of(context).pushReplacementNamed(AppRoutes.onboarding);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.1),
            radius: 0.9,
            colors: <Color>[Color(0x3312B96B), AppColors.background],
            stops: <double>[0, 0.55],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const AppLogo(iconSize: 62, textSize: 34),
              const SizedBox(height: 14),
              Text(
                AppStrings.authHeadline.replaceAll('\n', ' '),
                style: AppTypography.body,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
