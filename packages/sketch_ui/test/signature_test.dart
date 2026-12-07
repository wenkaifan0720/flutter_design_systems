// 2.0's signature elements: the pen a line is drawn with, the paper a page
// stands on, the hatch's patterns, the bowing of a long line and a raised
// part's drawn shadow. Untouched, each is the 0.3 look.
import 'dart:ui' show PathMetric;

import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';

import 'support/host.dart';

class _HatchProbe extends CustomPainter {
  const _HatchProbe(this.hatch);

  final SketchHatch hatch;

  @override
  void paint(Canvas canvas, Size size) => hatch.paint(
    canvas,
    Offset.zero & size,
    seed: 7,
    gap: 4,
    width: 1,
    color: const Color(0xFF000000),
  );

  @override
  bool shouldRepaint(_HatchProbe old) => old.hatch != hatch;
}

double _length(Path p) =>
    p.computeMetrics().fold(0, (sum, PathMetric m) => sum + m.length);

void main() {
  test('untouched, the theme is the 0.3 look', () {
    final theme = SketchThemeData.light();
    expect(theme.pen, SketchPen.pencil);
    expect(theme.paper, SketchPaper.plain);
    expect(theme.shadow, isNull);
    expect(theme.effects.hatch, SketchHatch.dense);
    expect(theme.effects.bowing, 0);
  });

  test('copyWith, lerp and == carry the pen, the paper and the shadow', () {
    final a = SketchThemeData.light();
    final b = a.copyWith(
      pen: SketchPen.marker,
      paper: const SketchPaper.grid(),
      shadow: const SketchShadow(),
    );
    expect(b == a, isFalse);
    expect(b.pen, SketchPen.marker);
    expect(b.paper, const SketchPaper.grid());
    expect(b.shadow, const SketchShadow());
    final end = SketchThemeData.lerp(a, b, 1);
    expect(end.pen, SketchPen.marker);
    expect(end.shadow, const SketchShadow());
    expect(SketchThemeData.lerp(a, b, 0).shadow, isNull);
    final mid = SketchThemeData.lerp(a, b, 0.5);
    expect(mid.pen.weight, closeTo((1 + SketchPen.marker.weight) / 2, 1e-9));
  });

  testWidgets("a pen's weight scales a frame's line", (tester) async {
    Future<void> frame(SketchPen pen) => tester.pumpWidget(
      CustomPaint(
        size: const Size(120, 48),
        painter: SketchDecorationPainter(
          decoration: const SketchDecoration(
            edge: Color(0xFF000000),
            stroke: 1.5,
          ),
          seed: 3,
          textDirection: TextDirection.ltr,
          pen: pen,
        ),
      ),
    );
    await frame(SketchPen.pencil);
    expect(find.byType(CustomPaint), paints..path(strokeWidth: 1.5));
    expect(find.byType(CustomPaint), isNot(paints..path(strokeWidth: 3)));
    await frame(const SketchPen(weight: 2));
    expect(find.byType(CustomPaint), paints..path(strokeWidth: 3));
  });

  testWidgets("a part's frame draws with the theme's pen", (tester) async {
    await pumpSketch(
      tester,
      Center(
        child: SketchButton(onPressed: () {}, child: const Text('Save')),
      ),
      theme: SketchThemeData.light().copyWith(pen: SketchPen.marker),
    );
    final painters = tester
        .widgetList<CustomPaint>(
          find.descendant(
            of: find.byType(SketchButton),
            matching: find.byType(CustomPaint),
          ),
        )
        .map((p) => p.painter)
        .whereType<SketchDecorationPainter>();
    expect(painters, isNotEmpty);
    expect(painters.every((p) => p.pen == SketchPen.marker), isTrue);
  });

  test("a dashed pen's line is broken into its dashes", () {
    final line = Path()
      ..moveTo(0, 0)
      ..lineTo(100, 0);
    final dashed = SketchPen.dashPath(line, const [10, 10]);
    expect(dashed.computeMetrics().length, 5);
    expect(_length(dashed), closeTo(50, 0.01));
  });

  testWidgets('a cross-hatch lays a second set of strokes', (tester) async {
    Future<void> probe(SketchHatch hatch) => tester.pumpWidget(
      CustomPaint(size: const Size(60, 40), painter: _HatchProbe(hatch)),
    );
    await probe(SketchHatch.dense);
    expect(find.byType(CustomPaint), paintsExactlyCountTimes(#drawPath, 1));
    await probe(const SketchHatch(pattern: SketchHatchPattern.crossHatch));
    expect(find.byType(CustomPaint), paintsExactlyCountTimes(#drawPath, 2));
    await probe(SketchHatch.flat);
    expect(find.byType(CustomPaint), paintsExactlyCountTimes(#drawPath, 0));
  });

  test("bowing curves a box's sides; none leaves them as drawn", () {
    const rect = Rect.fromLTWH(0, 0, 240, 120);
    Path box(double bowing) =>
        SketchPencil.box(11, rect, wobble: 0, overshoot: 0, bowing: bowing);
    expect(_length(box(0)), closeTo(720, 0.01));
    expect(_length(box(1)), greaterThan(720.05));
  });

  testWidgets('a ruled sheet prints its lines behind a page', (tester) async {
    const page = SizedBox(
      height: 400,
      child: SketchScreen(scroll: false, body: SizedBox.shrink()),
    );
    await pumpSketch(tester, page);
    expect(find.byType(SketchScreen), isNot(paints..line()));
    await pumpSketch(
      tester,
      page,
      theme: SketchThemeData.light().copyWith(
        paper: const SketchPaper.ruled(lineColor: Color(0xFF123456)),
      ),
    );
    expect(
      find.byType(SketchScreen),
      paints..line(color: const Color(0xFF123456)),
    );
  });

  testWidgets("a page's body starts past a ruled sheet's margin line", (
    tester,
  ) async {
    const key = Key('body');
    const page = SizedBox(
      height: 400,
      child: SketchScreen(
        scroll: false,
        body: SizedBox(key: key, width: double.infinity, height: 10),
      ),
    );
    final ruled = SketchThemeData.light().copyWith(
      paper: const SketchPaper.ruled(margin: 64),
    );
    await pumpSketch(tester, page);
    final plain = tester.getRect(find.byKey(key));
    await pumpSketch(tester, page, theme: ruled);
    final rect = tester.getRect(find.byKey(key));
    final sheet = tester.getRect(find.byType(SketchScreen));
    expect(rect.left - sheet.left, 64 + SketchSpacing.medium);
    expect(rect.right, plain.right);
    await pumpSketch(tester, page, theme: ruled, direction: TextDirection.rtl);
    final rtl = tester.getRect(find.byKey(key));
    expect(sheet.right - rtl.right, 64 + SketchSpacing.medium);
    expect(rtl.left - sheet.left, sheet.right - plain.right);
  });

  testWidgets('a raised part casts its drawn shadow toward the inline end', (
    tester,
  ) async {
    const ink = Color(0xFF654321);
    const card = Center(
      child: SizedBox(
        width: 200,
        height: 100,
        child: SketchCard(child: SizedBox.expand()),
      ),
    );
    await pumpSketch(tester, card);
    expect(find.byType(SketchCard), isNot(paints..path(color: ink)));
    final theme = SketchThemeData.light().copyWith(
      shadow: const SketchShadow(offset: Offset(6, 6), color: ink),
    );
    await pumpSketch(tester, card, theme: theme);
    expect(
      find.byType(SketchCard),
      paints..path(color: ink, includes: const [Offset(203, 50)]),
    );
    await pumpSketch(tester, card, theme: theme, direction: TextDirection.rtl);
    expect(
      find.byType(SketchCard),
      paints..path(color: ink, includes: const [Offset(-3, 50)]),
    );
  });
}
