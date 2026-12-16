import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_strings.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/dish.dart';
import '../../domain/entities/dish_size.dart';
import '../../domain/entities/explore_feed.dart';
import '../../domain/entities/home_feed.dart';
import '../../domain/entities/offer.dart';
import '../../domain/entities/product_detail.dart';
import '../../domain/entities/restaurant.dart';
import '../../domain/entities/restaurant_detail.dart';

/// Content of the reference design, held locally until an API exists.
abstract final class LocalCatalogData {
  static const List<Offer> offers = <Offer>[
    Offer(
      id: 'offer-pizza',
      title: '20% off\npizza',
      subtitle: 'On all pizzas\nthis week',
      ctaLabel: AppStrings.orderNow,
      image: AppAssets.offerPizza,
    ),
  ];

  static const List<Category> categories = <Category>[
    Category(id: 'burger', label: 'Burger', icon: CategoryIcon.burger),
    Category(id: 'pizza', label: 'Pizza', icon: CategoryIcon.pizza),
    Category(id: 'noodles', label: 'Noodles', icon: CategoryIcon.noodles),
    Category(id: 'salads', label: 'Salads', icon: CategoryIcon.salad),
  ];

  static const Dish margherita = Dish(
    id: 'margherita',
    name: 'Margherita',
    image: AppAssets.dishMargherita,
    rating: 4.8,
    reviewCount: 1200,
    discountLabel: '20% OFF',
    priceDzd: 640,
    sizes: <DishSize>[
      DishSize(label: AppStrings.sizeSmall, priceDzd: 640),
      DishSize(label: AppStrings.sizeRegular, priceDzd: 840),
      DishSize(label: AppStrings.sizeLarge, priceDzd: 1200),
    ],
  );

  static const Dish grilledChicken = Dish(
    id: 'grilled-chicken',
    name: 'Grilled Chicken',
    image: AppAssets.dishGrilledChicken,
    rating: 4.7,
    discountLabel: '10% OFF',
    priceDzd: 1350,
  );

  static const HomeFeed homeFeed = HomeFeed(
    offers: offers,
    categories: categories,
    popularDishes: <Dish>[margherita, grilledChicken],
  );

  static const ExploreFeed exploreFeed = ExploreFeed(
    combos: <ExploreItem>[
      ExploreDish(
        id: 'burger-combo',
        name: 'Burger Combo',
        image: AppAssets.comboBurger,
        priceDzd: 1050,
      ),
      ExploreDish(
        id: 'pizza-combo',
        name: 'Pizza Combo',
        image: AppAssets.comboPizza,
        priceDzd: 1300,
      ),
      ExploreDish(
        id: 'grill-combo',
        name: 'Grill Combo',
        image: AppAssets.comboGrill,
        priceDzd: 1450,
      ),
      ExploreDish(
        id: 'shawarma-combo',
        name: 'Shawarma Combo',
        image: AppAssets.comboShawarma,
        priceDzd: 950,
      ),
    ],
    specials: <ExploreItem>[
      ExploreDish(
        id: 'grilled-steak',
        name: 'Grilled Steak',
        image: AppAssets.specialSteak,
        priceDzd: 1800,
      ),
      ExploreDish(
        id: 'creamy-pasta',
        name: 'Creamy Pasta',
        image: AppAssets.specialPasta,
        priceDzd: 990,
      ),
      ExploreDish(
        id: 'salmon-grill',
        name: 'Salmon Grill',
        image: AppAssets.specialSalmon,
        priceDzd: 1750,
      ),
      ExploreDish(
        id: 'couscous',
        name: 'Couscous',
        image: AppAssets.specialCouscous,
        priceDzd: 1200,
      ),
    ],
    nearbyRestaurants: <ExploreItem>[
      ExploreRestaurant(
        id: 'pizza-31',
        name: 'Pizza 31',
        image: AppAssets.nearbyPizza31,
        deliveryMin: 15,
        deliveryMax: 25,
      ),
      ExploreRestaurant(
        id: 'maison-grill',
        name: 'Maison Grill',
        image: AppAssets.nearbyMaisonGrill,
        deliveryMin: 20,
        deliveryMax: 30,
      ),
      ExploreRestaurant(
        id: 'kasbah',
        name: 'Kasbah',
        image: AppAssets.nearbyKasbah,
        deliveryMin: 15,
        deliveryMax: 25,
      ),
      ExploreRestaurant(
        id: 'dar-pasta',
        name: 'Dar Pasta',
        image: AppAssets.nearbyDarPasta,
        deliveryMin: 20,
        deliveryMax: 35,
      ),
    ],
    popularRestaurants: <ExploreItem>[
      ExploreRestaurant(
        id: 'le-patio',
        name: 'Le Patio',
        image: AppAssets.popularLePatio,
        deliveryMin: 20,
        deliveryMax: 30,
      ),
      ExploreRestaurant(
        id: 'pizza-31',
        name: 'Pizza 31',
        image: AppAssets.popularPizza31,
        deliveryMin: 15,
        deliveryMax: 25,
      ),
      ExploreRestaurant(
        id: 'maison-grill',
        name: 'Maison Grill',
        image: AppAssets.popularMaisonGrill,
        deliveryMin: 20,
        deliveryMax: 30,
      ),
      ExploreRestaurant(
        id: 'kasbah',
        name: 'Kasbah',
        image: AppAssets.popularKasbah,
        deliveryMin: 20,
        deliveryMax: 35,
      ),
    ],
  );

  static const List<Restaurant> restaurants = <Restaurant>[
    Restaurant(
      id: 'pizza-31',
      name: 'Pizza 31',
      cuisine: 'Pizza \u00b7 Italian',
      image: AppAssets.restPizza31,
      rating: 4.8,
      reviewCount: 2300,
      deliveryMin: 20,
      deliveryMax: 30,
      isTopRated: true,
      hasOffers: true,
    ),
    Restaurant(
      id: 'maison-grill',
      name: 'Maison Grill',
      cuisine: 'Grill \u00b7 Algerian',
      image: AppAssets.restMaisonGrill,
      rating: 4.7,
      reviewCount: 1600,
      deliveryMin: 20,
      deliveryMax: 30,
      isTopRated: true,
    ),
    Restaurant(
      id: 'kasbah',
      name: 'Kasbah',
      cuisine: 'Algerian \u00b7 Traditional',
      image: AppAssets.restKasbah,
      rating: 4.6,
      reviewCount: 1100,
      deliveryMin: 15,
      deliveryMax: 25,
      isTopRated: true,
      hasOffers: true,
    ),
    Restaurant(
      id: 'dar-pasta',
      name: 'Dar Pasta',
      cuisine: 'Pasta \u00b7 Italian',
      image: AppAssets.restDarPasta,
      rating: 4.6,
      reviewCount: 980,
      deliveryMin: 20,
      deliveryMax: 35,
      hasOffers: true,
    ),
    Restaurant(
      id: 'le-patio',
      name: 'Le Patio',
      cuisine: 'International \u00b7 Grill',
      image: AppAssets.restLePatio,
      rating: 4.7,
      reviewCount: 1400,
      deliveryMin: 20,
      deliveryMax: 30,
      isTopRated: true,
    ),
  ];

  static const ProductDetail margheritaDetail = ProductDetail(
    dish: margherita,
    heroImage: AppAssets.productHero,
    gallery: <String>[
      AppAssets.productThumbOne,
      AppAssets.productThumbTwo,
      AppAssets.productThumbThree,
      AppAssets.productThumbFour,
      AppAssets.productThumbFive,
    ],
    restaurantId: 'pizza-31',
    restaurantName: 'Pizza 31',
    restaurantImage: AppAssets.restaurantPizza31,
    address: AppStrings.placeAudinAlgiers,
    preparationMinutes: 10,
    cuisine: 'Italian',
    sizes: <DishSize>[
      DishSize(label: AppStrings.sizeSmall, priceDzd: 640),
      DishSize(label: AppStrings.sizeRegular, priceDzd: 840),
      DishSize(label: AppStrings.sizeLarge, priceDzd: 1200),
    ],
  );

  static const Map<String, ProductDetail> productDetails =
      <String, ProductDetail>{'margherita': margheritaDetail};

  static const List<Dish> dishes = <Dish>[margherita, grilledChicken];

  /// Falls back to a detail built from the dish itself for dishes that have no
  /// dedicated screen in the reference design.
  static Dish? dishById(String dishId) {
    for (final Dish dish in dishes) {
      if (dish.id == dishId) {
        return dish;
      }
    }
    return null;
  }

  static const RestaurantDetail pizza31Detail = RestaurantDetail(
    restaurant: Restaurant(
      id: 'pizza-31',
      name: 'Pizza 31',
      cuisine: 'Pizza \u00b7 Italian',
      image: AppAssets.restaurantHero,
      rating: 4.8,
      reviewCount: 2300,
      deliveryMin: 20,
      deliveryMax: 30,
      isTopRated: true,
      hasOffers: true,
    ),
    address: AppStrings.placeAudinAlgiers,
    menu: <MenuItem>[
      MenuItem(
        id: 'menu-margherita',
        name: 'Margherita',
        image: AppAssets.menuMargherita,
        priceDzd: 640,
        priceStartsFrom: true,
      ),
      MenuItem(
        id: 'menu-garlic-bread',
        name: 'Garlic bread',
        image: AppAssets.menuGarlicBread,
        priceDzd: 250,
      ),
      MenuItem(
        id: 'menu-mushroom-pizza',
        name: 'Mushroom pizza',
        image: AppAssets.menuMushroomPizza,
        priceDzd: 850,
      ),
    ],
  );

  static const Map<String, RestaurantDetail> restaurantDetails =
      <String, RestaurantDetail>{'pizza-31': pizza31Detail};
}
