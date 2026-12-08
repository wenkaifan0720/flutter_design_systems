// A part's own corners (ui_core 0.8.7): Sketch takes a step for each
// corner, so a card (square by default) can round its two top corners
// while its foot stays square; the shape stays the same right to left; a
// scale an app opens inside Sketch's ranges gives each step; and a part
// with no override keeps its own.
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'support/plain_page.dart';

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
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: sketchPages,
      builder: (context, app) => SketchHost(
        theme: shapes == null
            ? null
            : SketchThemeData.light().copyWith(shapes: shapes),
        child: Directionality(textDirection: direction, child: app!),
      ),
      home: SketchScreen(
        body: SketchCard(style: style, child: const Text('A card')),
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
  return tester
      .widget<SketchFrame>(
        find
            .descendant(
              of: find.byType(SketchCard),
              matching: find.byType(SketchFrame),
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

  test("Sketch's own scheme stands inside its ranges", () {
    expect(SketchShapes.shapeRanges.describe(SketchShapes.scheme), isEmpty);
  });

  test('the opened scale stands inside those ranges', () {
    final c = _opened.corners;
    final l = SketchShapes.shapeRanges;
    expect(l.extraSmall.contains(c.extraSmall), isTrue);
    expect(l.small.contains(c.small), isTrue);
    expect(l.medium.contains(c.medium), isTrue);
    expect(l.large.contains(c.large), isTrue);
    expect(l.extraLarge.contains(c.extraLarge), isTrue);
  });
}
