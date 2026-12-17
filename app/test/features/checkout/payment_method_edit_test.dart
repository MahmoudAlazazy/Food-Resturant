import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:madar_food/core/errors/app_failure.dart';
import 'package:madar_food/core/network/api_client.dart';
import 'package:madar_food/features/checkout/data/repositories/api_checkout_repository.dart';
import 'package:madar_food/features/checkout/presentation/state/checkout_providers.dart';
import 'package:madar_food/features/checkout/presentation/state/payment_methods_providers.dart';

ApiClient _client(Future<http.Response> Function(http.Request) handler) =>
    ApiClient(client: MockClient(handler), baseUrl: 'https://api.test/api');

void main() {
  test('renaming a card sends only the new name', () async {
    final ApiCheckoutRepository repository = ApiCheckoutRepository(
      _client((http.Request request) async {
        expect(request.method, 'PATCH');
        expect(request.url.path, '/api/user/payment-methods/card-2');
        expect(request.body, '{"brand":"Visa work"}');
        return http.Response('{"data":{}}', 200);
      }),
    );

    await repository.renamePaymentMethod('card-2', 'Visa work');
  });

  test('making a card the default sends the flag', () async {
    final ApiCheckoutRepository repository = ApiCheckoutRepository(
      _client((http.Request request) async {
        expect(request.method, 'PATCH');
        expect(request.url.path, '/api/user/payment-methods/card-2');
        expect(request.body, '{"isDefault":true}');
        return http.Response('{"data":{}}', 200);
      }),
    );

    await repository.setDefaultPaymentMethod('card-2');
  });

  test('deleting a card removes it on the server', () async {
    final ApiCheckoutRepository repository = ApiCheckoutRepository(
      _client((http.Request request) async {
        expect(request.method, 'DELETE');
        expect(request.url.path, '/api/user/payment-methods/card-2');
        return http.Response('{"data":{}}', 200);
      }),
    );

    await repository.deletePaymentMethod('card-2');
  });

  test('a refused delete surfaces the API message', () async {
    final ProviderContainer container = ProviderContainer(
      overrides: [
        checkoutRepositoryProvider.overrideWith(
          (Ref ref) => ApiCheckoutRepository(
            _client(
              (http.Request request) async => http.Response(
                '{"error":{"code":"payment_method_not_found",'
                '"message":"No card with id card-9"}}',
                404,
              ),
            ),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    final bool removed = await container
        .read(paymentMethodEditProvider.notifier)
        .remove('card-9');

    expect(removed, isFalse);
    expect(
      container.read(paymentMethodEditProvider).error,
      'No card with id card-9',
    );
    expect(
      container.read(paymentMethodEditProvider).busy,
      isFalse,
    );
  });

  test('an unknown failure still leaves a message to show', () async {
    final ApiCheckoutRepository repository = ApiCheckoutRepository(
      _client((http.Request request) async => http.Response('', 500)),
    );

    expect(
      repository.renamePaymentMethod('card-1', 'Visa'),
      throwsA(isA<DataFailure>()),
    );
  });
}
