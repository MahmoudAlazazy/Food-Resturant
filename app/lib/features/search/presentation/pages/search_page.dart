import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/formatting/price_formatter.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/async_view.dart';
import '../../../../core/widgets/circle_icon_button.dart';
import '../../../catalog/domain/entities/dish.dart';
import '../../../catalog/domain/entities/restaurant.dart';
import '../../../catalog/presentation/widgets/dish_photo_card.dart';
import '../../../favorites/presentation/state/favorites_providers.dart';
import '../../../restaurants/presentation/widgets/restaurant_list_tile.dart';
import '../../domain/entities/search_results.dart';
import '../state/search_providers.dart';

/// Search screen: the field, then matching dishes and restaurants.
class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;

  static const Duration _settle = Duration(milliseconds: 300);

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(_settle, () {
      ref.read(searchQueryProvider.notifier).set(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
              child: Row(
                children: <Widget>[
                  CircleIconButton(
                    icon: Icons.arrow_back_ios_new,
                    iconSize: 16,
                    size: 44,
                    background: AppColors.surfaceMuted,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _SearchInput(
                      controller: _controller,
                      onChanged: _onChanged,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Expanded(
              child: AsyncView<SearchResults>(
                value: ref.watch(searchResultsProvider),
                onRetry: () => ref.invalidate(searchResultsProvider),
                builder: (SearchResults results) =>
                    _Results(results: results),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchInput extends StatelessWidget {
  const _SearchInput({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSizes.searchFieldHeight,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: const BoxDecoration(
        color: AppColors.surfaceInput,
        borderRadius: AppRadii.pillRadius,
      ),
      child: Row(
        children: <Widget>[
          const Icon(Icons.search, size: 20, color: AppColors.textPrimary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              autofocus: true,
              textInputAction: TextInputAction.search,
              style: AppTypography.body,
              decoration: const InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: AppStrings.searchDishRestaurant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Results extends ConsumerWidget {
  const _Results({required this.results});

  final SearchResults results;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (results.query.isEmpty) {
      return const _Message(text: AppStrings.searchPrompt);
    }
    if (results.isEmpty) {
      return _Message(
        text: '${AppStrings.searchNoResults} "${results.query}"',
      );
    }
    final Set<String> favorites = ref.watch(favoriteDishIdsProvider);
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      children: <Widget>[
        if (results.dishes.isNotEmpty) ...<Widget>[
          const _Heading(text: AppStrings.dishes),
          SizedBox(
            height: 232,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: AppSpacing.screen,
              itemCount: results.dishes.length,
              separatorBuilder: (BuildContext context, int index) =>
                  const SizedBox(width: AppSpacing.sm),
              itemBuilder: (BuildContext context, int index) {
                final Dish dish = results.dishes[index];
                return SizedBox(
                  width: 190,
                  child: DishPhotoCard(
                    dish: dish,
                    isFavorite: favorites.contains(dish.id),
                    onFavoriteTap: () => ref
                        .read(favoritesProvider.notifier)
                        .toggleDish(
                          dishId: dish.id,
                          name: dish.name,
                          image: dish.image,
                          rating: dish.rating,
                          reviewCount: dish.reviewCount ?? 0,
                          priceLabel: 'From ${formatEgp(dish.priceEgp)}',
                        ),
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRoutes.product,
                      arguments: dish.id,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
        if (results.restaurants.isNotEmpty) ...<Widget>[
          const _Heading(text: AppStrings.restaurants),
          for (final Restaurant restaurant in results.restaurants)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                0,
                AppSpacing.screenHorizontal,
                AppSpacing.lg,
              ),
              child: RestaurantListTile(
                restaurant: restaurant,
                onTap: () => Navigator.of(context).pushNamed(
                  AppRoutes.restaurant,
                  arguments: restaurant.id,
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        AppSpacing.lg,
        AppSpacing.screenHorizontal,
        AppSpacing.md,
      ),
      child: Text(text, style: AppTypography.sectionTitle),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpacing.screen,
      child: Text(
        text,
        style: AppTypography.body.copyWith(color: AppColors.textSecondary),
      ),
    );
  }
}
