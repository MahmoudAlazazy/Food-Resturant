import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/validators/auth_validators.dart';
import '../state/auth_error_messages.dart';
import '../state/auth_providers.dart';
import '../state/pending_auth_flow.dart';
import '../widgets/auth_footer_link.dart';
import '../widgets/auth_form_scaffold.dart';
import '../widgets/auth_submit_button.dart';
import '../widgets/auth_text_field.dart';

/// Step one of the password recovery: collect the account email.
class ForgotPasswordPage extends ConsumerStatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  ConsumerState<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends ConsumerState<ForgotPasswordPage> {
  final TextEditingController _email = TextEditingController();
  FieldError? _emailError;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _emailError = AuthValidators.email(_email.text));
    if (_emailError != null) {
      return;
    }
    final String email = _email.text.trim();
    final bool sent = await ref
        .read(authControllerProvider.notifier)
        .requestResetCode(email: email);
    if (!sent || !mounted) {
      return;
    }
    ref.read(pendingEmailProvider.notifier).set(email);
    Navigator.of(context).pushNamed(AppRoutes.verifyCode, arguments: email);
  }

  @override
  Widget build(BuildContext context) {
    final AuthState auth = ref.watch(authControllerProvider);
    final String? failure = auth.error;
    return AuthFormScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(AppStrings.forgotTitle, style: AppTypography.authTitle),
          const SizedBox(height: AppSpacing.xs),
          const Text(AppStrings.forgotSubtitle, style: AppTypography.body),
          const SizedBox(height: AppSpacing.xl),
          AuthTextField(
            hint: AppStrings.emailHint,
            icon: Icons.mail_outline,
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            errorText: _emailError == null
                ? null
                : fieldErrorText(_emailError!),
            onSubmitted: (_) => _submit(),
          ),
          if (failure != null) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            Text(failure, style: AppTypography.authError),
          ],
          const SizedBox(height: AppSpacing.xl),
          AuthSubmitButton(
            label: AppStrings.sendCode,
            busy: auth.busy,
            onTap: _submit,
          ),
          const SizedBox(height: AppSpacing.xl),
          AuthFooterLink(
            question: '',
            action: AppStrings.backToLogin,
            onTap: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
