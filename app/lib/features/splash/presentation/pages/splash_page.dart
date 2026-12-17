import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/routing/start_route.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/state/auth_providers.dart';
import '../../../onboarding/data/onboarding_storage.dart';

/// Brand screen shown while the app boots. It also decides the first screen:
/// the intro carousel on a first launch, the app for a saved session, and the
/// sign in screen for everyone else.
class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  /// The art the owner sent for this screen.
  static const String art = 'assets/images/splash_art.jpg';

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  static const Duration _hold = Duration(milliseconds: 1500);

  Timer? _timer;
  bool _artReady = false;

  @override
  void initState() {
    super.initState();
    // The image needs a mounted element to decode against.
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Waits for the art to be decoded before the hold starts, so the screen is
  /// never seen empty, and holds the same way whether the image is cached or
  /// not.
  Future<void> _start() async {
    await precacheImage(const AssetImage(SplashPage.art), context);
    if (!mounted) {
      return;
    }
    setState(() => _artReady = true);
    _timer = Timer(_hold, _decide);
  }

  Future<void> _decide() async {
    // A link that names a screen opens that screen. The first-run carousel and
    // the sign in screen are what the app shows when the URL asked for nothing
    // in particular, never a replacement for a screen somebody linked to.
    final String wanted = startRoute;
    if (wanted != AppRoutes.splash && wanted != AppRoutes.onboarding) {
      if (!mounted) {
        return;
      }
      Navigator.of(context).pushNamedAndRemoveUntil(
        wanted,
        (Route<dynamic> route) => false,
      );
      return;
    }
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
      body: AnimatedOpacity(
        opacity: _artReady ? 1 : 0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        child: const SplashArt(),
      ),
    );
  }
}

/// The splash art, edge to edge at every window shape.
///
/// The picture is portrait with the food along the bottom, so it fills the
/// screen (never a band) and is anchored to the bottom: a wide window keeps
/// the food and gives up the empty top of the art, a tall one gives up a
/// sliver of the sides. Nothing is ever stretched.
class SplashArt extends StatelessWidget {
  const SplashArt({super.key});

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.background,
        image: DecorationImage(
          image: AssetImage(SplashPage.art),
          fit: BoxFit.cover,
          alignment: Alignment.bottomCenter,
          filterQuality: FilterQuality.medium,
        ),
      ),
      child: SizedBox.expand(),
    );
  }
}
