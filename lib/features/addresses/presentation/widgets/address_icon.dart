import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/address.dart';

/// The soft square that leads every address card, picked by the label.
class AddressIcon extends StatelessWidget {
  const AddressIcon({required this.label, this.size = 40, super.key});

  final AddressLabel label;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(_icon, size: size * 0.5, color: AppColors.primary),
    );
  }

  IconData get _icon {
    switch (label) {
      case AddressLabel.home:
        return Icons.home_rounded;
      case AddressLabel.work:
        return Icons.business_rounded;
      case AddressLabel.other:
        return Icons.location_on_rounded;
    }
  }
}
