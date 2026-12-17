import '../entities/dishes_page.dart';
import '../repositories/catalog_repository.dart';

class GetPopularDishes {
  const GetPopularDishes(this._repository);

  final CatalogRepository _repository;

  Future<DishesPage> call({int page = 1, int pageSize = 20}) =>
      _repository.fetchPopularDishes(page: page, pageSize: pageSize);
}
