/// Failure raised by the data layer and surfaced to the presentation layer.
sealed class AppFailure implements Exception {
  const AppFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

final class DataFailure extends AppFailure {
  const DataFailure(super.message);
}
