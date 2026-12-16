import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/validators/auth_validators.dart';
import '../state/auth_error_messages.dart';
import '../state/auth_providers.dart';
import 'auth_check_row.dart';
import 'auth_footer_link.dart';
import 'auth_inline_link.dart';
import 'auth_submit_button.dart';
import 'auth_text_field.dart';

/// The sign in fields and their actions.
class LoginForm extends ConsumerStatefulWidget {
  const LoginForm({super.key});

  @override
  ConsumerState<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends ConsumerState<LoginForm> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  FieldError? _emailError;
  FieldError? _passwordError;
  bool _remember = true;

  @override
  void initState() {
    super.initState();
    // A failure from another screen must not greet the shopper here.
    Future<void>.microtask(
      () => ref.read(authControllerProvider.notifier).clearError(),
    );
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _emailError = AuthValidators.email(_email.text);
      _passwordError = AuthValidators.password(_password.text);
    });
    if (_emailError != null || _passwordError != null) {
      return;
    }
    final bool signedIn = await ref
        .read(authControllerProvider.notifier)
        .signIn(email: _email.text.trim(), password: _password.text);
    if (!signedIn || !mounted) {
      return;
    }
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.main,
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AuthState auth = ref.watch(authControllerProvider);
    final String? failure = auth.error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Text(AppStrings.loginTitle, style: AppTypography.authTitle),
        const SizedBox(height: AppSpacing.xs),
        const Text(AppStrings.loginSubtitle, style: AppTypography.body),
        const SizedBox(height: AppSpacing.xl),
        AuthTextField(
          hint: AppStrings.emailHint,
          icon: Icons.mail_outline,
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          errorText: _emailError == null
              ? null
              : fieldErrorText(_emailError!),
        ),
        const SizedBox(height: AppSpacing.md),
        AuthTextField(
          hint: AppStrings.passwordHint,
          icon: Icons.lock_outline,
          controller: _password,
          obscure: true,
          textInputAction: TextInputAction.done,
          errorText: _passwordError == null
              ? null
              : fieldErrorText(_passwordError!),
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: AppSpacing.lg),
        AuthCheckRow(
          label: Text(
            AppStrings.rememberMe,
            style: AppTypography.body.copyWith(
              fontSize: 14,
              color: AppColors.textPrimary,
            ),
          ),
          checked: _remember,
          onToggle: () => setState(() => _remember = !_remember),
          trailing: AuthInlineLink(
            label: AppStrings.forgotPassword,
            fontSize: 13,
            underline: false,
            onTap: () =>
                Navigator.of(context).pushNamed(AppRoutes.forgotPassword),
          ),
        ),
        if (failure != null) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          Text(failure, style: AppTypography.authError),
        ],
        const SizedBox(height: AppSpacing.lg),
        AuthSubmitButton(
          label: AppStrings.loginCta,
          busy: auth.busy,
          onTap: _submit,
        ),
        const SizedBox(height: AppSpacing.xl),
        AuthFooterLink(
          question: AppStrings.noAccount,
          action: AppStrings.registerLink,
          onTap: () => Navigator.of(context).pushNamed(AppRoutes.register),
        ),
      ],
    );
  }
}
