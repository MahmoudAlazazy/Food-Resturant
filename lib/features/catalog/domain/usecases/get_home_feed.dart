import '../entities/home_feed.dart';
import '../repositories/catalog_repository.dart';

class GetHomeFeed {
  const GetHomeFeed(this._repository);

  final CatalogRepository _repository;

  Future<HomeFeed> call({String? governorateId, String? unitId}) =>
      _repository.fetchHomeFeed(governorateId: governorateId, unitId: unitId);
}
