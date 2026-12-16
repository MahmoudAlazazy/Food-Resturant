import '../entities/explore_feed.dart';
import '../repositories/catalog_repository.dart';

class GetExploreFeed {
  const GetExploreFeed(this._repository);

  final CatalogRepository _repository;

  Future<ExploreFeed> call({String? governorateId, String? unitId}) =>
      _repository.fetchExploreFeed(governorateId: governorateId, unitId: unitId);
}
