import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/favorite_item.dart';
import '../../domain/repositories/favorites_repository.dart';
import '../datasources/local_favorites_data.dart';

/// Serves the saved items and keeps them on the device between runs.
class LocalFavoritesRepository implements FavoritesRepository {
  const LocalFavoritesRepository();

  /// v2: the list saved by v1 carried ratings copied into the app instead of
  /// read from the API. A device that saved one keeps showing them for ever,
  /// so the stored list moves to a new key and the old one is ignored.
  static const String _key = 'favorites.v2';

  @override
  List<FavoriteItem> items() => LocalFavoritesData.items;

  @override
  Future<List<FavoriteItem>?> load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      final List<dynamic> rows = jsonDecode(raw) as List<dynamic>;
      return rows
          .whereType<Map<String, dynamic>>()
          .map(_fromJson)
          .toList();
    } on FormatException {
      return null;
    }
  }

  @override
  Future<void> save(List<FavoriteItem> items) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(items.map(_toJson).toList()),
    );
  }

  Map<String, dynamic> _toJson(FavoriteItem item) => <String, dynamic>{
        'id': item.id,
        'title': item.title,
        'subtitle': item.subtitle,
        'image': item.image,
        'rating': item.rating,
        'reviewCount': item.reviewCount,
        'category': item.category.name,
        'kind': item.kind.name,
        'isFavorite': item.isFavorite,
        'dishId': item.dishId,
      };

  FavoriteItem _fromJson(Map<String, dynamic> json) => FavoriteItem(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        subtitle: json['subtitle'] as String? ?? '',
        image: json['image'] as String? ?? '',
        rating: (json['rating'] as num?)?.toDouble() ?? 0,
        reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
        category: FavoriteCategory.values.firstWhere(
          (FavoriteCategory value) => value.name == json['category'],
          orElse: () => FavoriteCategory.other,
        ),
        kind: FavoriteKind.values.firstWhere(
          (FavoriteKind value) => value.name == json['kind'],
          orElse: () => FavoriteKind.dish,
        ),
        isFavorite: json['isFavorite'] as bool? ?? true,
        dishId: json['dishId'] as String?,
      );
}
