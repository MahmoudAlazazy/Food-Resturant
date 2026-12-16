import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:madar_food/core/di/repository_providers.dart';
import 'package:madar_food/features/checkout/domain/entities/checkout_options.dart';
import 'package:madar_food/features/checkout/domain/entities/payment_method.dart';
import 'package:madar_food/features/checkout/domain/entities/place_order_line.dart';
import 'package:madar_food/features/checkout/domain/repositories/checkout_repository.dart';
import 'package:madar_food/features/checkout/presentation/state/checkout_providers.dart';
import 'package:madar_food/features/profile/domain/entities/profile_entry.dart';
import 'package:madar_food/features/profile/domain/entities/user_profile.dart';
import 'package:madar_food/features/profile/domain/repositories/profile_repository.dart';
import 'package:madar_food/features/profile/presentation/state/profile_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeProfile implements ProfileRepository {
  _FakeProfile(this.phone);

  final String phone;
  String? saved;

  @override
  Future<UserProfile> fetchProfile() async => UserProfile(
    name: 'Mahmoud',
    city: 'Mansoura',
    phone: phone,
    avatar: 'assets/images/avatar.png',
    entries: const <ProfileEntry>[],
  );

  @override
  Future<void> savePhone(String value) async => saved = value;
}

class _FakeCheckout implements CheckoutRepository {
  bool placed = false;
  String sentRestaurantId = '';

  @override
  Future<CheckoutOptions> options() async =>
      const CheckoutOptions(payments: <PaymentMethod>[]);

  @override
  Future<String> placeOrder({
    required List<PlaceOrderLine> lines,
    String restaurantId = '',
  }) async {
    placed = true;
    sentRestaurantId = restaurantId;
    return '1900';
  }

  @override
  Future<void> addPaymentMethod({required String brand, String last4 = ''}) async {}

  @override
  Future<void> renamePaymentMethod(String id, String brand) async {}

  @override
  Future<void> setDefaultPaymentMethod(String id) async {}

  @override
  Future<void> deletePaymentMethod(String id) async {}
}

ProviderContainer _container(String phone, _FakeCheckout checkout) {
  return ProviderContainer(
    overrides: [
      profileRepositoryProvider.overrideWithValue(_FakeProfile(phone)),
      profileProvider.overrideWith(
        (Ref ref) async => UserProfile(
          name: 'Mahmoud',
          city: 'Mansoura',
          phone: phone,
          avatar: 'assets/images/avatar.png',
          entries: const <ProfileEntry>[],
        ),
      ),
      checkoutRepositoryProvider.overrideWithValue(checkout),
    ],
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues(<String, Object>{});

  test('an order without a phone stops before it reaches the API', () async {
    final _FakeCheckout checkout = _FakeCheckout();
    final ProviderContainer container = _container('', checkout);
    addTearDown(container.dispose);

    final String? number = await container
        .read(checkoutControllerProvider.notifier)
        .place(lines: const <PlaceOrderLine>[]);

    expect(number, isNull);
    expect(checkout.placed, isFalse);
    expect(container.read(checkoutControllerProvider).needsPhone, isTrue);
    expect(container.read(checkoutControllerProvider).error, isNotNull);
  });

  test('a saved phone lets the order through', () async {
    final _FakeCheckout checkout = _FakeCheckout();
    final ProviderContainer container = _container('01012345678', checkout);
    addTearDown(container.dispose);

    final String? number = await container
        .read(checkoutControllerProvider.notifier)
        .place(lines: const <PlaceOrderLine>[]);

    expect(number, '1900');
    expect(checkout.placed, isTrue);
    expect(container.read(checkoutControllerProvider).needsPhone, isFalse);
  });
}
