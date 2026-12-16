import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import 'auth_backdrop.dart';
import 'auth_header_block.dart';
import 'auth_top_bar.dart';

/// Shared frame for the auth screens that are a form over the photo.
class AuthFormScaffold extends StatelessWidget {
  const AuthFormScaffold({
    required this.child,
    this.showTopBar = true,
    this.showBell = true,
    super.key,
  });

  final Widget child;
  final bool showTopBar;
  final bool showBell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.authCard,
      body: AuthBackdrop(
        scrim: AuthScrim.strong,
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                AuthHeaderBlock(
                  topBar: showTopBar
                      ? AuthTopBar(
                          onBack: () => Navigator.of(context).maybePop(),
                          showBell: showBell,
                        )
                      : null,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(21, 22, 21, 0),
                  child: child,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
