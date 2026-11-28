import 'dart:io';

import 'package:dementia_care/data/sample/sample_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

void main() {
  const List<String> portraits = <String>[
    portraitDaughter,
    portraitSon,
    portraitGrandson,
    portraitWife,
    portraitHusband,
  ];
  const List<int> pngSignature = <int>[137, 80, 78, 71, 13, 10, 26, 10];

  testWidgets('Who Is This requests bundled portrait paths', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(tester);
    GoRouter.of(
      tester.element(find.byType(Scaffold).first),
    ).go('/patient/game/who_is_this');
    await tester.pumpAndSettle();

    final Finder images = find.byWidgetPredicate(
      (Widget widget) => widget is Image && widget.image is AssetImage,
    );
    expect(images, findsWidgets);
    for (final Image image in tester.widgetList<Image>(images)) {
      final String path = (image.image as AssetImage).assetName;
      expect(portraits, contains(path));
    }
  });

  test('bundled portraits are real PNG files', () async {
    for (final String path in portraits) {
      final List<int> bytes = await File(path).readAsBytes();
      expect(bytes.length, greaterThan(1000), reason: path);
      expect(bytes.sublist(0, 8), pngSignature, reason: path);
    }
  });
}
