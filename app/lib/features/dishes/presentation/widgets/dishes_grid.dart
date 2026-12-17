import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../catalog/domain/entities/dish.dart';
import '../../../catalog/presentation/state/catalog_providers.dart';
import '../../../catalog/presentation/widgets/dish_photo_card.dart';
import '../../../favorites/presentation/state/favorites_providers.dart';

/// The dishes of the list as cards, with a loading row at the end.
class DishesGrid extends ConsumerWidget {
  const DishesGrid({
    required this.state,
    required this.controller,
    required this.onRetry,
    required this.onDishTap,
    required this.onFavoriteTap,
    super.key,
  });

  final DishesListState state;
  final ScrollController controller;
  final VoidCallback onRetry;
  final ValueChanged<Dish> onDishTap;
  final ValueChanged<Dish> onFavoriteTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (state.failed) {
      return _Message(text: 'Could not load these dishes.', onRetry: onRetry);
    }
    if (state.loading && state.items.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }
    if (state.items.isEmpty) {
      return const _Message(text: 'No dishes here yet.');
    }
    final Set<String> favorites = ref.watch(favoriteDishIdsProvider);
    return GridView.builder(
      controller: controller,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        0,
        AppSpacing.screenHorizontal,
        AppSpacing.xxl,
      ),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: AppSpacing.md,
        crossAxisSpacing: AppSpacing.md,
        childAspectRatio: 0.86,
      ),
      itemCount: state.items.length + (state.loading ? 1 : 0),
      itemBuilder: (BuildContext context, int index) {
        if (index >= state.items.length) {
          return const Center(
            child: SizedBox(
              height: 24,
              width: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary,
              ),
            ),
          );
        }
        final Dish dish = state.items[index];
        return DishPhotoCard(
          dish: dish,
          isFavorite: favorites.contains(dish.id),
          onTap: () => onDishTap(dish),
          onFavoriteTap: () => onFavoriteTap(dish),
        );
      },
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.onRetry});

  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            text,
            style: AppTypography.body.copyWith(color: AppColors.textSecondary),
          ),
          if (onRetry != null) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            TextButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ],
      ),
    );
  }
}
