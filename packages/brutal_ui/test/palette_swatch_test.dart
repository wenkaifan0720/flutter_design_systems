// A palette's swatch: its colours as stripes in one square, by day or by
// night; ruled in the ink of the words beside it on any ground; the size of
// an icon where it stands; silent unless given a label.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:flutter_test/flutter_test.dart';

import 'palettes.dart';

Future<void> _show(
  WidgetTester tester,
  Widget child, {
  Brightness brightness = Brightness.light,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, app) =>
          BrutalHost(brightness: brightness, child: app!),
      home: Center(child: child),
    ),
  );
  await tester.pumpAndSettle();
}

List<Color> _stripes(WidgetTester tester, Finder swatch) => [
  for (final e
      in find
          .descendant(of: swatch, matching: find.byType(ColoredBox))
          .evaluate())
    (e.widget as ColoredBox).color,
];

Color _rule(WidgetTester tester, Finder swatch) {
  final box = tester.widget<DecoratedBox>(
    find.descendant(of: swatch, matching: find.byType(DecoratedBox)).first,
  );
  return ((box.decoration as BoxDecoration).border! as Border).top.color;
}

void main() {
  final zine = [for (final p in brutalPalettes) p.named]
      .firstWhere((p) => p.id == 'zine');

  for (final brightness in Brightness.values) {
    testWidgets('its colours are stripes, start to end, ruled in ink, '
        '${brightness.name}', (tester) async {
      await _show(tester, BrutalPaletteSwatch(zine), brightness: brightness);
      final swatch = find.byType(BrutalPaletteSwatch);
      expect(_stripes(tester, swatch), zine.swatchesFor(brightness));
      final ink = BrutalTheme.of(tester.element(swatch)).colors.foreground;
      expect(_rule(tester, swatch), ink);
    });
  }

  testWidgets('a palette by night shows its night colours by day too', (
    tester,
  ) async {
    await _show(tester, BrutalPaletteSwatch(zine, brightness: Brightness.dark));
    expect(
      _stripes(tester, find.byType(BrutalPaletteSwatch)),
      zine.darkSwatches,
    );
  });

  testWidgets('on an inked ground it is ruled in the ink that ground gives '
      'its words', (tester) async {
    await _show(
      tester,
      IconTheme(
        data: const IconThemeData(color: Color(0xFFFFFFFF)),
        child: BrutalPaletteSwatch(
          [for (final p in brutalPalettes) p.named].first,
        ),
      ),
    );
    expect(
      _rule(tester, find.byType(BrutalPaletteSwatch)),
      const Color(0xFFFFFFFF),
    );
  });

  testWidgets('it takes the size of an icon where it stands', (tester) async {
    await _show(tester, BrutalPaletteSwatch(zine));
    final glyph =
        IconTheme.of(tester.element(find.byType(BrutalPaletteSwatch))).size ??
        24;
    expect(
      tester.getSize(find.byType(BrutalPaletteSwatch)),
      Size.square(glyph),
    );
    await _show(
      tester,
      IconTheme(
        data: const IconThemeData(size: 18),
        child: BrutalPaletteSwatch(zine),
      ),
    );
    expect(
      tester.getSize(find.byType(BrutalPaletteSwatch)),
      const Size(18, 18),
    );
    await _show(tester, BrutalPaletteSwatch(zine, size: 32));
    expect(
      tester.getSize(find.byType(BrutalPaletteSwatch)),
      const Size(32, 32),
    );
  });

  testWidgets('right to left, its stripes run from the right', (tester) async {
    await _show(
      tester,
      Directionality(
        textDirection: TextDirection.rtl,
        child: BrutalPaletteSwatch(zine, size: 30),
      ),
    );
    final stripes = find.descendant(
      of: find.byType(BrutalPaletteSwatch),
      matching: find.byType(ColoredBox),
    );
    expect(
      tester.getRect(stripes.first).left,
      greaterThan(tester.getRect(stripes.last).left),
    );
  });

  testWidgets('it is silent unless given a label', (tester) async {
    final semantics = tester.ensureSemantics();
    await _show(
      tester,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          BrutalPaletteSwatch(zine),
          BrutalPaletteSwatch(zine, semanticLabel: 'Zine colours'),
        ],
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Zine colours')),
      isSemantics(label: 'Zine colours', isImage: true),
    );
    expect(
      tester.getSemantics(find.byType(BrutalPaletteSwatch).first).label,
      isNot(contains('Zine')),
    );
    semantics.dispose();
  });
}
