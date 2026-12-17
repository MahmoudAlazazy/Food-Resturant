import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/formatting/price_formatter.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../catalog/domain/entities/dish.dart';
import '../../../catalog/domain/entities/dishes_scope.dart';
import '../../../catalog/presentation/state/catalog_providers.dart';
import '../../../favorites/presentation/state/favorites_providers.dart';
import '../widgets/dishes_grid.dart';

/// The dish list behind a "See all": the title he tapped, the dishes it holds,
/// one page at a time.
class DishesListPage extends ConsumerStatefulWidget {
  const DishesListPage({required this.scope, super.key});

  final DishesScope scope;

  @override
  ConsumerState<DishesListPage> createState() => _DishesListPageState();
}

class _DishesListPageState extends ConsumerState<DishesListPage> {
  final ScrollController _controller = ScrollController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(dishesListProvider.notifier).open(widget.scope);
    });
  }

  @override
  void dispose() {
    _controller.removeListener(_onScroll);
    _controller.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_controller.hasClients) {
      return;
    }
    final double remaining =
        _controller.position.maxScrollExtent - _controller.position.pixels;
    if (remaining < 400) {
      ref.read(dishesListProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final DishesListState state = ref.watch(dishesListProvider);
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
                  AppBackButton(onTap: () => Navigator.of(context).pop()),
                  Expanded(
                    child: Text(
                      widget.scope.title,
                      textAlign: TextAlign.center,
                      style: AppTypography.screenTitle,
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Expanded(
              child: DishesGrid(
                state: state,
                controller: _controller,
                onRetry: () =>
                    ref.read(dishesListProvider.notifier).open(widget.scope),
                onDishTap: (Dish dish) => Navigator.of(context).pushNamed(
                  AppRoutes.product,
                  arguments: dish.id,
                ),
                onFavoriteTap: (Dish dish) => ref
                    .read(favoritesProvider.notifier)
                    .toggleDish(
                      dishId: dish.id,
                      name: dish.name,
                      image: dish.image,
                      rating: dish.rating,
                      reviewCount: dish.reviewCount ?? 0,
                      priceLabel: 'From ${formatEgp(dish.priceEgp)}',
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
