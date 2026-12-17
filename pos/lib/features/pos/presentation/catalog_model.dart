import 'package:flutter/foundation.dart';

import '../domain/catalog.dart';
import '../domain/catalog_actions.dart';
import '../domain/orders.dart';

class CatalogModel extends ChangeNotifier {
  CatalogModel(this.actions);
  final CatalogActions actions;
  static const pageSize = 8;
  Catalog? catalog;
  String? error, category;
  String search = '', categorySearch = '';
  void setCategorySearch(String value) {
    categorySearch = value;
    notifyListeners();
  }

  ProductStatus status = ProductStatus.all;
  PosOrderCounts counts = PosOrderCounts.empty;

  /// Set when the merchant was sent back to sign in, so the form can say why.
  String? sessionNotice;
  bool loading = true, listMode = false;
  int _page = 0;
  int _request = 0;
  bool get isAdmin => actions.repo.isAdmin;
  RestaurantAccount? get account => actions.account;

  List<Product> get filtered =>
      CatalogActions.filter(catalog?.products ?? [], search, category, status);
  int get count => filtered.length;
  int get pageCount => count == 0 ? 1 : (count / pageSize).ceil();
  int get page => _page.clamp(0, pageCount - 1);
  int get start => count == 0 ? 0 : page * pageSize + 1;
  int get end => (page * pageSize + pageSize).clamp(0, count);
  List<Product> get visible =>
      filtered.skip(page * pageSize).take(pageSize).toList();
  String export() => CatalogActions.csv(filtered);

  void setSearch(String value) {
    search = value;
    setPage(0);
  }

  void setCategory(String? value) {
    category = value;
    setPage(0);
  }

  void setStatus(ProductStatus value) {
    status = value;
    setPage(0);
  }

  void setPage(int value) {
    _page = value.clamp(0, pageCount - 1);
    notifyListeners();
  }

  void setListMode(bool value) {
    listMode = value;
    notifyListeners();
  }

  Future<void> load() async {
    final request = ++_request;
    // Signed out: the sign-in screen is the whole app, so there is nothing to
    // read and nothing to show.
    if (!isAdmin) {
      catalog = null;
      loading = false;
      error = null;
      counts = PosOrderCounts.empty;
      notifyListeners();
      return;
    }
    loading = true;
    error = null;
    notifyListeners();
    try {
      Catalog next;
      try {
        next = await actions.load();
      } on CatalogFailure catch (e) {
        if (!e.unauthorized || request != _request) rethrow;
        // The token was rejected: leave nothing of this merchant behind and
        // send them back to the sign-in screen with a reason.
        actions.signOut();
        catalog = null;
        loading = false;
        error = null;
        counts = PosOrderCounts.empty;
        sessionNotice = 'Your session ended. Sign in again to keep going.';
        notifyListeners();
        return;
      }
      if (request != _request) return;
      catalog = next;
      try {
        counts = await actions.loadOrderCounts();
      } on Object {
        /* The bell keeps the last counts it had. */
      }
      if (!next.categories.any((option) => option.id == category)) {
        category = null;
      }
      _page = page;
    } on CatalogFailure catch (e) {
      if (request == _request) error = e.message;
    } on Object {
      if (request == _request) {
        error = 'The catalog could not be loaded. Try again.';
      }
    } finally {
      if (request == _request) {
        loading = false;
        notifyListeners();
      }
    }
  }

  Future<RestaurantAccount> signIn(
    String email,
    String password, {
    bool remember = true,
  }) async {
    sessionNotice = null;
    final account = await actions.signIn(
      email,
      password,
      remember: remember,
    );
    await load();
    return account;
  }

  Future<RestaurantAccount> signUp(
    String restaurantName,
    String email,
    String password,
  ) async {
    final account = await actions.register(restaurantName, email, password);
    await load();
    return account;
  }

  /// Reads the saved session and, when there is one, the catalog behind it.
  /// This is the only startup read, so the API is hit once and not twice.
  Future<void> restoreSession() async {
    final hadSession = isAdmin;
    try {
      await actions.restore();
    } on CatalogFailure {
      /* A stale token just means the sign-in screen. */
    }
    if (hadSession && !isAdmin) {
      sessionNotice = 'Your session ended. Sign in again to keep going.';
    }
    await load();
  }

  /// Signing out clears the token, the menu and the order counts, so the next
  /// person at this computer sees nothing of the merchant who left.
  void signOut() {
    actions.signOut();
    catalog = null;
    counts = PosOrderCounts.empty;
    error = null;
    sessionNotice = null;
    loading = false;
    notifyListeners();
  }

  Future<String> uploadImage(List<int> bytes, String filename, String type) =>
      actions.uploadImage(bytes, filename, type);

  Future<void> save(ProductDraft draft, {required bool editing}) async {
    await actions.save(draft, editing: editing);
    await load();
  }

  Future<void> remove(Product product) async {
    await actions.remove(product);
    await load();
  }

  Future<void> toggle(Product product) async {
    await actions.toggle(product);
    await load();
  }

  Future<void> saveCategory(
    CategoryDraft draft, {
    required bool editing,
  }) async {
    await actions.saveCategory(
      draft,
      editing: editing,
      metadata: catalog?.categoryMetadata ?? false,
    );
    await load();
  }

  /// Re-reads the order counts, revenue and top dishes.
  Future<void> refreshCounts() async {
    try {
      counts = await actions.loadOrderCounts();
      notifyListeners();
    } on Object {
      /* Keep the numbers already on screen. */
    }
  }

  /// The shop was edited on the Settings screen. The session already carries
  /// the new name, so the shell only has to redraw.
  void settingsSaved() => notifyListeners();

  Future<void> removeCategory(MenuCategory category) async {
    await actions.removeCategory(category);
    await load();
  }

  /// Resolves an image path from any endpoint against the API origin.
  String imageUrl(String path) => actions.imageUrl(path);

  String categoryImage(MenuCategory category) {
    if (category.image.isNotEmpty) return imageUrl(category.image);
    final searchName = category.name.toLowerCase().replaceFirst(
      RegExp(r's$'),
      '',
    );
    final examples =
        (catalog?.products ?? [])
            .where((p) => p.categoryId == category.id && p.image.isNotEmpty)
            .toList()
          ..sort((a, b) {
            final aMatches = a.name.toLowerCase().contains(searchName) ? 1 : 0;
            final bMatches = b.name.toLowerCase().contains(searchName) ? 1 : 0;
            return aMatches == bMatches
                ? b.ratingCount.compareTo(a.ratingCount)
                : bMatches.compareTo(aMatches);
          });
    return examples.isEmpty ? '' : imageUrl(examples.first.image);
  }

  @override
  void dispose() {
    _request++;
    super.dispose();
  }
}
