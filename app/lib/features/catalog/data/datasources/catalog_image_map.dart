import '../../../../core/constants/app_assets.dart';

/// The API carries image urls; the app ships its own photos, so every id is
/// mapped to the bundled asset of the same subject.
abstract final class CatalogImageMap {
  static const Map<String, String> _dishes = <String, String>{
    'margherita': AppAssets.dishMargherita,
    'mushroom-pizza': AppAssets.menuMushroomPizza,
    'pizza-31-special': AppAssets.orderPizza,
    'grilled-chicken': AppAssets.dishGrilledChicken,
    'mixed-grill': AppAssets.specialSteak,
    'chicken-shawarma': AppAssets.orderShawarma,
    'beef-shawarma': AppAssets.orderShawarma,
    'couscous': AppAssets.specialCouscous,
    'chakhchoukha': AppAssets.specialCouscous,
    'carbonara': AppAssets.specialPasta,
    'arrabbiata': AppAssets.specialPasta,
    'caesar-salad': AppAssets.specialSalmon,
    'greek-salad': AppAssets.specialSalmon,
    'patio-burger': AppAssets.comboBurger,
    'patio-pasta': AppAssets.specialPasta,
    'noodles-bowl': AppAssets.specialPasta,
    'garlic-bread': AppAssets.menuGarlicBread,
    'tikka-pizza': AppAssets.menuMushroomPizza,
  };

  static const Map<String, String> _restaurants = <String, String>{
    'pizza-31': AppAssets.nearbyPizza31,
    'maison-grill': AppAssets.nearbyMaisonGrill,
    'kasbah-kitchen': AppAssets.nearbyKasbah,
    'dar-pasta': AppAssets.nearbyDarPasta,
    'le-patio': AppAssets.popularLePatio,
    'shawarma-house': AppAssets.orderShawarma,
    'salad-bar': AppAssets.specialSalmon,
    'noodle-corner': AppAssets.specialPasta,
  };

  /// The photo the reference design uses for a row the API shipped without
  /// one, or an empty string when we have no photo for that id at all.
  ///
  /// An unknown id must never borrow another dish's or another shop's photo:
  /// a merchant's imported menu arrives with ids we have never seen, and a
  /// pizza standing in for a lemon juice is worse than an honest placeholder.
  static String dish(String id) => _dishes[id] ?? '';

  static String restaurant(String id) => _restaurants[id] ?? '';
}
