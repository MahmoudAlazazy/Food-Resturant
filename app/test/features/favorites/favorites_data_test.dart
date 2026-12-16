import 'package:flutter_test/flutter_test.dart';
import 'package:madar_food/features/favorites/data/datasources/local_favorites_data.dart';
import 'package:madar_food/features/favorites/domain/entities/favorite_item.dart';

void main() {
  const List<FavoriteItem> items = LocalFavoritesData.items;

  test('no saved row shows an order number', () {
    for (final FavoriteItem item in items) {
      expect(
        item.subtitle.startsWith('Order #'),
        isFalse,
        reason: '${item.title} still shows "${item.subtitle}"',
      );
    }
  });

  test('a saved dish shows its price and a saved restaurant its place', () {
    for (final FavoriteItem item in items) {
      switch (item.kind) {
        case FavoriteKind.dish:
          expect(
            item.subtitle.endsWith('EGP'),
            isTrue,
            reason: '${item.title} shows "${item.subtitle}"',
          );
          expect(item.dishId, isNotNull, reason: '${item.title} cannot be opened');
        case FavoriteKind.restaurant:
          expect(item.subtitle, contains(','));
      }
    }
  });

  test('the two saved orders are dishes with the catalog price', () {
    final FavoriteItem chicken = items.firstWhere(
      (FavoriteItem item) => item.title == 'Grilled Chicken',
    );
    final FavoriteItem shawarma = items.firstWhere(
      (FavoriteItem item) => item.title == 'Chicken Shawarma',
    );

    expect(chicken.subtitle, '1,350 EGP');
    expect(chicken.dishId, 'grilled-chicken');
    expect(shawarma.subtitle, '820 EGP');
    expect(shawarma.dishId, 'chicken-shawarma');
  });
}
