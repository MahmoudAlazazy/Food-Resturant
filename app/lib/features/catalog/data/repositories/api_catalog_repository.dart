import '../../../../core/network/api_client.dart';
import '../../../search/domain/entities/search_results.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/cuisine_count.dart';
import '../../domain/entities/dish.dart';
import '../../domain/entities/dish_size.dart';
import '../../domain/entities/dishes_page.dart';
import '../../domain/entities/explore_feed.dart';
import '../../domain/entities/home_feed.dart';
import '../../domain/entities/offer.dart';
import '../../domain/entities/product_detail.dart';
import '../../domain/entities/restaurant.dart';
import '../../domain/entities/restaurant_detail.dart';
import '../../domain/entities/restaurant_filter.dart';
import '../../domain/entities/restaurant_reviews.dart';
import '../../domain/entities/restaurants_page.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../datasources/catalog_image_map.dart';

/// Reads the catalogue from the API and maps the payload onto the entities.
class ApiCatalogRepository implements CatalogRepository {
  const ApiCatalogRepository(this._client);

  final ApiClient _client;

  /// Builds `?governorateId=&centerId=` for the area the shopper picked.
  String _area({String? governorateId, String? unitId}) {
    if (governorateId == null) {
      return '';
    }
    final String center = unitId == null ? '' : '&centerId=$unitId';
    return '?governorateId=$governorateId$center';
  }

  /// The photo the API carries for this row, or the bundled one for the ids
  /// the app ships with.
  String _photo(Map<String, dynamic> json, String bundled) {
    final String url = (json['image'] as String? ?? '').trim();
    return url.isEmpty ? bundled : url;
  }

  /// The cuisine the API reports for the row, falling back to the category
  /// name only when the payload has no cuisine of its own.
  String _cuisineOf(Map<String, dynamic> json) {
    final String name = (json['cuisine'] as String? ?? '').trim();
    if (name.isNotEmpty) {
      return name;
    }
    return _cuisine(json['categoryId'] as String?);
  }

  @override
  Future<HomeFeed> fetchHomeFeed({String? governorateId, String? unitId}) async {
    final Map<String, dynamic> home = await _client.get(
      '/user/home${_area(governorateId: governorateId, unitId: unitId)}',
    );
    return HomeFeed(
      offers: _offers(_list(home['offers'])),
      categories: _list(home['categories']).map(_category).toList(),
      popularDishes: _list(home['popularDishes']).map(_dish).toList(),
    );
  }

  @override
  Future<ExploreFeed> fetchExploreFeed({String? governorateId, String? unitId}) async {
    final String area = _area(governorateId: governorateId, unitId: unitId);
    final List<Map<String, dynamic>> dishes = _list(
      (await _client.get('/user/dishes$area')).putIfAbsent('items', () => <dynamic>[]),
    );
    final List<Map<String, dynamic>> restaurants = _list(
      (await _client.get('/user/restaurants$area')).putIfAbsent(
        'items',
        () => <dynamic>[],
      ),
    );
    return ExploreFeed(
      combos: dishes.take(4).map(_exploreDish).toList(),
      specials: dishes.skip(4).take(4).map(_exploreDish).toList(),
      nearbyRestaurants: restaurants.map(_exploreRestaurant).toList(),
      popularRestaurants: restaurants.reversed.map(_exploreRestaurant).toList(),
    );
  }

  @override
  Future<ProductDetail> fetchProductDetail(String dishId) async {
    final Map<String, dynamic> json = await _client.get('/user/dishes/$dishId');
    final Map<String, dynamic> restaurant = await _client.get(
      '/user/restaurants/${json['restaurantId']}',
    );
    final List<DishSize> sizes = _sizes(json, restaurant);
    return ProductDetail(
      dish: _dish(json),
      heroImage: _photo(json, CatalogImageMap.dish(dishId)),
      gallery: <String>[
        _photo(json, CatalogImageMap.dish(dishId)),
        _photo(restaurant, CatalogImageMap.restaurant(json['restaurantId'] as String? ?? '')),
      ],
      restaurantId: json['restaurantId'] as String? ?? '',
      restaurantName: restaurant['name'] as String? ?? '',
      restaurantImage: _photo(
        restaurant,
        CatalogImageMap.restaurant(json['restaurantId'] as String? ?? ''),
      ),
      address: restaurant['address'] as String? ?? '',
      preparationMinutes: (restaurant['deliveryMinutes'] as num?)?.toInt() ?? 30,
      cuisine: _cuisineOf(restaurant),
      sizes: sizes,
    );
  }

  @override
  Future<RestaurantsPage> fetchRestaurants(
    RestaurantFilter filter, {
    int page = 1,
    int pageSize = 20,
    String? cuisine,
  }) async {
    final String only =
        cuisine == null ? '' : '&cuisine=${Uri.encodeQueryComponent(cuisine)}';
    final Map<String, dynamic> json = await _client.get(
      '/user/restaurants?page=$page&pageSize=$pageSize$only',
    );
    final List<Map<String, dynamic>> items = _list(
      json.putIfAbsent('items', () => <dynamic>[]),
    );
    final Map<String, dynamic> meta =
        (json['meta'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    final int totalPages = (meta['totalPages'] as num?)?.toInt() ?? page;
    final List<Restaurant> restaurants = items.map(_restaurant).toList();
    final List<Restaurant> matching = switch (filter) {
      RestaurantFilter.all => restaurants,
      RestaurantFilter.topRated =>
        restaurants.where((Restaurant item) => item.rating >= 4.6).toList(),
      RestaurantFilter.offers =>
        restaurants.where((Restaurant item) => item.hasOffers).toList(),
    };
    return RestaurantsPage(
      items: matching,
      page: page,
      hasMore: page < totalPages,
    );
  }

  @override
  Future<RestaurantDetail> fetchRestaurantDetail(String restaurantId) async {
    final Map<String, dynamic> json = await _client.get(
      '/user/restaurants/$restaurantId',
    );
    final List<dynamic> menu = json['menu'] as List<dynamic>? ?? <dynamic>[];
    return RestaurantDetail(
      restaurant: _restaurant(json),
      address: json['address'] as String? ?? '',
      menu: menu
          .whereType<Map<String, dynamic>>()
          .map(
            (Map<String, dynamic> dish) => MenuItem(
              id: dish['id'] as String? ?? '',
              name: dish['name'] as String? ?? '',
              image: _photo(dish, CatalogImageMap.dish(dish['id'] as String? ?? '')),
              priceEgp: (dish['finalPriceEgp'] as num?)?.toInt() ??
                  (dish['priceEgp'] as num?)?.toInt() ??
                  0,
            ),
          )
          .toList(),
    );
  }

  @override
  Future<RestaurantReviews> fetchRestaurantReviews(String restaurantId) async {
    final Map<String, dynamic> json = await _client.get(
      '/user/restaurants/$restaurantId/reviews',
    );
    return RestaurantReviews(
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
      items: _list(json['items']).map(_review).toList(),
    );
  }

  RestaurantReview _review(Map<String, dynamic> json) => RestaurantReview(
        id: json['id'] as String? ?? '',
        userName: json['userName'] as String? ?? '',
        rating: (json['rating'] as num?)?.toInt() ?? 0,
        comment: json['comment'] as String? ?? '',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
      );

  @override
  Future<DishesPage> fetchDishes({
    String? categoryId,
    int page = 1,
    int pageSize = 20,
  }) async {
    final String category =
        categoryId == null ? '' : '&categoryId=${Uri.encodeQueryComponent(categoryId)}';
    final Map<String, dynamic> json = await _client.get(
      '/user/dishes?page=$page&pageSize=$pageSize$category',
    );
    final Map<String, dynamic> meta =
        (json['meta'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    final int totalPages = (meta['totalPages'] as num?)?.toInt() ?? page;
    return DishesPage(
      items: _list(json.putIfAbsent('items', () => <dynamic>[]))
          .map(_dish)
          .toList(),
      page: page,
      hasMore: page < totalPages,
    );
  }

  @override
  Future<List<CuisineCount>> fetchCuisines() async {
    final Map<String, dynamic> json =
        await _client.get('/user/restaurants/cuisines');
    return _list(json.putIfAbsent('items', () => <dynamic>[]))
        .map(
          (Map<String, dynamic> row) => CuisineCount(
            cuisine: row['cuisine'] as String? ?? '',
            count: (row['count'] as num?)?.toInt() ?? 0,
          ),
        )
        .where((CuisineCount row) => row.cuisine.isNotEmpty)
        .toList();
  }

  @override
  Future<DishesPage> fetchPopularDishes({int page = 1, int pageSize = 20}) async {
    final Map<String, dynamic> json = await _client.get(
      '/user/dishes/popular?page=$page&pageSize=$pageSize',
    );
    final Map<String, dynamic> meta =
        (json['meta'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    final int totalPages = (meta['totalPages'] as num?)?.toInt() ?? page;
    return DishesPage(
      items: _list(json.putIfAbsent('items', () => <dynamic>[]))
          .map(_dish)
          .toList(),
      page: page,
      hasMore: page < totalPages,
    );
  }

  @override
  Future<List<Category>> fetchCategories() async {
    final Map<String, dynamic> json = await _client.get('/user/categories');
    return _list(json.putIfAbsent('items', () => <dynamic>[]))
        .map(_category)
        .toList();
  }

  @override
  Future<SearchResults> search(String query) async {
    final String words = Uri.encodeQueryComponent(query);
    final Map<String, dynamic> dishes = await _client.get(
      '/user/dishes?q=$words&pageSize=20',
    );
    final Map<String, dynamic> restaurants = await _client.get(
      '/user/restaurants?q=$words&pageSize=20',
    );
    return SearchResults(
      query: query,
      dishes: _list(dishes.putIfAbsent('items', () => <dynamic>[]))
          .map(_dish)
          .toList(),
      restaurants: _list(restaurants.putIfAbsent('items', () => <dynamic>[]))
          .map(_restaurant)
          .toList(),
    );
  }

  List<Map<String, dynamic>> _list(Object? value) {
    if (value is List) {
      return value.whereType<Map<String, dynamic>>().toList();
    }
    return <Map<String, dynamic>>[];
  }

  Category _category(Map<String, dynamic> json) {
    final String icon = json['icon'] as String? ?? 'burger';
    return Category(
      id: json['id'] as String? ?? '',
      label: json['name'] as String? ?? '',
      icon: switch (icon) {
        'pizza' => CategoryIcon.pizza,
        'noodles' => CategoryIcon.noodles,
        'salads' => CategoryIcon.salad,
        _ => CategoryIcon.burger,
      },
    );
  }

  Dish _dish(Map<String, dynamic> json) {
    final String id = json['id'] as String? ?? '';
    final int price = (json['priceEgp'] as num?)?.toInt() ?? 0;
    final int finalPrice = (json['finalPriceEgp'] as num?)?.toInt() ?? price;
    final int percent = (json['discountPercent'] as num?)?.toInt() ?? 0;
    return Dish(
      id: id,
      name: json['name'] as String? ?? '',
      image: _photo(json, CatalogImageMap.dish(id)),
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      restaurantRating: (json['restaurantRating'] as num?)?.toDouble() ?? 0,
      priceEgp: price,
      finalPriceEgp: finalPrice,
      discountPercent: percent,
      reviewCount: (json['ratingCount'] as num?)?.toInt(),
      discountLabel: percent <= 0 || finalPrice >= price ? null : '$percent% OFF',
    );
  }

  List<DishSize> _sizes(
    Map<String, dynamic> dish,
    Map<String, dynamic> restaurant,
  ) {
    final int base = (dish['priceEgp'] as num?)?.toInt() ?? 0;
    final int baseFinal = (dish['finalPriceEgp'] as num?)?.toInt() ?? base;
    final List<dynamic> sizes = dish['sizes'] as List<dynamic>? ?? <dynamic>[];
    if (sizes.isEmpty) {
      return <DishSize>[
        DishSize(label: 'Regular', priceEgp: base, finalPriceEgp: baseFinal),
      ];
    }
    return sizes.whereType<Map<String, dynamic>>().map((Map<String, dynamic> size) {
      final int extra = (size['extraEgp'] as num?)?.toInt() ?? 0;
      return DishSize(
        label: size['label'] as String? ?? 'Regular',
        priceEgp: base + extra,
        finalPriceEgp: (size['finalPriceEgp'] as num?)?.toInt() ?? baseFinal + extra,
      );
    }).toList();
  }

  String _cuisine(String? categoryId) {
    return switch (categoryId) {
      'cat-pizza' => 'Pizza',
      'cat-burger' => 'Grill',
      'cat-noodles' => 'Pasta',
      'cat-salads' => 'Salads',
      _ => '',
    };
  }

  List<Offer> _offers(List<Map<String, dynamic>> json) {
    return json
        .map(
          (Map<String, dynamic> offer) => Offer(
            id: offer['id'] as String? ?? '',
            title: offer['title'] as String? ?? '',
            subtitle: offer['subtitle'] as String? ?? '',
            ctaLabel: 'Order now',
            image: _photo(offer, CatalogImageMap.dish(offer['dishId'] as String? ?? '')),
            dishId: (offer['dishId'] as String? ?? '').isEmpty
                ? null
                : offer['dishId'] as String,
          ),
        )
        .toList();
  }

  ExploreItem _exploreDish(Map<String, dynamic> json) {
    final String id = json['id'] as String? ?? '';
    final int price = (json['priceEgp'] as num?)?.toInt() ?? 0;
    return ExploreDish(
      id: id,
      name: json['name'] as String? ?? '',
      image: _photo(json, CatalogImageMap.dish(id)),
      priceEgp: (json['finalPriceEgp'] as num?)?.toInt() ?? price,
    );
  }

  ExploreItem _exploreRestaurant(Map<String, dynamic> json) {
    final String id = json['id'] as String? ?? '';
    final int minutes = (json['deliveryMinutes'] as num?)?.toInt() ?? 30;
    return ExploreRestaurant(
      id: id,
      name: json['name'] as String? ?? '',
      image: _photo(json, CatalogImageMap.restaurant(id)),
      deliveryMin: minutes,
      deliveryMax: minutes + 10,
    );
  }

  Restaurant _restaurant(Map<String, dynamic> json) {
    final String id = json['id'] as String? ?? '';
    final int minutes = (json['deliveryMinutes'] as num?)?.toInt() ?? 30;
    final num rating = (json['rating'] as num?) ?? 0;
    return Restaurant(
      id: id,
      name: json['name'] as String? ?? '',
      cuisine: _cuisineOf(json),
      image: _photo(json, CatalogImageMap.restaurant(id)),
      rating: rating.toDouble(),
      // ratingCount is the shop's popularity badge; reviewCount is how many
      // reviews the Reviews tab actually lists, which is the number we show.
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
      deliveryMin: minutes,
      deliveryMax: minutes + 10,
      deliveryFeeEgp: (json['deliveryFeeEgp'] as num?)?.toInt() ?? 0,
      isTopRated: rating >= 4.6,
      hasOffers: true,
    );
  }
}
