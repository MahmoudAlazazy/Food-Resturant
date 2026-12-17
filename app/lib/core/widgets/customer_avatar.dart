import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../../features/auth/presentation/state/auth_providers.dart';
import '../../features/profile/presentation/state/profile_providers.dart';

/// The customer's avatar: the first letter of their name on a plain circle.
///
/// The app has no photographs of its customers, and a stock face next to a real
/// person's name reads as that person. A letter cannot be mistaken for anyone.
class CustomerAvatar extends ConsumerWidget {
  const CustomerAvatar({this.size = 44, this.name, super.key});

  final double size;

  /// The name to take the letter from. Omitted, it comes from the account.
  final String? name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String shown =
        name ??
        ref.watch(profileProvider).value?.name ??
        ref.watch(sessionUserProvider)?.name ??
        '';
    final String letter = _initial(shown);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.surfaceMuted,
        border: Border.all(color: AppColors.divider),
      ),
      child: letter.isEmpty
          ? Icon(
              Icons.person_outline_rounded,
              size: size * 0.5,
              color: AppColors.textSecondary,
            )
          : Text(
              letter,
              style: AppTypography.screenTitle.copyWith(
                fontSize: size * 0.42,
                color: AppColors.textPrimary,
              ),
            ),
    );
  }

  static String _initial(String name) {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) {
      return '';
    }
    return trimmed.characters.first.toUpperCase();
  }
}
