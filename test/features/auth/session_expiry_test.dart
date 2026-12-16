import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:madar_food/app.dart';
import 'package:madar_food/core/di/repository_providers.dart';
import 'package:madar_food/core/network/api_client.dart';
import 'package:madar_food/core/session/auth_token_holder.dart';
import 'package:madar_food/features/auth/presentation/pages/login_page.dart';
import 'package:madar_food/features/auth/presentation/state/auth_providers.dart';
import 'package:madar_food/features/cart/domain/cart_state.dart';
import 'package:madar_food/features/cart/presentation/state/cart_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _refused = 'The session has expired, sign in again';

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 150));

/// A saved session whose token the API no longer accepts.
void _saveStaleSession() {
  SharedPreferences.setMockInitialValues(<String, Object>{
    'onboarding_seen': true,
    'session_token': 'stale-token',
    'session_user': jsonEncode(<String, String>{
      'name': 'Amine',
      'email': 'amine@madar.food',
      'phone': '+213 550 12 34 56',
    }),
  });
}

ApiClient _refusingClient(AuthTokenHolder holder) {
  return ApiClient(
    tokenHolder: holder,
    baseUrl: 'https://api.test/api',
    client: MockClient((http.Request request) async {
      if (!request.url.path.contains('/me')) {
        return http.Response(jsonEncode(<String, Object>{}), 200);
      }
      return http.Response(
        jsonEncode(<String, Object>{
          'error': <String, String>{'code': 'token_expired', 'message': _refused},
        }),
        401,
      );
    }),
  );
}

/// The test font is wider than DM Sans, so text rows can report an overflow
/// that the real app does not have. This test is about which screen opens.
void _ignoreOverflow() {
  final FlutterExceptionHandler? original = FlutterError.onError;
  FlutterError.onError = (FlutterErrorDetails details) {
    if (details.exceptionAsString().contains('overflowed')) {
      return;
    }
    original?.call(details);
  };
  addTearDown(() => FlutterError.onError = original);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a token the API refuses ends the session, and the cart stops loading',
      () async {
    _saveStaleSession();
    final AuthTokenHolder holder = AuthTokenHolder();
    final ProviderContainer container = ProviderContainer(
      overrides: [
        authTokenHolderProvider.overrideWithValue(holder),
        apiClientProvider.overrideWithValue(_refusingClient(holder)),
      ],
    );
    addTearDown(container.dispose);

    container.read(authControllerProvider);
    await _settle();
    expect(container.read(authControllerProvider).isSignedIn, isTrue);

    // The screens watch the cart, so the rebuild after the session ends runs
    // while it is watched, the way it does in the app.
    final ProviderSubscription<AsyncValue<CartState>> sub = container.listen(
      cartProvider,
      (AsyncValue<CartState>? was, AsyncValue<CartState> now) {},
    );
    addTearDown(sub.close);
    await _settle();

    expect(container.read(cartProvider).isLoading, isFalse);
    expect(container.read(authControllerProvider).isSignedIn, isFalse);
    expect(holder.token, isNull);
  });

  testWidgets('a session the API refuses opens the sign in screen', (
    WidgetTester tester,
  ) async {
    _saveStaleSession();
    _ignoreOverflow();
    final AuthTokenHolder holder = AuthTokenHolder();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authTokenHolderProvider.overrideWithValue(holder),
          apiClientProvider.overrideWithValue(_refusingClient(holder)),
        ],
        child: const MadarFoodApp(),
      ),
    );
    // The splash holds for a moment, then opens the app on the saved session.
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.text('Loading from the server...'), findsNothing);
  });

  testWidgets('a session the API accepts stays in the app', (
    WidgetTester tester,
  ) async {
    _saveStaleSession();
    _ignoreOverflow();
    final AuthTokenHolder holder = AuthTokenHolder();
    final ApiClient client = ApiClient(
      tokenHolder: holder,
      baseUrl: 'https://api.test/api',
      client: MockClient(
        (http.Request request) async => http.Response(
          jsonEncode(<String, Object>{'data': <String, Object>{}}),
          200,
        ),
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authTokenHolderProvider.overrideWithValue(holder),
          apiClientProvider.overrideWithValue(client),
        ],
        child: const MadarFoodApp(),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsNothing);
    expect(holder.token, 'stale-token');
  });
}
