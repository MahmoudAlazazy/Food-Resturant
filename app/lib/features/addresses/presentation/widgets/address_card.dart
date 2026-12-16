import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/address.dart';
import 'address_icon.dart';
import 'default_badge.dart';

/// One saved address: the icon, the label and city, the street, the radio.
class AddressCard extends StatelessWidget {
  const AddressCard({
    required this.address,
    required this.selected,
    required this.onTap,
    this.showDefaultBadge = true,
    super.key,
  });

  final Address address;
  final bool selected;
  final VoidCallback onTap;
  final bool showDefaultBadge;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withValues(alpha: 0.10)
              : AppColors.surface,
          borderRadius: AppRadii.card,
          border: Border.all(
            color: selected ? AppColors.primary : Colors.transparent,
          ),
        ),
        child: Row(
          children: <Widget>[
            AddressIcon(label: address.kind),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Flexible(
                        child: Text(
                          address.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.listTitle,
                        ),
                      ),
                      if (showDefaultBadge && address.isDefault) ...<Widget>[
                        const SizedBox(width: AppSpacing.sm),
                        const DefaultBadge(),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    address.line,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              size: 22,
              color: selected ? AppColors.primary : AppColors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}
