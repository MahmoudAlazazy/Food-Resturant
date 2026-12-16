import '../../domain/entities/checkout_options.dart';
import '../../domain/entities/delivery_address.dart';
import '../../domain/entities/payment_method.dart';

abstract final class LocalCheckoutData {
  static const CheckoutOptions options = CheckoutOptions(
    addresses: <DeliveryAddress>[
      DeliveryAddress(
        id: 'home',
        label: 'Home',
        line: '12 Rue Didouche Mourad',
        city: 'Algiers',
        isDefault: true,
      ),
      DeliveryAddress(
        id: 'work',
        label: 'Work',
        line: '4 Boulevard Mohamed V',
        city: 'Algiers',
        isDefault: false,
      ),
    ],
    payments: <PaymentMethod>[
      PaymentMethod(id: 'card-1', brand: 'Visa', last4: '4242', isDefault: true),
      PaymentMethod(
        id: 'cash',
        brand: 'Cash on delivery',
        last4: '',
        isDefault: false,
      ),
    ],
  );
}
