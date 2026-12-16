import '../entities/checkout_options.dart';
import '../repositories/checkout_repository.dart';

/// Returns the addresses and cards to choose from.
class GetCheckoutOptions {
  const GetCheckoutOptions(this._repository);

  final CheckoutRepository _repository;

  Future<CheckoutOptions> call() => _repository.options();
}
