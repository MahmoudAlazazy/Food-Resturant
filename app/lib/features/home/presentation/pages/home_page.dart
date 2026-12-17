import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/formatting/price_formatter.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/async_view.dart';
import '../../../../core/widgets/category_chip.dart';
import '../../../../core/widgets/circle_icon_button.dart';
import '../../../../core/widgets/search_field.dart';
import '../../../../core/widgets/secondary_button.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../catalog/domain/entities/category.dart';
import '../../../catalog/domain/entities/dish.dart';
import '../../../catalog/domain/entities/dishes_scope.dart';
import '../../../catalog/domain/entities/home_feed.dart';
import '../../../catalog/domain/entities/offer.dart';
import '../../../catalog/presentation/state/catalog_providers.dart';
import '../../../catalog/presentation/widgets/dish_photo_card.dart';
import '../../../favorites/presentation/state/favorites_providers.dart';
import '../../../locations/presentation/state/place_providers.dart';
import '../../../locations/presentation/widgets/place_picker_sheet.dart';
import '../widgets/home_header.dart';
import '../widgets/offer_carousel.dart';

/// Home tab: delivery address, search, exclusive offers, categories and the
/// popular dishes row.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // A short window (a laptop browser at half height, a split screen) cannot
    // hold the header, the search field and a full offers banner above the
    // floating nav, so the vertical rhythm tightens and the banner gives up
    // height. Normal phone heights are untouched.
    final bool compact = MediaQuery.sizeOf(context).height < 560;
    final double gapTop = compact ? 2 : 8;
    final double gapAfterHeader = compact ? 10 : 16;
    final double gapBeforeSection = compact ? 12 : 20;
    final double gapAfterSection = compact ? 8 : 12;
    final double gapBetweenSections = compact ? 14 : 22;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: AsyncView<HomeFeed>(
          value: ref.watch(homeFeedProvider),
          onRetry: () => ref.invalidate(homeFeedProvider),
          builder: (HomeFeed feed) => ListView(
            padding: EdgeInsets.only(
              top: gapTop,
              bottom: AppSizes.bottomNavClearance,
            ),
            children: <Widget>[
              Padding(
                padding: AppSpacing.screen,
                child: HomeHeader(
                  place: ref.watch(selectedPlaceProvider).label,
                  onTap: () => showPlacePicker(context, ref),
                ),
              ),
              SizedBox(height: gapAfterHeader),
              Padding(
                padding: AppSpacing.screen,
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: SearchField(
                        hint: AppStrings.searchDishRestaurant,
                        onTap: () =>
                            Navigator.of(context)
                                .pushNamed(AppRoutes.search),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    CircleIconButton(
                      icon: Icons.tune,
                      size: AppSizes.searchFieldHeight,
                      iconSize: 20,
                      background: AppColors.primary,
                      iconColor: AppColors.black,
                      onTap: () =>
                          Navigator.of(context)
                              .pushNamed(AppRoutes.search),
                    ),
                  ],
                ),
              ),
              if (feed.offers.isEmpty && feed.popularDishes.isEmpty)
                _EmptyArea(
                  place: ref.watch(selectedPlaceProvider).label,
                  onShowEverywhere: () =>
                      ref.read(selectedPlaceProvider.notifier).clear(),
                ),
              if (feed.offers.isNotEmpty) ...<Widget>[
                SizedBox(height: gapBeforeSection),
                Padding(
                  padding: AppSpacing.screen,
                  child: SectionHeader(
                    title: AppStrings.exclusiveOffers,
                    onSeeAll: () =>
                        Navigator.of(context).pushNamed(AppRoutes.offers),
                  ),
                ),
                SizedBox(height: gapAfterSection),
                OfferCarousel(
                  offers: feed.offers,
                  onOrderNow: (Offer offer) => Navigator.of(context).pushNamed(
                    offer.dishId == null
                        ? AppRoutes.restaurants
                        : AppRoutes.product,
                    arguments: offer.dishId,
                  ),
                ),
              ],
              SizedBox(height: gapBetweenSections),
              Padding(
                padding: AppSpacing.screen,
                child: SectionHeader(
                  title: AppStrings.categories,
                  onSeeAll: () =>
                      Navigator.of(context).pushNamed(AppRoutes.categories),
                ),
              ),
              SizedBox(height: gapAfterSection),
              _CategoryRow(categories: feed.categories),
              if (feed.popularDishes.isNotEmpty) ...<Widget>[
                SizedBox(height: gapBetweenSections),
                Padding(
                  padding: AppSpacing.screen,
                  child: SectionHeader(
                    title: AppStrings.popularDishes,
                    onSeeAll: () => Navigator.of(context).pushNamed(
                      AppRoutes.dishes,
                      arguments: const DishesScope(
                        title: AppStrings.popularDishes,
                        popular: true,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: gapAfterSection),
                _PopularDishRow(dishes: feed.popularDishes),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Shown when the picked area has no restaurants at all.
class _EmptyArea extends StatelessWidget {
  const _EmptyArea({required this.place, required this.onShowEverywhere});

  final String place;
  final VoidCallback onShowEverywhere;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
      child: Column(
        children: <Widget>[
          const Icon(
            Icons.storefront_outlined,
            size: 56,
            color: AppColors.textTertiary,
          ),
          const SizedBox(height: 16),
          Text(
            'No restaurants in $place yet',
            textAlign: TextAlign.center,
            style: AppTypography.sectionTitle,
          ),
          const SizedBox(height: 8),
          const Text(
            'We are still signing up restaurants here. Try another area or '
            'browse everything.',
            textAlign: TextAlign.center,
            style: AppTypography.caption,
          ),
          const SizedBox(height: 20),
          SecondaryButton(label: 'Show everywhere', onTap: onShowEverywhere),
        ],
      ),
    );
  }
}

class _CategoryRow extends ConsumerWidget {
  const _CategoryRow({required this.categories});

  final List<Category> categories;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String selected = ref.watch(selectedCategoryProvider);
    // Nothing selected yet: the first category is the one the row shows, so the
    // chips and the dishes under them agree from the first frame.
    if (selected.isEmpty && categories.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(selectedCategoryProvider.notifier).select(categories.first.id);
      });
    }
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenHorizontal,
        ),
        itemCount: categories.length,
        separatorBuilder: (BuildContext context, int index) =>
            const SizedBox(width: AppSpacing.sm),
        itemBuilder: (BuildContext context, int index) {
          final Category category = categories[index];
          return CategoryChip(
            category: category,
            selected: category.id == selected,
            onTap: () =>
                ref.read(selectedCategoryProvider.notifier).select(category.id),
          );
        },
      ),
    );
  }
}

class _PopularDishRow extends ConsumerWidget {
  const _PopularDishRow({required this.dishes});

  final List<Dish> dishes;

  static const double _cardWidth = 190;
  static const double _cardHeight = 212;
  static const double _cardGap = 11;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Set<String> favoriteDishIds = ref.watch(favoriteDishIdsProvider);
    // The chips above this row filter it: the selected category's dishes come
    // from the API, and the feed's popular dishes stand in until they arrive.
    final String categoryId = ref.watch(selectedCategoryProvider);
    final AsyncValue<List<Dish>> categoryDishes = categoryId.isEmpty
        ? const AsyncValue<List<Dish>>.data(<Dish>[])
        : ref.watch(categoryDishesProvider(categoryId));
    final List<Dish> categoryItems =
        categoryDishes.asData?.value ?? const <Dish>[];
    final List<Dish> shown = categoryItems.isEmpty ? dishes : categoryItems;
    return SizedBox(
      height: _cardHeight,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenHorizontal,
        ),
        itemCount: shown.length,
        separatorBuilder: (BuildContext context, int index) =>
            const SizedBox(width: _cardGap),
        itemBuilder: (BuildContext context, int index) {
          final Dish dish = shown[index];
          return SizedBox(
            width: _cardWidth,
            child: DishPhotoCard(
              dish: dish,
              isFavorite: favoriteDishIds.contains(dish.id),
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
              onTap: () =>
                  Navigator.of(context)
                      .pushNamed(AppRoutes.product, arguments: dish.id),
            ),
          );
        },
      ),
    );
  }
}
