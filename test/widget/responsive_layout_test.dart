import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nusa_kantin/main.dart';
import 'package:nusa_kantin/ui/menu/widgets/menu_detail.dart';
import 'package:nusa_kantin/ui/menu/widgets/menu_grid.dart';
import 'package:nusa_kantin/ui/menu/widgets/menu_list.dart';

Future<void> buka(WidgetTester tester, Size size, {double skala = 1}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  tester.platformDispatcher.textScaleFactorTestValue = skala;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(const NusaKantinApp());
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('HP memakai NavigationBar dan daftar', (tester) async {
    await buka(tester, const Size(390, 844));
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.byType(MenuList), findsOneWidget);
  });

  testWidgets('Tablet memakai NavigationRail, grid, dan detail', (tester) async {
    await buka(tester, const Size(1024, 768));
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byType(MenuGrid), findsOneWidget);
    expect(find.byType(MenuDetail), findsOneWidget);
  });

  for (final size in const [Size(360, 800), Size(800, 360), Size(600, 960), Size(1280, 800)]) {
    testWidgets('Tanpa overflow di $size dengan teks 200%', (tester) async {
      await buka(tester, size, skala: 2);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byIcon(Icons.receipt_long_outlined));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
