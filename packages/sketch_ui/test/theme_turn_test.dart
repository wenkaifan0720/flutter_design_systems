// Night to day (and day to night) turns on one frame, the page and every
// part on it together: from the first frame after the change the paper,
// the words and the parts' frames are the new theme's, so no frame shows
// the words on a paper of their own grey. A change of palette keeps its
// calm spring, and every part's frame moves with the page, frame by frame,
// with no spring of its own behind it. The page had lerped through a
// mid-grey (words near 1:1 on it about 0.2 to 0.6 s in) while each part's
// frame ran a spring of its own after the theme's, light only about 1.5 s
// in.
import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';

Widget _app(Brightness brightness, RawNamedPalette palette) => MaterialApp(
  debugShowCheckedModeBanner: false,
  home: SketchHost(
    brightness: brightness,
    palette: palette,
    child: Builder(
      builder: (context) => ColoredBox(
        color: SketchTheme.of(context).colors.paper,
        child: const Center(child: SketchCard(child: Text('Reading now'))),
      ),
    ),
  ),
);

SketchThemeData _theme(WidgetTester tester) =>
    SketchTheme.of(tester.element(find.text('Reading now')));

// The ink the card's frame draws this frame.
SketchInk _card(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(
    find
        .descendant(
          of: find.byType(SketchCard),
          matching: find.byWidgetPredicate(
            (w) => w is CustomPaint && w.painter is SketchInkPainter,
          ),
        )
        .first,
  );
  return (paint.painter! as SketchInkPainter).ink;
}

double _contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (x > y ? x + 0.05 : y + 0.05) / (x > y ? y + 0.05 : x + 0.05);
}

void main() {
  final blue = SketchThemeData.palettes.first;
  final sepia = SketchThemeData.palettes.firstWhere((p) => p.id == 'sepia');

  for (final (from, to) in [
    (Brightness.dark, Brightness.light),
    (Brightness.light, Brightness.dark),
  ]) {
    testWidgets('${from.name} to ${to.name} turns on one frame, page and '
        'parts', (tester) async {
      await tester.pumpWidget(_app(from, blue));
      await tester.pumpAndSettle();
      await tester.pumpWidget(_app(to, blue));
      final frames = <(SketchColors, SketchInk)>[];
      for (var frame = 0; frame < 40; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        frames.add((_theme(tester).colors, _card(tester)));
      }
      await tester.pumpAndSettle();
      final want = _theme(tester).colors;
      final card = _card(tester);
      expect(want.brightness, to);
      for (final (frame, (colors, ink)) in frames.indexed) {
        expect(colors.paper, want.paper, reason: 'the paper at frame $frame');
        expect(colors.ink, want.ink, reason: 'the words at frame $frame');
        expect(
          _contrast(colors.ink, colors.paper),
          greaterThanOrEqualTo(4.5),
          reason: 'frame $frame',
        );
        expect(ink.fill, card.fill, reason: 'the card at frame $frame');
        expect(ink.edge, card.edge, reason: 'its line at frame $frame');
      }
    });
  }

  testWidgets('a new palette keeps its spring, the parts on its timing', (
    tester,
  ) async {
    await tester.pumpWidget(_app(Brightness.light, blue));
    await tester.pumpAndSettle();
    await tester.pumpWidget(_app(Brightness.light, sepia));
    final start = SketchThemeData.preset(blue.id, Brightness.light).colors;
    final end = SketchThemeData.preset(sepia.id, Brightness.light).colors;
    var between = 0;
    for (var frame = 0; frame < 120; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
      final colors = _theme(tester).colors;
      if (colors.accent != start.accent && colors.accent != end.accent) {
        between++;
      }
      // The card's frame is drawn in the page's theme of this frame.
      expect(_card(tester).fill, colors.raised, reason: 'frame $frame');
      expect(_card(tester).edge, colors.pencil, reason: 'frame $frame');
    }
    expect(between, greaterThan(3), reason: 'the palette moves on a spring');
    await tester.pumpAndSettle();
    expect(_theme(tester).colors.accent, end.accent);
  });
}
