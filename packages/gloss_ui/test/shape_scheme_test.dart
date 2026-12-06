// Gloss's corners an app can change: its five steps, each held to a band
// where it still reads as moulded porcelain; keys stay pills.
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'palette_fixtures.dart';

RawShapeScheme _scheme({
  RawCornerStyle style = RawCornerStyle.round,
  double extraSmall = 7,
  double small = 12,
  double medium = 16,
  double large = 18,
  double extraLarge = 24,
  double? stroke,
  double? depth,
}) => RawShapeScheme(
  corners: RawCornerScale(
    style: style,
    extraSmall: extraSmall,
    small: small,
    medium: medium,
    large: large,
    extraLarge: extraLarge,
  ),
  stroke: stroke,
  depth: depth,
);

List<double> _steps(RawShapeScheme s) => [
  s.corners.extraSmall,
  s.corners.small,
  s.corners.medium,
  s.corners.large,
  s.corners.extraLarge,
];

// The corner of the first glazed surface under [of].
double? _radius(WidgetTester tester, Finder of) {
  final surface = find
      .descendant(
        of: of,
        matching: find.byWidgetPredicate(
          (w) => w is GlossSurface || w is AnimatedGlossSurface,
        ),
      )
      .first;
  final w = tester.widget(surface);
  return w is GlossSurface
      ? w.decoration.radius
      : (w as AnimatedGlossSurface).decoration.radius;
}

void main() {
  setUpAll(glossLoadFonts);

  test("Gloss's own scheme: round corners of 7, 12, 16, 18 and 24, no stroke, no depth", () {
    final s = GlossThemeData.jade(Brightness.light).shapeScheme;
    expect(s, GlossThemeData.defaultShapeScheme);
    expect(s.corners.style, RawCornerStyle.round);
    expect(_steps(s), [7, 12, 16, 18, 24]);
    expect(s.stroke, isNull);
    expect(s.depth, isNull);
    for (final p in testPalettes) {
      for (final b in Brightness.values) {
        expect(testTheme(p.id, b).shapeScheme, s, reason: p.id);
      }
    }
  });

  test('an app can make the corners square or increase every radius', () {
    final low = GlossThemeData.jade(Brightness.light)
        .copyWith(
          shapeScheme: _scheme(
            extraSmall: 0,
            small: 0,
            medium: 0,
            large: 0,
            extraLarge: 0,
          ),
        )
        .shapeScheme;
    expect(_steps(low), [0, 0, 0, 0, 0]);
    final high = GlossThemeData(
      colors: const GlossColors.light(),
      shapeScheme: _scheme(
        extraSmall: 99,
        small: 99,
        medium: 99,
        large: 99,
        extraLarge: 99,
      ),
    ).shapeScheme;
    expect(_steps(high), [99, 99, 99, 99, 99]);
  });

  test('scaling preserves each requested radius', () {
    final s = GlossThemeData.jade(Brightness.light)
        .copyWith(
          shapeScheme: GlossThemeData.defaultShapeScheme.copyWith(
            corners: GlossThemeData.defaultShapeScheme.corners.scaled(3),
          ),
        )
        .shapeScheme;
    expect(_steps(s), [21, 36, 48, 54, 72]);
  });

  test('corner style, stroke and depth are preserved', () {
    for (final style in RawCornerStyle.values) {
      final s = GlossThemeData(
        colors: const GlossColors.light(),
        shapeScheme: _scheme(style: style, stroke: 2, depth: 1.25),
      ).shapeScheme;
      expect(s.corners.style, style, reason: style.name);
      expect(s.stroke, 2);
      expect(s.depth, 1.25);
    }
  });

  test('a scheme inside the bands is kept as given', () {
    final s = GlossThemeData(
      colors: const GlossColors.light(),
      shapeScheme: _scheme(small: 9, medium: 20, large: 14),
    ).shapeScheme;
    expect(_steps(s), [7, 9, 20, 14, 24]);
  });

  test('the theme lerps its scheme and compares by it', () {
    final a = GlossThemeData.jade(Brightness.light);
    final b = a.copyWith(shapeScheme: _scheme(medium: 22));
    expect(a == b, isFalse);
    expect(a.hashCode == b.hashCode, isFalse);
    expect(GlossThemeData.lerp(a, b, 0.5).shapeScheme.corners.medium, 19);
    expect(a.copyWith(), a);
  });

  testWidgets("each part takes its step from the theme's scheme", (
    tester,
  ) async {
    Future<Map<String, double?>> radii(RawShapeScheme? scheme) async {
      await tester.pumpWidget(
        MaterialApp(
          home: GlossTheme(
            data: GlossThemeData(
              colors: const GlossColors.light(),
              shapeScheme: scheme,
            ),
            child: Center(
              child: SizedBox(
                width: 320,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const GlossWell(
                      key: Key('well'),
                      children: [GlossListTile(title: Text('Basil'))],
                    ),
                    const GlossCard(
                      key: Key('card'),
                      child: SizedBox(height: 40),
                    ),
                    const GlossTextField(key: Key('field'), hintText: 'Name'),
                    GlossButton.filled(
                      key: const Key('key'),
                      onPressed: () {},
                      child: const Text('Save'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      return {
        for (final k in ['well', 'card', 'field', 'key'])
          k: _radius(tester, find.byKey(Key(k))),
      };
    }

    expect(await radii(null), {
      'well': 16,
      'card': 18,
      'field': 12,
      'key': null,
    });
    expect(await radii(_scheme(small: 8, medium: 12, large: 14)), {
      'well': 12,
      'card': 14,
      'field': 8,
      'key': null,
    });
    expect(await radii(_scheme(small: 99, medium: 99, large: 99)), {
      'well': 99,
      'card': 99,
      'field': 99,
      'key': null,
    });
  });
}
