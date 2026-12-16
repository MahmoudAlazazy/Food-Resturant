import 'dart:async';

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
import '../widgets/auth_code_field.dart';
import '../widgets/auth_form_scaffold.dart';
import '../widgets/auth_submit_button.dart';
import 'reset_password_page.dart';

/// Step two: the six digit code that was sent to the account email.
class VerifyCodePage extends ConsumerStatefulWidget {
  const VerifyCodePage({required this.email, super.key});

  final String email;

  @override
  ConsumerState<VerifyCodePage> createState() => _VerifyCodePageState();
}

class _VerifyCodePageState extends ConsumerState<VerifyCodePage> {
  static const int _resendSeconds = 30;

  final TextEditingController _code = TextEditingController();
  FieldError? _codeError;
  int _remaining = _resendSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    super.dispose();
  }

  void _startCountdown() {
    _timer?.cancel();
    _remaining = _resendSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (!mounted) {
        return;
      }
      setState(() => _remaining--);
      if (_remaining <= 0) {
        timer.cancel();
      }
    });
  }

  Future<void> _resend() async {
    if (_remaining > 0) {
      return;
    }
    await ref
        .read(authControllerProvider.notifier)
        .requestResetCode(email: widget.email);
    if (!mounted) {
      return;
    }
    _startCountdown();
  }

  Future<void> _submit() async {
    setState(() => _codeError = AuthValidators.code(_code.text));
    if (_codeError != null) {
      return;
    }
    final bool verified = await ref
        .read(authControllerProvider.notifier)
        .verifyCode(email: widget.email, code: _code.text.trim());
    if (!verified || !mounted) {
      return;
    }
    Navigator.of(context).pushNamed(
      AppRoutes.resetPassword,
      arguments: ResetPasswordArgs(email: widget.email, code: _code.text.trim()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AuthState auth = ref.watch(authControllerProvider);
    final String? failure = auth.error;
    final bool counting = _remaining > 0;
    return AuthFormScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(AppStrings.verifyTitle, style: AppTypography.authTitle),
          const SizedBox(height: AppSpacing.xs),
          Text.rich(
            TextSpan(
              style: AppTypography.body,
              children: <InlineSpan>[
                const TextSpan(text: AppStrings.verifySubtitle),
                TextSpan(
                  text: widget.email,
                  style: AppTypography.bodyStrong.copyWith(fontSize: 14),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          AuthCodeField(controller: _code, hasError: _codeError != null),
          if (_codeError != null) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            Text(fieldErrorText(_codeError!), style: AppTypography.authError),
          ],
          if (failure != null) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            Text(failure, style: AppTypography.authError),
          ],
          const SizedBox(height: AppSpacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(
                counting
                    ? '${AppStrings.resendIn}00:${_remaining.toString().padLeft(2, '0')}'
                    : AppStrings.resendCode,
                style: AppTypography.body.copyWith(
                  color: counting
                      ? AppColors.textSecondary
                      : AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (!counting) ...<Widget>[
                const SizedBox(width: AppSpacing.sm),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _resend,
                  child: const Icon(
                    Icons.refresh,
                    size: 16,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          AuthSubmitButton(
            label: AppStrings.verifyCta,
            busy: auth.busy,
            onTap: _submit,
          ),
        ],
      ),
    );
  }
}
