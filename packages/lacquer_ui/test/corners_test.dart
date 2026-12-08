// A part's own corners: each corner a style names is drawn as given, a
// style's shape draws as given, and the scheme is never held to a band.
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_parts.dart';

import 'palettes.dart';
import 'support/plain_page.dart';

// The parts' own drawing, to read the outline a part was given.
// ignore: implementation_imports
// ignore: implementation_imports

double _radius(ShapeBorder shape, {bool end = false}) {
  final r = (shape as RawCornerBorder).borderRadius.resolve(TextDirection.ltr);
  return end ? r.bottomRight.x : r.topLeft.x;
}

void main() {
  final theme = lacquerPreset('noire', Brightness.dark);

  test("a scheme outside Lacquer's ranges is taken as given", () {
    const wide = RawShapeScheme(corners: RawCornerScale(medium: 40));
    expect(
      LacquerThemeData.shapeRanges.contains(
        LacquerThemeData.defaultShapeScheme,
      ),
      isTrue,
    );
    expect(LacquerThemeData.shapeRanges.contains(wide), isFalse);
    final drawn = LacquerThemeData(
      colors: LacquerColors.dark,
      shapeScheme: wide,
    );
    expect(drawn.shapeScheme.corners.radius(RawCorner.medium), 40);
  });

  test('a part keeps its own step with no override', () {
    expect(_radius(lacquerShape(theme, RawCorner.small)), 2);
  });

  test('one step on all four corners is taken', () {
    final square = lacquerShape(
      theme,
      RawCorner.small,
      corners: const RawCorners.all(RawCorner.none),
    );
    expect(_radius(square), 0);
    expect(_radius(square, end: true), 0);
    final medium = lacquerShape(
      theme,
      RawCorner.small,
      corners: const RawCorners.all(RawCorner.medium),
    );
    expect(_radius(medium), 12);
  });

  test('a pill is taken', () {
    expect(
      lacquerCorners(RawCorner.small, const RawCorners.all(RawCorner.full)),
      const RawCorners.all(RawCorner.full),
    );
  });

  test('corners that differ are drawn as given', () {
    final shape = lacquerShape(
      theme,
      RawCorner.small,
      corners: const RawCorners(topStart: RawCorner.none),
    );
    expect(_radius(shape), 0);
    expect(_radius(shape, end: true), 2);
  });

  test("a style's shape and radii draw as given", () {
    const pill = StadiumBorder(side: BorderSide(width: 3));
    expect(lacquerShape(theme, RawCorner.small, shape: pill), pill);
    final radii = lacquerShape(
      theme,
      RawCorner.small,
      borderRadius: const BorderRadius.only(topLeft: Radius.circular(20)),
    );
    expect(_radius(radii), 20);
    expect(_radius(radii, end: true), 0);
  });

  testWidgets("a button draws its style's corners", (tester) async {
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: lacquerPages,
        home: LacquerTheme(
          data: theme,
          child: Center(
            child: LacquerButton(
              style: const LacquerStyle(
                corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.none)),
              ),
              onPressed: () {},
              child: const Text('Keep'),
            ),
          ),
        ),
      ),
    );
    final plates = tester
        .widgetList<CustomPaint>(
          find.descendant(
            of: find.byType(LacquerButton),
            matching: find.byType(CustomPaint),
          ),
        )
        .map((p) => p.painter)
        .whereType<LacquerPlatePainter>();
    expect(plates, isNotEmpty);
    expect(_radius(plates.first.plate.shape), 0);
  });
}
