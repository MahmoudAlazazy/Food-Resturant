import '../entities/product_detail.dart';
import '../repositories/catalog_repository.dart';

class GetProductDetail {
  const GetProductDetail(this._repository);

  final CatalogRepository _repository;

  Future<ProductDetail> call(String dishId) =>
      _repository.fetchProductDetail(dishId);
}
