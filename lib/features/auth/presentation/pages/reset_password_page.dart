import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/validators/auth_validators.dart';
import '../state/auth_error_messages.dart';
import '../state/auth_providers.dart';
import '../widgets/auth_form_scaffold.dart';
import '../widgets/auth_submit_button.dart';
import '../widgets/auth_text_field.dart';
import 'auth_success_page.dart';

/// Arguments of the reset step: the email and the code that was verified.
class ResetPasswordArgs {
  const ResetPasswordArgs({required this.email, required this.code});

  final String email;
  final String code;
}

/// Step three: choose the new password.
class ResetPasswordPage extends ConsumerStatefulWidget {
  const ResetPasswordPage({required this.args, super.key});

  final ResetPasswordArgs args;

  @override
  ConsumerState<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends ConsumerState<ResetPasswordPage> {
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  FieldError? _passwordError;
  FieldError? _confirmError;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _passwordError = AuthValidators.password(_password.text);
      _confirmError = AuthValidators.confirmPassword(
        _confirm.text,
        _password.text,
      );
    });
    if (_passwordError != null || _confirmError != null) {
      return;
    }
    final bool changed = await ref
        .read(authControllerProvider.notifier)
        .resetPassword(
          email: widget.args.email,
          code: widget.args.code,
          password: _password.text,
        );
    if (!changed || !mounted) {
      return;
    }
    Navigator.of(context).pushReplacementNamed(
      AppRoutes.authSuccess,
      arguments: const AuthSuccessArgs(
        title: AppStrings.successTitle,
        body: AppStrings.successResetBody,
        ctaLabel: AppStrings.successGoToLogin,
        destination: AppRoutes.login,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AuthState auth = ref.watch(authControllerProvider);
    final String? failure = auth.error;
    return AuthFormScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(AppStrings.resetTitle, style: AppTypography.authTitle),
          const SizedBox(height: AppSpacing.xs),
          const Text(AppStrings.resetSubtitle, style: AppTypography.body),
          const SizedBox(height: AppSpacing.xl),
          AuthTextField(
            hint: AppStrings.passwordHint,
            icon: Icons.lock_outline,
            controller: _password,
            obscure: true,
            textInputAction: TextInputAction.next,
            errorText: _passwordError == null
                ? null
                : fieldErrorText(_passwordError!),
          ),
          const SizedBox(height: AppSpacing.md),
          AuthTextField(
            hint: AppStrings.confirmPasswordHint,
            icon: Icons.lock_outline,
            controller: _confirm,
            obscure: true,
            textInputAction: TextInputAction.done,
            errorText: _confirmError == null
                ? null
                : fieldErrorText(_confirmError!),
            onSubmitted: (_) => _submit(),
          ),
          if (failure != null) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            Text(failure, style: AppTypography.authError),
          ],
          const SizedBox(height: AppSpacing.xl),
          AuthSubmitButton(
            label: AppStrings.resetCta,
            busy: auth.busy,
            onTap: _submit,
          ),
        ],
      ),
    );
  }
}
