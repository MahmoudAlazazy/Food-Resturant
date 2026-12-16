import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import 'auth_backdrop.dart';
import 'auth_header_block.dart';
import 'auth_sheet.dart';
import 'auth_top_bar.dart';

/// Shared frame for the auth screens that are a form over the photo.
class AuthFormScaffold extends StatelessWidget {
  const AuthFormScaffold({
    required this.child,
    this.showTopBar = true,
    this.showBell = true,
    this.onSheet = true,
    this.headerHeight = 236,
    super.key,
  });

  final Widget child;
  final bool showTopBar;
  final bool showBell;
  final bool onSheet;
  final double headerHeight;

  @override
  Widget build(BuildContext context) {
    final Widget header = AuthHeaderBlock(
      topBar: showTopBar
          ? AuthTopBar(
              onBack: () => Navigator.of(context).maybePop(),
              showBell: showBell,
            )
          : null,
    );
    return Scaffold(
      backgroundColor: AppColors.authCard,
      body: AuthBackdrop(
        scrim: onSheet ? AuthScrim.soft : AuthScrim.strong,
        child: onSheet ? _sheetLayout(header) : _photoLayout(header),
      ),
    );
  }

  Widget _sheetLayout(Widget header) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SizedBox(
          height: headerHeight,
          child: SafeArea(bottom: false, child: header),
        ),
        Expanded(
          child: AuthSheet(
            child: SingleChildScrollView(child: child),
          ),
        ),
      ],
    );
  }

  Widget _photoLayout(Widget header) {
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            header,
            Padding(
              padding: const EdgeInsets.fromLTRB(21, 22, 21, 0),
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}
