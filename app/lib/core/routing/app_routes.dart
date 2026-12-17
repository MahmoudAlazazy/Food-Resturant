/// Named routes of the app.
abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String onboarding = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String verifyCode = '/verify-code';
  static const String resetPassword = '/reset-password';
  static const String authSuccess = '/auth-success';
  static const String main = '/main';
  static const String mainExplore = '/main/explore';
  static const String mainFavorites = '/main/favorites';
  static const String mainCart = '/main/cart';
  static const String mainProfile = '/main/profile';
  static const String profileDetails = '/profile-details';
  static const String product = '/product';
  static const String search = '/search';
  static const String dishes = '/dishes';
  static const String categories = '/categories';
  static const String offers = '/offers';
  static const String restaurants = '/restaurants';
  static const String restaurant = '/restaurant';
  static const String orders = '/orders';
  static const String orderDelivered = '/order-delivered';
  static const String checkout = '/checkout';
  static const String orderPlaced = '/order-placed';
  static const String orderDetail = '/order-detail';
  static const String addresses = '/addresses';
  static const String addAddress = '/addresses/add';
  static const String paymentMethods = '/payment-methods';
  static const String help = '/help';
  static const String settings = '/settings';

  /// The route the browser asked for, so a link to a screen opens that screen.
  ///
  /// Flutter web puts the route in the fragment (`/#/cart`) or, with the path
  /// strategy, in the path. The app's own screens live under `/main/...`, so the
  /// plain names a person would type are mapped to them. A URL that names no
  /// screen answers [splash], which is where the app starts.
  static String fromUrl([Uri? at]) {
    final Uri base = at ?? Uri.base;
    final String raw = base.fragment.isNotEmpty ? base.fragment : base.path;
    return fromPath(raw);
  }

  /// The same answer for a path already taken apart from its URL.
  static String fromPath(String raw) {
    String path = raw.trim();
    if (path.isEmpty || path == '/') {
      return splash;
    }
    path = path.replaceAll(RegExp(r'/+$'), '');
    const Map<String, String> aliases = <String, String>{
      '/home': mainExplore,
      '/explore': mainExplore,
      '/favorites': mainFavorites,
      '/cart': mainCart,
      '/profile': mainProfile,
    };
    return aliases[path] ?? path;
  }
}
