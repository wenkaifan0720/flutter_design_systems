// A part's own corners: Lacquer takes one step on all four (uniform), from
// square to the medium step, and keeps the part's own otherwise.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';
// The parts' own drawing, to read the outline a part was given.
// ignore: implementation_imports
import 'package:lacquer_ui/src/lacquer/internal/corners.dart';
// ignore: implementation_imports
import 'package:lacquer_ui/src/lacquer/internal/plate.dart';

double _radius(ShapeBorder shape, {bool end = false}) {
  final r = (shape as RawCornerBorder).borderRadius.resolve(TextDirection.ltr);
  return end ? r.bottomRight.x : r.topLeft.x;
}

void main() {
  final theme = LacquerThemeData.preset('noire', Brightness.dark);

  test('Lacquer lets one step through on all four corners', () {
    expect(
      LacquerThemeData.shapeLimits.cornerFreedom,
      RawCornerFreedom.uniform,
    );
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

  test('a pill is held to the medium step', () {
    final shape = lacquerShape(
      theme,
      RawCorner.small,
      corners: const RawCorners.all(RawCorner.full),
    );
    expect(_radius(shape), 12);
  });

  test("corners that differ keep the part's own", () {
    final shape = lacquerShape(
      theme,
      RawCorner.small,
      corners: const RawCorners(topStart: RawCorner.none),
    );
    expect(_radius(shape), 2);
    expect(_radius(shape, end: true), 2);
  });

  testWidgets("a button draws its style's corners", (tester) async {
    await tester.pumpWidget(
      MaterialApp(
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
        .whereType<PlatePainter>();
    expect(plates, isNotEmpty);
    expect(_radius(plates.first.plate.shape), 0);
  });
}
