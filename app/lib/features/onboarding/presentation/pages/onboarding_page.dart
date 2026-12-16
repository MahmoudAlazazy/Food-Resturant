import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/onboarding_storage.dart';
import '../onboarding_slides.dart';
import '../widgets/onboarding_slide.dart';

/// Intro carousel. The last page leads to sign in.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _goToLogin() async {
    await OnboardingStorage.markSeen();
    if (!mounted) {
      return;
    }
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.login,
      (Route<dynamic> route) => false,
    );
  }

  void _next() {
    if (_index >= onboardingSlides.length - 1) {
      _goToLogin();
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: PageView.builder(
        controller: _controller,
        itemCount: onboardingSlides.length,
        onPageChanged: (int index) => setState(() => _index = index),
        itemBuilder: (BuildContext context, int index) {
          final OnboardingSlideData slide = onboardingSlides[index];
          return OnboardingSlide(
            data: slide,
            dotIndex: _index,
            dotCount: onboardingSlides.length,
            onCta: _next,
            onSkip: slide.showsSignIn ? null : _goToLogin,
            onSignIn: _goToLogin,
          );
        },
      ),
    );
  }
}
