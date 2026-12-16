import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/catalog/data/repositories/local_catalog_repository.dart';
import '../../features/catalog/domain/repositories/catalog_repository.dart';
import '../../features/orders/data/repositories/local_orders_repository.dart';
import '../../features/orders/domain/repositories/orders_repository.dart';
import '../../features/profile/data/repositories/local_profile_repository.dart';
import '../../features/profile/domain/repositories/profile_repository.dart';

final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => const LocalCatalogRepository(),
);

final ordersRepositoryProvider = Provider<OrdersRepository>(
  (ref) => const LocalOrdersRepository(),
);

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => const LocalProfileRepository(),
);
