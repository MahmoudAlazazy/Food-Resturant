import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/validators/auth_validators.dart';

/// Six boxes driven by one hidden field so the keyboard stays native.
class AuthCodeField extends StatefulWidget {
  const AuthCodeField({
    required this.controller,
    this.hasError = false,
    super.key,
  });

  final TextEditingController controller;
  final bool hasError;

  @override
  State<AuthCodeField> createState() => _AuthCodeFieldState();
}

class _AuthCodeFieldState extends State<AuthCodeField> {
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChanged);
    _focus.dispose();
    super.dispose();
  }

  void _onChanged() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final String code = widget.controller.text;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _focus.requestFocus,
      child: Stack(
        children: <Widget>[
          Opacity(
            opacity: 0,
            child: TextField(
              controller: widget.controller,
              focusNode: _focus,
              autofocus: true,
              keyboardType: TextInputType.number,
              maxLength: AuthValidators.codeLength,
              decoration: const InputDecoration(counterText: ''),
            ),
          ),
          Row(
            children: <Widget>[
              for (int index = 0; index < AuthValidators.codeLength; index++)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(left: index == 0 ? 0 : AppSpacing.sm),
                    child: _CodeBox(
                      digit: index < code.length ? code[index] : '',
                      active: index == code.length,
                      hasError: widget.hasError,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CodeBox extends StatelessWidget {
  const _CodeBox({
    required this.digit,
    required this.active,
    required this.hasError,
  });

  final String digit;
  final bool active;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final Color border = hasError
        ? AppColors.danger
        : (active ? AppColors.primary : AppColors.authFieldBorder);
    return Container(
      height: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.authField,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: border),
      ),
      child: Text(
        digit,
        style: AppTypography.cardTitle.copyWith(fontSize: 20),
      ),
    );
  }
}
