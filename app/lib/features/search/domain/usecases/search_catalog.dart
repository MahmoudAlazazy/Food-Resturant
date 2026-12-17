import '../../../catalog/domain/repositories/catalog_repository.dart';
import '../entities/search_results.dart';

/// Searches dishes and restaurants for the words the shopper typed.
class SearchCatalog {
  const SearchCatalog(this._repository);

  final CatalogRepository _repository;

  Future<SearchResults> call(String query) {
    final String trimmed = query.trim();
    if (trimmed.isEmpty) {
      return Future<SearchResults>.value(SearchResults.empty);
    }
    return _repository.search(trimmed);
  }
}
