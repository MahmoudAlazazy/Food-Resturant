import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/repository_providers.dart';
import '../../domain/entities/search_results.dart';
import '../../domain/usecases/search_catalog.dart';

final searchCatalogUseCaseProvider = Provider<SearchCatalog>(
  (ref) => SearchCatalog(ref.watch(catalogRepositoryProvider)),
);

/// What the shopper has typed, after the field settles.
final searchQueryProvider =
    NotifierProvider<SearchQueryNotifier, String>(SearchQueryNotifier.new);

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void set(String query) => state = query;
}

/// The results for the current query; empty until something is typed.
final searchResultsProvider = FutureProvider<SearchResults>((ref) {
  final String query = ref.watch(searchQueryProvider);
  return ref.watch(searchCatalogUseCaseProvider)(query);
});
