import '../entities/dishes_page.dart';
import '../repositories/catalog_repository.dart';

class GetDishes {
  const GetDishes(this._repository);

  final CatalogRepository _repository;

  Future<DishesPage> call({String? categoryId, int page = 1, int pageSize = 20}) =>
      _repository.fetchDishes(
        categoryId: categoryId,
        page: page,
        pageSize: pageSize,
      );
}
