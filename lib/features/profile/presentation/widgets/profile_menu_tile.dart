import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../profile/domain/entities/profile_entry.dart';

/// One row of the profile menu.
class ProfileMenuTile extends StatelessWidget {
  const ProfileMenuTile({
    required this.entry,
    required this.onTap,
    this.showDivider = true,
    super.key,
  });

  final ProfileEntry entry;
  final VoidCallback onTap;
  final bool showDivider;

  static const Map<ProfileEntryIcon, IconData> _icons =
      <ProfileEntryIcon, IconData>{
    ProfileEntryIcon.orders: Icons.receipt_long_outlined,
    ProfileEntryIcon.addresses: Icons.location_on_outlined,
    ProfileEntryIcon.payment: Icons.credit_card,
    ProfileEntryIcon.offers: Icons.sell_outlined,
    ProfileEntryIcon.help: Icons.help_outline,
  };

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          border: showDivider
              ? const Border(bottom: BorderSide(color: AppColors.divider))
              : null,
        ),
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Row(
          children: <Widget>[
            Icon(
              _icons[entry.icon],
              size: 22,
              color: AppColors.textPrimary,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                entry.label,
                style: AppTypography.listTitle.copyWith(fontSize: 16),
              ),
            ),
            const Icon(
              Icons.chevron_right,
              size: 22,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
