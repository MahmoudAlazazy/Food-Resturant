import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/profile_entry.dart';
import 'profile_menu_tile.dart';

/// A card of profile rows, one divider between each pair.
class ProfileMenuCard extends StatelessWidget {
  const ProfileMenuCard({
    required this.entries,
    required this.trailingCount,
    required this.onTap,
    super.key,
  });

  final List<ProfileEntry> entries;
  final int? Function(ProfileEntry entry) trailingCount;
  final void Function(ProfileEntry entry) onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadii.card,
      ),
      child: Column(
        children: <Widget>[
          for (int index = 0; index < entries.length; index++)
            ProfileMenuTile(
              entry: entries[index],
              showDivider: index < entries.length - 1,
              trailingCount: trailingCount(entries[index]),
              onTap: () => onTap(entries[index]),
            ),
        ],
      ),
    );
  }
}
