import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The delivery time the Explore feed is narrowed to, in minutes, or null for
/// every restaurant. It is the only filter the feed's own data can support:
/// each row already carries its delivery window.
final exploreMaxDeliveryProvider =
    NotifierProvider<ExploreMaxDelivery, int?>(ExploreMaxDelivery.new);

class ExploreMaxDelivery extends Notifier<int?> {
  @override
  int? build() => null;

  void set(int? minutes) => state = minutes;

  void clear() => state = null;
}
