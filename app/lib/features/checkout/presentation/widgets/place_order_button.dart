import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/primary_button.dart';

/// The place order action. While the checkout still misses its address or its
/// payment method the pill stays visibly inactive, and a tap says which one.
class PlaceOrderButton extends StatefulWidget {
  const PlaceOrderButton({
    required this.missing,
    required this.busy,
    required this.onPlace,
    super.key,
  });

  /// What still has to be chosen, or null when the order can go through.
  final String? missing;

  final bool busy;
  final VoidCallback onPlace;

  @override
  State<PlaceOrderButton> createState() => _PlaceOrderButtonState();
}

class _PlaceOrderButtonState extends State<PlaceOrderButton> {
  String? _said;

  @override
  void didUpdateWidget(PlaceOrderButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The shopper fixed it, so the reminder has nothing left to say.
    if (widget.missing == null) {
      _said = null;
    }
  }

  void _tap() {
    final String? missing = widget.missing;
    if (missing == null) {
      widget.onPlace();
      return;
    }
    setState(() => _said = missing);
  }

  @override
  Widget build(BuildContext context) {
    final String? said = _said;
    return Column(
      children: <Widget>[
        if (said != null) ...<Widget>[
          Text(said, style: AppTypography.authError),
          const SizedBox(height: AppSpacing.md),
        ],
        PrimaryButton(
          label: widget.busy ? AppStrings.placingOrder : AppStrings.placeOrder,
          height: 56,
          labelColor: AppColors.white,
          muted: widget.missing != null,
          onTap: widget.busy ? () {} : _tap,
        ),
      ],
    );
  }
}
