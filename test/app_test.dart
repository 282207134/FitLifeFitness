import 'package:fitlife_fitness/app.dart';
import 'package:fitlife_fitness/design/board.dart';
import 'package:fitlife_fitness/flow/screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Catalog contains all source screens with usable dimensions', (
    tester,
  ) async {
    final catalog = (await tester.runAsync(BoardCatalog.load))!;
    expect(catalog.routes.length, 51);
    for (final route in catalog.routes) {
      for (final edition in Edition.values) {
        final board = catalog.screen(route, edition);
        expect(
          board.size,
          const Size(375, 812),
          reason: '${edition.name}/$route',
        );
        expect(board.layers, isNotEmpty);
      }
    }
  });

  testWidgets('First launch and both home tabs use app navigation', (
    tester,
  ) async {
    final catalog = (await tester.runAsync(BoardCatalog.load))!;
    await tester.pumpWidget(FitLifeApp(catalog: catalog));
    await tester.pump(const Duration(milliseconds: 1300));
    expect(find.text('Workout From Home', findRichText: true), findsOneWidget);
    await tester.tap(_button('Skip'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNWidgets(2));

    await tester.enterText(find.byType(TextField).at(0), 'demo@fitlife.app');
    await tester.pump();
    await tester.tap(find.byType(TextField).at(1));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(1), 'sample123');
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byType(TextField).at(0)).controller?.text,
      'demo@fitlife.app',
    );
    expect(
      tester.widget<TextField>(find.byType(TextField).at(1)).controller?.text,
      'sample123',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await tester.tap(_button('Sign in'));
    await tester.pumpAndSettle();
    expect(
      find.text('Verify your identity', findRichText: true),
      findsOneWidget,
      reason: tester
          .widgetList<Text>(find.byType(Text))
          .map((text) => text.data ?? text.textSpan?.toPlainText())
          .join(' | '),
    );
    expect(find.byKey(screenshotBoardKey), findsOneWidget);

    await tester.pumpWidget(
      FitLifeApp(
        key: const ValueKey('home'),
        catalog: catalog,
        initialRoute: 'home',
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(_button('Trainers'));
    await tester.pumpAndSettle();
    expect(find.text('Popular Trainer', findRichText: true), findsOneWidget);
    await tester.tap(_button('My Workouts'));
    await tester.pumpAndSettle();
    expect(find.text('Running Sets', findRichText: true), findsOneWidget);
  });
}

Finder _button(String label) => find.byWidgetPredicate(
  (widget) =>
      widget is Semantics &&
      widget.properties.button == true &&
      widget.properties.label == label,
);
