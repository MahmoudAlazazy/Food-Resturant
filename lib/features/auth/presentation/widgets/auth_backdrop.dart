import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';

/// How dark the photo is behind the auth content.
enum AuthScrim { soft, strong }

/// Full bleed photo with the dark scrim the auth screens sit on.
class AuthBackdrop extends StatelessWidget {
  const AuthBackdrop({
    required this.child,
    this.scrim = AuthScrim.soft,
    super.key,
  });

  final Widget child;
  final AuthScrim scrim;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: AppColors.authCard),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Image.asset(
            AppAssets.orderDeliveredBackground,
            fit: BoxFit.cover,
            alignment: const Alignment(0.1, -0.35),
          ),
          DecoratedBox(decoration: BoxDecoration(gradient: scrim.gradient)),
          child,
        ],
      ),
    );
  }
}

extension on AuthScrim {
  LinearGradient get gradient {
    return switch (this) {
      AuthScrim.soft => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: <double>[0, 0.34, 0.6, 1],
        colors: <Color>[
          Color(0x73000000),
          Color(0x4D101113),
          Color(0xB30B0D0C),
          AppColors.authCard,
        ],
      ),
      AuthScrim.strong => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: <double>[0, 0.3, 0.62, 1],
        colors: <Color>[
          Color(0x8C000000),
          Color(0xB30B0D0C),
          AppColors.authCard,
          AppColors.authCard,
        ],
      ),
    };
  }
}
