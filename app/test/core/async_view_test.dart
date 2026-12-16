import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:madar_food/core/errors/app_failure.dart';
import 'package:madar_food/core/widgets/app_frame.dart';
import 'package:madar_food/core/widgets/async_view.dart';
import 'package:material_ui/material_ui.dart';

Widget host(Widget child) =>
    MaterialApp(home: Scaffold(body: child));

void main() {
  group('AsyncView', () {
    testWidgets('shows a loading caption while the request runs', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        host(
          AsyncView<int>(
            value: const AsyncValue<int>.loading(),
            builder: (int data) => Text('value $data'),
          ),
        ),
      );

      expect(find.text('Loading from the server...'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows the data once the request lands', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        host(
          AsyncView<int>(
            value: const AsyncValue<int>.data(7),
            builder: (int data) => Text('value $data'),
          ),
        ),
      );

      expect(find.text('value 7'), findsOneWidget);
    });

    testWidgets('shows the message and retries instead of a dead end', (
      WidgetTester tester,
    ) async {
      int retries = 0;
      await tester.pumpWidget(
        host(
          AsyncView<int>(
            value: const AsyncValue<int>.error(
              DataFailure('We could not reach the server.'),
              StackTrace.empty,
            ),
            onRetry: () => retries++,
            builder: (int data) => Text('value $data'),
          ),
        ),
      );

      expect(find.text('We could not reach the server.'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);

      await tester.tap(find.text('Try again'));
      await tester.pump();

      expect(retries, 1);
    });

    testWidgets('hides the retry button when the caller has no retry', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        host(
          AsyncView<int>(
            value: const AsyncValue<int>.error(
              DataFailure('Nope'),
              StackTrace.empty,
            ),
            builder: (int data) => Text('value $data'),
          ),
        ),
      );

      expect(find.text('Nope'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
    });
  });

  group('AppFrame', () {
    testWidgets('keeps the app at phone width on a desktop window', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1280, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const MaterialApp(
          home: AppFrame(
            child: ColoredBox(
              color: Color(0xFF101010),
              child: SizedBox.expand(key: Key('content')),
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byKey(const Key('content'))).width, AppFrame.maxWidth);
    });

    testWidgets('takes the full width on a phone window', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const MaterialApp(
          home: AppFrame(
            child: ColoredBox(
              color: Color(0xFF101010),
              child: SizedBox.expand(key: Key('content')),
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byKey(const Key('content'))).width, 390);
    });
  });
}
