import 'package:material_ui/material_ui.dart';

import '../widgets/auth_form_scaffold.dart';
import '../widgets/register_form.dart';

/// Create account screen: same photo treatment, form straight on the scrim.
class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const AuthFormScaffold(headerHeight: 190, child: RegisterForm());
  }
}
