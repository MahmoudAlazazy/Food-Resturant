/// The draft a menu reading produces: pages, sections, dishes, prices, sizes and
/// the picture cropped for each dish. It is a draft only - nothing here has been
/// written to the catalogue until the merchant imports it.
class MenuDraft {
  const MenuDraft({
    required this.pages,
    required this.categories,
    required this.counts,
    this.reader,
  });

  final List<MenuPageReport> pages;
  final List<MenuCategoryDraft> categories;
  final MenuCounts counts;
  final String? reader;

  Iterable<MenuDishDraft> get dishes => categories.expand((c) => c.dishes);
  int get withPhoto => dishes.where((d) => d.image != null).length;
  int get withoutPhoto => dishes.where((d) => d.image == null).length;

  static MenuDraft fromJson(Object? value) {
    final json = value is Map ? value : const {};
    final categories = (json['categories'] as List? ?? const [])
        .whereType<Map>()
        .map((row) => MenuCategoryDraft.fromJson(row))
        .where((row) => row.dishes.isNotEmpty)
        .toList();
    return MenuDraft(
      pages: (json['pages'] as List? ?? const [])
          .whereType<Map>()
          .map(MenuPageReport.fromJson)
          .toList(),
      categories: categories,
      counts: MenuCounts.fromJson(json['counts']),
      reader: json['reader'] is String ? json['reader'] as String : null,
    );
  }
}

class MenuCounts {
  const MenuCounts({this.pages = 0, this.read = 0, this.dishes = 0, this.withPhoto = 0});
  final int pages, read, dishes, withPhoto;
  static MenuCounts fromJson(Object? value) {
    final json = value is Map ? value : const {};
    int of(String key) => (json[key] as num?)?.toInt() ?? 0;
    return MenuCounts(
      pages: of('pages'),
      read: of('read'),
      dishes: of('dishes'),
      withPhoto: of('withPhoto'),
    );
  }
}

class MenuPageReport {
  const MenuPageReport({
    required this.index,
    required this.url,
    required this.status,
    required this.reason,
    required this.itemsFound,
  });
  final int index;
  final String url;
  final String status; // read | empty | unreadable
  final String reason;
  final int itemsFound;

  bool get readable => status == 'read';

  static MenuPageReport fromJson(Map json) => MenuPageReport(
    index: (json['index'] as num?)?.toInt() ?? 0,
    url: json['url'] as String? ?? '',
    status: json['status'] as String? ?? 'empty',
    reason: json['reason'] as String? ?? '',
    itemsFound: (json['itemsFound'] as num?)?.toInt() ?? 0,
  );
}

class MenuCategoryDraft {
  MenuCategoryDraft({required this.name, required this.dishes});
  String name;
  final List<MenuDishDraft> dishes;

  static MenuCategoryDraft fromJson(Map json) => MenuCategoryDraft(
    name: json['name'] as String? ?? '',
    dishes: (json['dishes'] as List? ?? const [])
        .whereType<Map>()
        .map(MenuDishDraft.fromJson)
        .toList(),
  );
}

/// One dish as the reader saw it. Every field is editable in the review table;
/// [image] stays null when the menu printed no picture for that dish, and the
/// row then asks for one instead of inventing it.
class MenuDishDraft {
  MenuDishDraft({
    required this.key,
    required this.page,
    required this.name,
    required this.description,
    required this.price,
    required this.priceText,
    required this.sizes,
    required this.image,
    required this.photoIssue,
    required this.uncertain,
    this.photoBox,
    this.uploading = false,
  });

  final String key;
  final int page;
  String name;
  String description;
  int? price;
  String priceText;
  List<MenuSizeDraft> sizes;
  String? image;
  String? photoIssue;
  final List<String> uncertain;
  final Map<String, double>? photoBox;
  bool uploading;

  bool get needsAttention =>
      price == null ||
      image == null ||
      uncertain.contains('price') ||
      uncertain.contains('sizes');

  bool get photoFromMenu => image != null && photoIssue == null;

  static MenuDishDraft fromJson(Map json) {
    final box = json['photoBox'];
    return MenuDishDraft(
      key: json['key'] as String? ?? '',
      page: (json['page'] as num?)?.toInt() ?? 1,
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      price: (json['priceEgp'] as num?)?.toInt(),
      priceText: json['priceText'] as String? ?? '',
      sizes: (json['sizes'] as List? ?? const [])
          .whereType<Map>()
          .map(MenuSizeDraft.fromJson)
          .toList(),
      image: json['image'] as String?,
      photoIssue: json['photoIssue'] as String?,
      uncertain: (json['uncertain'] as List? ?? const []).whereType<String>().toList(),
      photoBox: box is Map
          ? {
              'x': (box['x'] as num?)?.toDouble() ?? 0,
              'y': (box['y'] as num?)?.toDouble() ?? 0,
              'width': (box['width'] as num?)?.toDouble() ?? 0,
              'height': (box['height'] as num?)?.toDouble() ?? 0,
            }
          : null,
    );
  }

  /// The dish as the import endpoint reads it. The dish price is the cheapest
  /// portion and each size adds the difference, so `priceEgp + extraEgp` is the
  /// number printed on the paper for that portion.
  Map<String, Object?> toImportJson() => {
    'name': name.trim(),
    'priceEgp': price,
    if (description.trim().isNotEmpty) 'description': description.trim(),
    if (image != null) 'image': image,
    if (sizes.isNotEmpty)
      'sizes': sizes
          .map((size) => {'label': size.label, 'extraEgp': size.extraEgp})
          .toList(),
  };
}

class MenuSizeDraft {
  MenuSizeDraft({required this.label, required this.extraEgp});
  String label;
  int extraEgp;

  int priceOn(int dishPrice) => dishPrice + extraEgp;

  static MenuSizeDraft fromJson(Map json) => MenuSizeDraft(
    label: json['label'] as String? ?? '',
    extraEgp: (json['extraEgp'] as num?)?.toInt() ?? 0,
  );
}

/// What the import call reports back: what it created and what it left alone.
class MenuImportResult {
  const MenuImportResult({
    required this.categoriesCreated,
    required this.dishesCreated,
    required this.categoriesSkipped,
    required this.dishesSkipped,
  });

  final int categoriesCreated, dishesCreated, categoriesSkipped, dishesSkipped;

  static MenuImportResult fromJson(Object? value) {
    final json = value is Map ? value : const {};
    int of(String key) => (json[key] as num?)?.toInt() ?? 0;
    return MenuImportResult(
      categoriesCreated: of('categoriesCreated'),
      dishesCreated: of('dishesCreated'),
      categoriesSkipped: of('categoriesSkipped'),
      dishesSkipped: of('dishesSkipped'),
    );
  }
}
