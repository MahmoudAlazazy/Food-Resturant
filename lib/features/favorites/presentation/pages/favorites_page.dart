import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/empty_tab_view.dart';
import '../../../cart/presentation/state/cart_providers.dart';

/// Favorites tab. The reference design has no favorites screen, so the tab
/// reports how many dishes were hearted on the home screen.
class FavoritesPage extends ConsumerWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Set<String> favorites = ref.watch(favoritesProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: EmptyTabView(
        icon: Icons.favorite_border,
        title: favorites.isEmpty ? 'No favorites yet' : 'Saved dishes',
        message: favorites.isEmpty
            ? 'Tap the heart on a dish to keep it here.'
            : '${favorites.length} dish(es) saved from the home screen.',
      ),
    );
  }
}
