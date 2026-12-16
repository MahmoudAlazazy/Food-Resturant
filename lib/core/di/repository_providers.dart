import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/cart/data/repositories/api_cart_repository.dart';
import '../../features/cart/domain/repositories/cart_repository.dart';
import '../../features/catalog/data/repositories/api_catalog_repository.dart';
import '../../features/catalog/domain/repositories/catalog_repository.dart';
import '../../features/orders/data/repositories/api_orders_repository.dart';
import '../../features/orders/domain/repositories/orders_repository.dart';
import '../../features/profile/data/repositories/api_profile_repository.dart';
import '../../features/profile/domain/repositories/profile_repository.dart';
import '../network/api_client.dart';
import '../session/auth_token_holder.dart';

final authTokenHolderProvider = Provider<AuthTokenHolder>(
  (ref) => AuthTokenHolder(),
);

final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(tokenHolder: ref.watch(authTokenHolderProvider)),
);

final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => ApiCatalogRepository(ref.watch(apiClientProvider)),
);

final cartRepositoryProvider = Provider<CartRepository>(
  (ref) => ApiCartRepository(ref.watch(apiClientProvider)),
);

final ordersRepositoryProvider = Provider<OrdersRepository>(
  (ref) => ApiOrdersRepository(ref.watch(apiClientProvider)),
);

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ApiProfileRepository(ref.watch(apiClientProvider)),
);
