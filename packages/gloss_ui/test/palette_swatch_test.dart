/// GlossPaletteSwatch: each palette's gel as a bead in a dish of its page,
/// ringed in the quieter ink so it keeps its edge on every ground, by day and
/// by night.
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';

import 'palette_fixtures.dart';

double _luminance(Color c) {
  double ch(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
}

double _contrast(Color a, Color b) {
  final x = _luminance(a), y = _luminance(b);
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

Widget _app(Widget child, {Brightness brightness = Brightness.light}) =>
    MaterialApp(
      debugShowCheckedModeBanner: false,
      builder: (context, route) =>
          GlossTheme(data: testTheme('jade', brightness), child: route!),
      home: Center(child: child),
    );

void main() {
  test("the ring stands 3:1 or more on every ground a picker stands on, in "
      "each palette by day and by night", () {
    final faults = <String>[];
    for (final p in testPalettes) {
      for (final b in Brightness.values) {
        final c = testTheme(p.id, b).colors;
        for (final (name, ground) in [
          ('page', c.page),
          ('well', c.well),
          ('pearl top', c.pearlTop),
          ('pearl foot', c.pearlBottom),
          ('porcelain', GlossFace.porcelain(c).middle),
          ('bar', c.barMiddle),
        ]) {
          final r = _contrast(c.inkSecondary, ground);
          if (r < 3) {
            faults.add('${p.id} ${b.name} $name ${r.toStringAsFixed(2)}');
          }
        }
      }
    }
    expect(faults, isEmpty);
  });

  testWidgets('it sets the gel in a dish of the page, ringed in the quieter '
      'ink', (tester) async {
    final jade = testPalettes.first;
    for (final b in Brightness.values) {
      await tester.pumpWidget(_app(GlossPaletteSwatch(jade), brightness: b));
      await tester.pumpAndSettle();
      final dish = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(GlossPaletteSwatch),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      final shape = dish.decoration as ShapeDecoration;
      expect(shape.color, jade.swatchesFor(b)[1]);
      expect(
        (shape.shape as CircleBorder).side.color,
        testTheme('jade', b).colors.inkSecondary,
      );
      final bead = tester.widget<GlossSurface>(
        find.descendant(
          of: find.byType(GlossPaletteSwatch),
          matching: find.byType(GlossSurface),
        ),
      );
      expect(bead.face.middle, jade.swatchesFor(b).first);
    }
  });

  testWidgets("it takes an icon's size where it stands, or the size given", (
    tester,
  ) async {
    final rose = testPalettes[4];
    await tester.pumpWidget(
      _app(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GlossPaletteSwatch(rose, key: const ValueKey('icon')),
            IconTheme.merge(
              data: const IconThemeData(size: 18),
              child: GlossPaletteSwatch(rose, key: const ValueKey('menu')),
            ),
            GlossPaletteSwatch(rose, size: 16, key: const ValueKey('16')),
          ],
        ),
      ),
    );
    // Gloss's own icon size where it stands (20).
    final iconSize = IconTheme.of(
      tester.element(find.byKey(const ValueKey('icon'))),
    ).size!;
    expect(iconSize, 20);
    expect(
      tester.getSize(find.byKey(const ValueKey('icon'))),
      Size.square(iconSize),
    );
    expect(
      tester.getSize(find.byKey(const ValueKey('menu'))),
      const Size(18, 18),
    );
    expect(
      tester.getSize(find.byKey(const ValueKey('16'))),
      const Size(16, 16),
    );
  });

  testWidgets('it is left out of the semantics tree unless given a label', (
    tester,
  ) async {
    final h = tester.ensureSemantics();
    final teal = testPalettes.last;
    await tester.pumpWidget(
      _app(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GlossPaletteSwatch(teal),
            GlossPaletteSwatch(teal, semanticLabel: 'Teal colours'),
          ],
        ),
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Teal colours')),
      isSemantics(label: 'Teal colours', isImage: true),
    );
    h.dispose();
  });

  testWidgets('a radio of the palettes shows each swatch after its name', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        SizedBox(
          width: 360,
          child: GlossRadioGroup<RawNamedPalette>(
            options: testPalettes,
            groupValue: testPalettes.first,
            labelOf: (p) => p.label,
            trailingOf: (p) => GlossPaletteSwatch(p),
            onChanged: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(GlossPaletteSwatch), findsNWidgets(testPalettes.length));
    for (final p in testPalettes) {
      final name = tester.getRect(find.text(p.label));
      final swatch = tester.getRect(
        find.byWidgetPredicate(
          (w) => w is GlossPaletteSwatch && identical(w.palette, p),
        ),
      );
      expect(swatch.left, greaterThan(name.right), reason: p.id);
      expect(
        (swatch.center.dy - name.center.dy).abs(),
        lessThan(1.5),
        reason: p.id,
      );
    }
  });
}
