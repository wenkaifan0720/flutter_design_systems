/// FrostedPaletteSwatch: each palette's colours in one split disc, ringed in
/// the quieter ink so it keeps its edge on every ground, by day and by night.
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:flutter_test/flutter_test.dart';

import 'palette_fixtures.dart';

import 'package:frosted_ui/frosted_ui.dart';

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
          FrostedHost(brightness: brightness, child: route!),
      home: FrostedScaffold(body: Center(child: child)),
    );

void main() {
  test("the ring stands 3:1 or more on every ground a picker stands on, in "
      "each palette by day and by night", () {
    final faults = <String>[];
    for (final p in testPalettes) {
      for (final b in Brightness.values) {
        final s = testTheme(p.id, b).colorScheme;
        for (final (name, ground) in [
          ('background', s.background),
          ('surface', s.surface),
          ('surfaceAlt', s.surfaceAlt),
        ]) {
          final r = _contrast(s.textSecondary, ground);
          if (r < 3) {
            faults.add('${p.id} ${b.name} $name ${r.toStringAsFixed(2)}');
          }
        }
      }
    }
    expect(faults, isEmpty);
  });

  testWidgets('it paints the act on top, the canvas, then the ring', (
    tester,
  ) async {
    final opal = testPalettes.first;
    for (final b in Brightness.values) {
      await tester.pumpWidget(_app(FrostedPaletteSwatch(opal), brightness: b));
      await tester.pumpAndSettle();
      final colours = opal.swatchesFor(b);
      final ring = testTheme(opal.id, b).colorScheme.textSecondary;
      expect(
        find.byType(FrostedPaletteSwatch),
        paints
          ..arc(color: colours.first)
          ..arc(color: colours.last)
          ..circle(color: ring, style: PaintingStyle.stroke),
      );
    }
  });

  testWidgets("it takes an icon's size where it stands, or the size given", (
    tester,
  ) async {
    final quartz = testPalettes[1];
    await tester.pumpWidget(
      _app(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FrostedPaletteSwatch(quartz, key: const ValueKey('icon')),
            IconTheme.merge(
              data: const IconThemeData(size: 18),
              child: FrostedPaletteSwatch(quartz, key: const ValueKey('menu')),
            ),
            FrostedPaletteSwatch(quartz, size: 16, key: const ValueKey('16')),
          ],
        ),
      ),
    );
    expect(
      tester.getSize(find.byKey(const ValueKey('icon'))),
      const Size(24, 24),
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
    final jade = testPalettes[4];
    await tester.pumpWidget(
      _app(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FrostedPaletteSwatch(jade),
            FrostedPaletteSwatch(jade, semanticLabel: 'Jade colours'),
          ],
        ),
      ),
    );
    expect(find.bySemanticsLabel('Jade colours'), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Jade colours')),
      isSemantics(label: 'Jade colours', isImage: true),
    );
    h.dispose();
  });

  testWidgets('a radio of the palettes shows each swatch beside its name', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        SizedBox(
          width: 360,
          child: FrostedRadioGroup<String>(
            labelText: 'Palette',
            value: 'opal',
            onChanged: (_) {},
            options: [
              for (final p in testPalettes)
                FrostedRadio(p.id, p.label, suffix: FrostedPaletteSwatch(p)),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(FrostedPaletteSwatch), findsNWidgets(6));
    final name = tester.getRect(find.text('Garnet'));
    final swatch = tester.getRect(find.byType(FrostedPaletteSwatch).at(2));
    expect(swatch.left, greaterThanOrEqualTo(name.right));
    // Beside the name's line, as the radio sets a suffix.
    expect(swatch.center.dy, moreOrLessEquals(name.center.dy, epsilon: 2));
  });
}
