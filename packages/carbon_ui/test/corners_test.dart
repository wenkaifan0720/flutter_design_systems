// A part's own corners (ui_core 0.8.7): Carbon takes a step for each
// corner, so a card (square by default) can round its two top corners
// while its foot stays square; the shape stays the same right to left; a
// scale an app opens inside Carbon's ranges gives each step; and a part
// with no override keeps its own.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core/ui_core.dart';

const _topRound = RawStyle(
  corners: WidgetStatePropertyAll(
    RawCorners(topStart: RawCorner.full, topEnd: RawCorner.full),
  ),
);

const _topRounder = RawStyle(
  corners: WidgetStatePropertyAll(
    RawCorners(
      topStart: RawCorner.large,
      topEnd: RawCorner.large,
      bottomStart: RawCorner.extraSmall,
      bottomEnd: RawCorner.extraSmall,
    ),
  ),
);

const _opened = RawShapeScheme(
  corners: RawCornerScale(
    extraSmall: 4,
    small: 6,
    medium: 8,
    large: 12,
    extraLarge: 16,
  ),
  stroke: 1.5,
  depth: 0,
);

Future<BorderRadius> _radiiOf(
  WidgetTester tester, {
  RawStyle? style,
  TextDirection direction = TextDirection.ltr,
  RawShapeScheme? shapes,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, app) => CarbonHost(
        theme: shapes == null
            ? null
            : CarbonThemeData.light().copyWith(shapes: shapes),
        child: Directionality(textDirection: direction, child: app!),
      ),
      home: CarbonScreen(
        body: CarbonCard(style: style, child: const Text('A card')),
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
  return tester
      .widget<CarbonFrame>(
        find
            .descendant(
              of: find.byType(CarbonCard),
              matching: find.byType(CarbonFrame),
            )
            .first,
      )
      .decoration
      .radii
      .resolve(direction);
}

void main() {
  testWidgets('a card keeps its own square corners with no override', (
    tester,
  ) async {
    expect(await _radiiOf(tester), BorderRadius.zero);
  });

  testWidgets('the two top corners round alike, the foot stays square', (
    tester,
  ) async {
    final r = await _radiiOf(tester, style: _topRound);
    expect(r.topLeft.x, greaterThan(0));
    expect(r.topRight, r.topLeft);
    expect(r.bottomLeft, Radius.zero);
    expect(r.bottomRight, Radius.zero);
  });

  testWidgets('right to left the shape is the same', (tester) async {
    final r = await _radiiOf(
      tester,
      style: _topRound,
      direction: TextDirection.rtl,
    );
    expect(r.topRight.x, greaterThan(0));
    expect(r.topLeft, r.topRight);
    expect(r.bottomLeft, Radius.zero);
    expect(r.bottomRight, Radius.zero);
  });

  testWidgets('an opened scale gives each corner its step', (tester) async {
    final r = await _radiiOf(tester, style: _topRounder, shapes: _opened);
    expect(r.topLeft, const Radius.circular(12));
    expect(r.topRight, const Radius.circular(12));
    expect(r.bottomLeft, const Radius.circular(4));
    expect(r.bottomRight, const Radius.circular(4));
  });

  test("Carbon's own scheme stands inside its ranges", () {
    expect(CarbonShapes.shapeRanges.describe(CarbonShapes.scheme), isEmpty);
  });

  test('the opened scale stands inside those ranges', () {
    final c = _opened.corners;
    final l = CarbonShapes.shapeRanges;
    expect(l.extraSmall.contains(c.extraSmall), isTrue);
    expect(l.small.contains(c.small), isTrue);
    expect(l.medium.contains(c.medium), isTrue);
    expect(l.large.contains(c.large), isTrue);
    expect(l.extraLarge.contains(c.extraLarge), isTrue);
  });
}
