import '../entities/cuisine_count.dart';
import '../repositories/catalog_repository.dart';

class GetCuisines {
  const GetCuisines(this._repository);

  final CatalogRepository _repository;

  Future<List<CuisineCount>> call() => _repository.fetchCuisines();
}
