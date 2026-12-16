import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_logo.dart';
import '../../../auth/presentation/state/auth_providers.dart';
import '../../../onboarding/data/onboarding_storage.dart';

/// Brand screen shown while the app boots. It also decides the first screen:
/// the intro carousel on a first launch, the app for a saved session, and the
/// sign in screen for everyone else.
class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  static const Duration _hold = Duration(milliseconds: 1500);

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(_hold, _decide);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _decide() async {
    final bool seen = await OnboardingStorage.seen();
    // The saved session is read asynchronously; wait for it so a reload with a
    // session lands in the app instead of the sign in screen.
    await ref
        .read(authControllerProvider.notifier)
        .ready
        .timeout(const Duration(seconds: 3), onTimeout: () {});
    final bool signedIn = ref.read(authControllerProvider).isSignedIn;
    if (!mounted) {
      return;
    }
    final String next = !seen
        ? AppRoutes.onboarding
        : signedIn
        ? AppRoutes.main
        : AppRoutes.login;
    Navigator.of(context).pushNamedAndRemoveUntil(
      next,
      (Route<dynamic> route) => false,
    );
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
