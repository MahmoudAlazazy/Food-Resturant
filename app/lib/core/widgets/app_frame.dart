import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Keeps the app at a phone width on wide screens so the layout never
/// stretches: the content is centred on a dark backdrop.
class AppFrame extends StatelessWidget {
  const AppFrame({required this.child, super.key});

  static const double maxWidth = 430;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.desktopBackdrop,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      ),
    );
  }
}
