import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../profile/domain/entities/profile_entry.dart';

/// One row of the profile menu.
class ProfileMenuTile extends StatelessWidget {
  const ProfileMenuTile({
    required this.entry,
    required this.onTap,
    this.showDivider = true,
    this.trailingCount,
    super.key,
  });

  final ProfileEntry entry;
  final VoidCallback onTap;
  final bool showDivider;
  final int? trailingCount;

  static const Map<ProfileEntryIcon, IconData> _icons =
      <ProfileEntryIcon, IconData>{
    ProfileEntryIcon.orders: Icons.receipt_long_outlined,
    ProfileEntryIcon.addresses: Icons.location_on_outlined,
    ProfileEntryIcon.payment: Icons.credit_card,
    ProfileEntryIcon.offers: Icons.sell_outlined,
    ProfileEntryIcon.help: Icons.help_outline,
    ProfileEntryIcon.favorites: Icons.favorite_border,
    ProfileEntryIcon.cart: Icons.shopping_cart_outlined,
    ProfileEntryIcon.logOut: Icons.logout,
  };

  @override
  Widget build(BuildContext context) {
    final int? count = trailingCount;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          border: showDivider
              ? const Border(bottom: BorderSide(color: AppColors.divider))
              : null,
        ),
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        child: Row(
          children: <Widget>[
            Icon(
              _icons[entry.icon],
              size: 22,
              color: AppColors.textPrimary,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                entry.label,
                style: AppTypography.listTitle.copyWith(fontSize: 16),
              ),
            ),
            if (count != null) ...<Widget>[
              Container(
                constraints: const BoxConstraints(minWidth: 26),
                height: 26,
                padding: const EdgeInsets.symmetric(horizontal: 7),
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: AppRadii.pillRadius,
                ),
                alignment: Alignment.center,
                child: Text(
                  '$count',
                  style: AppTypography.captionStrong.copyWith(
                    fontSize: 13,
                    color: AppColors.black,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
            ],
            const Icon(
              Icons.chevron_right,
              size: 22,
              color: AppColors.textPrimary,
            ),
          ],
        ),
      ),
    );
  }
}
