import 'package:flutter_test/flutter_test.dart';
import 'package:madar_food/core/constants/app_strings.dart';
import 'package:madar_food/features/checkout/presentation/widgets/place_order_button.dart';
import 'package:material_ui/material_ui.dart';

Widget _screen({required String? missing, required VoidCallback onPlace}) {
  return MaterialApp(
    home: Scaffold(
      body: PlaceOrderButton(missing: missing, busy: false, onPlace: onPlace),
    ),
  );
}

void main() {
  testWidgets('an inactive pill says what is missing instead of ordering', (
    WidgetTester tester,
  ) async {
    int placed = 0;
    await tester.pumpWidget(
      _screen(
        missing: AppStrings.addressRequiredForOrder,
        onPlace: () => placed += 1,
      ),
    );

    await tester.tap(find.text(AppStrings.placeOrder));
    await tester.pump();

    expect(placed, 0);
    expect(find.text(AppStrings.addressRequiredForOrder), findsOneWidget);
  });

  testWidgets('a ready checkout places the order on the first tap', (
    WidgetTester tester,
  ) async {
    int placed = 0;
    await tester.pumpWidget(_screen(missing: null, onPlace: () => placed += 1));

    await tester.tap(find.text(AppStrings.placeOrder));
    await tester.pump();

    expect(placed, 1);
    expect(find.text(AppStrings.addressRequiredForOrder), findsNothing);
  });

  testWidgets('the reminder goes away once the missing part is chosen', (
    WidgetTester tester,
  ) async {
    int placed = 0;
    await tester.pumpWidget(
      _screen(
        missing: AppStrings.paymentRequiredForOrder,
        onPlace: () => placed += 1,
      ),
    );
    await tester.tap(find.text(AppStrings.placeOrder));
    await tester.pump();
    expect(find.text(AppStrings.paymentRequiredForOrder), findsOneWidget);

    await tester.pumpWidget(_screen(missing: null, onPlace: () => placed += 1));
    await tester.pump();

    expect(find.text(AppStrings.paymentRequiredForOrder), findsNothing);
  });
}
