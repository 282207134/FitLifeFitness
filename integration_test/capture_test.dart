import 'dart:convert';
import 'dart:ui' as ui;

import 'package:fitlife_fitness/app.dart';
import 'package:fitlife_fitness/design/board.dart';
import 'package:fitlife_fitness/flow/screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Reserve a class through the normal home flow', (tester) async {
    final catalog = await BoardCatalog.load();
    await tester.pumpWidget(FitLifeApp(catalog: catalog, initialRoute: 'home'));
    await tester.pumpAndSettle();

    await tester.tap(_button('Browse features'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gym and reservations'));
    await tester.pumpAndSettle();
    for (final label in [
      'View schedule',
      'Sunday',
      'Reserve',
      'PayPal',
      'Continue',
      'Confirm reservation',
    ]) {
      await tester.tap(_button(label));
      await tester.pumpAndSettle();
    }
    expect(find.text('Demo reservation confirmed'), findsOneWidget);
    expect(find.textContaining('Payment selection: PayPal'), findsOneWidget);
  });

  testWidgets('Capture all 102 Pixso screen states on Android', (tester) async {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    final catalog = await BoardCatalog.load();
    final screenshots = <String, String>{};

    for (final edition in Edition.values) {
      for (final route in catalog.routes) {
        await tester.pumpWidget(
          FitLifeApp(
            key: ValueKey((edition, route)),
            catalog: catalog,
            initialRoute: route,
            edition: edition,
            capture: true,
          ),
        );
        final finder = find.byKey(screenshotBoardKey);
        final context = tester.element(finder);
        final assets = catalog
            .screen(route, edition)
            .layers
            .map((layer) => layer.asset)
            .whereType<String>()
            .toSet();
        await Future.wait(
          assets.map((asset) => precacheImage(AssetImage(asset), context)),
        );
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: '${edition.name}/$route',
        );
        final board = tester.renderObject<RenderRepaintBoundary>(finder);
        final image = await board.toImage(pixelRatio: 1.5);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        expect(png, isNotNull);
        screenshots['${edition.name}/$route'] = base64Encode(
          png!.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes),
        );
        image.dispose();
        debugPrint('Captured ${edition.name}/$route');
      }
    }
    binding.reportData = {'screenshots': screenshots};
  }, timeout: const Timeout(Duration(minutes: 8)));
}

Finder _button(String label) => find.byWidgetPredicate(
  (widget) =>
      widget is Semantics &&
      widget.properties.button == true &&
      widget.properties.label == label,
);
