// Appliance's corners are the theme's: its moulded radii by default, an
// app's drawn as given, read by every part, eased across with the theme.
// ignore_for_file: deprecated_member_use, deprecated_member_use_from_same_package
import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'palettes.dart';

import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:ui_core/ui_core.dart';

const _rounder = RawShapeScheme(
  corners: RawCornerScale(
    extraSmall: 5,
    small: 8,
    medium: 10,
    large: 14,
    extraLarge: 18,
  ),
);

List<double> _radii(ApplianceThemeData t) => [
  t.radiusSmallKey,
  t.radiusKey,
  t.radiusWell,
  t.radiusTrough,
  t.radiusPanel,
  t.radiusLid,
];

double _faceRadius(WidgetTester tester, Finder part) => tester
    .widgetList<ApplianceSurface>(
      find.descendant(of: part, matching: find.byType(ApplianceSurface)),
    )
    .first
    .decoration
    .radius
    .topLeft
    .x;

void main() {
  test("the default corners are Appliance's own, in every palette", () {
    for (final p in appliancePalettes) {
      for (final b in Brightness.values) {
        final t = paletteNamed(p.id).theme(b);
        expect(t.shapeScheme, ApplianceThemeData.defaultShapeScheme);
        expect(_radii(t), [6, 10, 10, 12, 14, 16]);
      }
    }
    final own = ApplianceThemeData.from(
      brightness: Brightness.dark,
      signal: const Color(0xFF4FD1C5),
    );
    expect(own.shapeScheme, ApplianceThemeData.defaultShapeScheme);
    expect(_radii(own), [6, 10, 10, 12, 14, 16]);
  });

  test("an app's corners are drawn as given", () {
    const own = RawShapeScheme(
      corners: RawCornerScale(
        style: RawCornerStyle.bevel,
        extraSmall: 20,
        small: 40,
        medium: 0,
        large: 1,
        extraLarge: 99,
      ),
      stroke: 3,
      depth: 2,
    );
    final t = ApplianceThemeData.light().copyWith(shapeScheme: own);
    expect(t.shapeScheme, own);
    expect(_radii(t), [20, 40, 40, 0, 1, 99]);
    // The constructor takes them as given too, not only copyWith.
    final made = ApplianceThemeData(
      colors: warm.colors(Brightness.light),
      shapeScheme: const RawShapeScheme(
        corners: RawCornerScale(
          extraSmall: 0,
          small: 0,
          medium: 0,
          large: 0,
          extraLarge: 0,
        ),
      ),
    );
    expect(_radii(made), [0, 0, 0, 0, 0, 0]);
  });

  test(
    "Appliance's own corners lie in its ranges; three times them do not",
    () {
      const ranges = ApplianceThemeData.shapeRanges;
      expect(ranges.contains(ApplianceThemeData.defaultShapeScheme), isTrue);
      final three = ApplianceThemeData.defaultShapeScheme.copyWith(
        corners: ApplianceThemeData.defaultShapeScheme.corners.scaled(3),
      );
      expect(ranges.contains(three), isFalse);
      expect(_radii(ApplianceThemeData.light().copyWith(shapeScheme: three)), [
        18,
        30,
        30,
        36,
        42,
        48,
      ]);
    },
  );

  test('copyWith, lerp, == and hashCode see the corners', () {
    final a = ApplianceThemeData.light();
    final b = a.copyWith(shapeScheme: _rounder);
    expect(b.radiusKey, 8);
    expect(ApplianceThemeData.lerp(a, b, 0.5).radiusKey, 9);
    expect(a == b, isFalse);
    expect(b, a.copyWith(shapeScheme: _rounder));
    expect(b.hashCode, a.copyWith(shapeScheme: _rounder).hashCode);
  });

  testWidgets("the parts draw the theme's corners", (tester) async {
    final t = ApplianceThemeData.light().copyWith(shapeScheme: _rounder);
    Future<void> show(Widget part) async {
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, app) => ApplianceHost(
            light: t,
            brightness: Brightness.light,
            child: app!,
          ),
          home: Center(child: SizedBox(width: 300, child: part)),
        ),
      );
      await tester.pumpAndSettle();
    }

    await show(ApplianceButton(onPressed: () {}, child: const Text('Save')));
    expect(_faceRadius(tester, find.byType(ApplianceButton)), 8);
    await show(const AppliancePanel(child: SizedBox(height: 40)));
    expect(_faceRadius(tester, find.byType(AppliancePanel)), 14);
    await show(
      ApplianceCheckbox(value: true, semanticLabel: 'Gift', onChanged: (_) {}),
    );
    expect(_faceRadius(tester, find.byType(ApplianceCheckbox)), 5);
  });
}
