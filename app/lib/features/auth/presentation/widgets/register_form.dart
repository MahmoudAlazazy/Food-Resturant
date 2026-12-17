import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/validators/auth_validators.dart';
import '../pages/auth_success_page.dart';
import '../state/auth_error_messages.dart';
import '../state/auth_providers.dart';
import 'auth_check_row.dart';
import 'auth_footer_link.dart';
import 'auth_submit_button.dart';
import 'auth_text_field.dart';

/// The create account fields and their actions.
class RegisterForm extends ConsumerStatefulWidget {
  const RegisterForm({super.key});

  @override
  ConsumerState<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends ConsumerState<RegisterForm> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  FieldError? _nameError;
  FieldError? _emailError;
  FieldError? _phoneError;
  FieldError? _passwordError;
  FieldError? _confirmError;
  bool _agreed = true;
  bool _termsError = false;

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
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _nameError = AuthValidators.name(_name.text);
      _emailError = AuthValidators.email(_email.text);
      _phoneError = AuthValidators.optionalPhone(_phone.text);
      _passwordError = AuthValidators.password(_password.text);
      _confirmError = AuthValidators.confirmPassword(
        _confirm.text,
        _password.text,
      );
      _termsError = !_agreed;
    });
    final bool invalid =
        _nameError != null ||
        _emailError != null ||
        _phoneError != null ||
        _passwordError != null ||
        _confirmError != null ||
        _termsError;
    if (invalid) {
      return;
    }
    final bool created = await ref
        .read(authControllerProvider.notifier)
        .register(
          name: _name.text.trim(),
          email: _email.text.trim(),
          phone: _phone.text.trim(),
          password: _password.text,
        );
    if (!created || !mounted) {
      return;
    }
    Navigator.of(context).pushNamed(
      AppRoutes.authSuccess,
      arguments: const AuthSuccessArgs(
        title: AppStrings.successTitle,
        body: AppStrings.successRegisterBody,
        ctaLabel: AppStrings.successContinue,
        destination: AppRoutes.main,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AuthState auth = ref.watch(authControllerProvider);
    final String? failure = auth.error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Text(AppStrings.registerTitle, style: AppTypography.authTitle),
        const SizedBox(height: AppSpacing.xs),
        const Text(AppStrings.registerSubtitle, style: AppTypography.body),
        const SizedBox(height: AppSpacing.lg),
        AuthTextField(
          hint: AppStrings.fullNameHint,
          icon: Icons.person_outline,
          controller: _name,
          textInputAction: TextInputAction.next,
          errorText: _nameError == null ? null : fieldErrorText(_nameError!),
        ),
        const SizedBox(height: AppSpacing.sm),
        AuthTextField(
          hint: AppStrings.emailHint,
          icon: Icons.mail_outline,
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          errorText: _emailError == null ? null : fieldErrorText(_emailError!),
        ),
        const SizedBox(height: AppSpacing.sm),
        AuthTextField(
          hint: AppStrings.phoneHint,
          icon: Icons.phone_outlined,
          controller: _phone,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.next,
          errorText: _phoneError == null ? null : fieldErrorText(_phoneError!),
        ),
        const SizedBox(height: AppSpacing.sm),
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
        const SizedBox(height: AppSpacing.sm),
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
        const SizedBox(height: AppSpacing.lg),
        AuthCheckRow(
          label: _AgreementText(),
          checked: _agreed,
          onToggle: () => setState(() {
            _agreed = !_agreed;
            _termsError = false;
          }),
        ),
        if (_termsError) ...<Widget>[
          const SizedBox(height: AppSpacing.xs),
          const Text(AppStrings.errorTerms, style: AppTypography.authError),
        ],
        if (failure != null) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          Text(failure, style: AppTypography.authError),
        ],
        const SizedBox(height: AppSpacing.lg),
        AuthSubmitButton(
          label: AppStrings.registerCta,
          busy: auth.busy,
          onTap: _submit,
        ),
        const SizedBox(height: AppSpacing.lg),
        AuthFooterLink(
          question: AppStrings.haveAccount,
          action: AppStrings.loginLink,
          onTap: () => Navigator.of(context).maybePop(),
        ),
      ],
    );
  }
}

class _AgreementText extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final TextStyle base = AppTypography.body.copyWith(
      fontSize: 13,
      height: 1.45,
      color: AppColors.textPrimary,
    );
    return Text.rich(
      TextSpan(
        style: base,
        children: <InlineSpan>[
          const TextSpan(text: AppStrings.agreePrefix),
          TextSpan(
            text: AppStrings.terms,
            style: AppTypography.authLink.copyWith(
              decoration: TextDecoration.underline,
              decorationColor: AppColors.primary,
            ),
          ),
          const TextSpan(text: AppStrings.agreeMiddle),
          TextSpan(
            text: AppStrings.privacy,
            style: AppTypography.authLink.copyWith(
              decoration: TextDecoration.underline,
              decorationColor: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
