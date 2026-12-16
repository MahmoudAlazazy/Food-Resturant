import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_image.dart';
import '../../../../core/widgets/async_view.dart';
import '../../../../core/widgets/circle_icon_button.dart';
import '../../../profile/domain/entities/profile_entry.dart';
import '../../../profile/domain/entities/user_profile.dart';
import '../state/profile_providers.dart';
import '../widgets/profile_menu_tile.dart';

/// Profile tab: the user card and the five menu rows.
class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: AsyncView<UserProfile>(
          value: ref.watch(profileProvider),
          builder: (UserProfile profile) => ListView(
            padding: const EdgeInsets.only(top: 12, bottom: 24),
            children: <Widget>[
              Padding(
                padding: AppSpacing.screen,
                child: Row(
                  children: <Widget>[
                    const Text(
                      AppStrings.profile,
                      style: AppTypography.screenTitle,
                    ),
                    const Spacer(),
                    CircleIconButton(
                      icon: Icons.settings_outlined,
                      size: 40,
                      onTap: () {},
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Padding(
                padding: AppSpacing.screen,
                child: Row(
                  children: <Widget>[
                    ClipOval(
                      child: SizedBox(
                        width: 108,
                        height: 108,
                        child: AppImage(asset: profile.avatar),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            profile.name,
                            style: AppTypography.screenTitle.copyWith(
                              fontSize: 22,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: <Widget>[
                              const Icon(
                                Icons.location_on,
                                size: 15,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                profile.city,
                                style: AppTypography.body,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right,
                      size: 24,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Padding(
                padding: AppSpacing.screen,
                child: Column(
                  children: <Widget>[
                    for (int index = 0;
                        index < profile.entries.length;
                        index++)
                      ProfileMenuTile(
                        entry: profile.entries[index],
                        showDivider: index < profile.entries.length - 1,
                        onTap: () =>
                            _onEntryTap(context, profile.entries[index]),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onEntryTap(BuildContext context, ProfileEntry entry) {
    if (entry.icon == ProfileEntryIcon.orders) {
      Navigator.of(context).pushNamed(AppRoutes.orders);
    }
  }
}
