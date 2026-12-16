import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../widgets/auth_backdrop.dart';
import '../widgets/auth_header_block.dart';
import '../widgets/auth_sheet.dart';
import '../widgets/login_form.dart';

/// Sign in screen: photo header with the form on the rounded sheet.
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final double headerHeight = MediaQuery.sizeOf(context).height * 0.4;
    return Scaffold(
      backgroundColor: AppColors.authCard,
      body: AuthBackdrop(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SizedBox(
              height: headerHeight,
              child: const SafeArea(
                bottom: false,
                child: AuthHeaderBlock(
                  headline: AppStrings.authHeadline,
                  showUnderline: true,
                  topPadding: 46,
                ),
              ),
            ),
            const Expanded(
              child: AuthSheet(
                child: SingleChildScrollView(child: LoginForm()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
