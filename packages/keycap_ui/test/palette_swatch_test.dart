/// KeycapPaletteSwatch: a key's square banded in each colourway's keys,
/// edged in the supporting ink so it keeps its edge on every ground, by day
/// and by night.
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:keycap_ui/keycap_ui.dart';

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
      localizationsDelegates: const [
        RawWidgetsLocalizations.delegate,
        DefaultMaterialLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      builder: (context, route) =>
          KeycapTheme(data: KeycapThemeData.of(brightness), child: route!),
      home: Material(
        child: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: SizedBox(width: 320, child: child),
          ),
        ),
      ),
    );

void main() {
  test("the edge stands 3:1 or more on every ground a picker stands on, in "
      "each colourway by day and by night", () {
    final faults = <String>[];
    for (final p in testPalettes) {
      for (final b in Brightness.values) {
        final c = testTheme(p.id, b).colors;
        for (final (name, ground) in [
          ('case', c.background),
          ('well', c.well),
          ('page', c.page),
          ('chosen row', c.pageSelected),
          ('panel', c.panel),
        ]) {
          final r = _contrast(c.textMuted, ground);
          if (r < 3) {
            faults.add('${p.id} ${b.name} $name ${r.toStringAsFixed(2)}');
          }
        }
      }
    }
    expect(faults, isEmpty);
  });

  testWidgets("it bands the colourway's keys, edged in the supporting ink", (
    tester,
  ) async {
    final way = testPalettes.first;
    for (final b in Brightness.values) {
      await tester.pumpWidget(_app(KeycapPaletteSwatch(way), brightness: b));
      await tester.pumpAndSettle();
      final bands = tester
          .widgetList<ColoredBox>(
            find.descendant(
              of: find.byType(KeycapPaletteSwatch),
              matching: find.byType(ColoredBox),
            ),
          )
          .map((box) => box.color)
          .toList();
      expect(bands, way.swatchesFor(b));
      final edge = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(KeycapPaletteSwatch),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect(
        ((edge.decoration as BoxDecoration).border! as Border).top.color,
        KeycapThemeData.of(b).colors.textMuted,
      );
    }
  });

  testWidgets("it takes an icon's size where it stands, or the size given", (
    tester,
  ) async {
    final way = testPalettes.last;
    await tester.pumpWidget(
      _app(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconTheme.merge(
              data: const IconThemeData(size: 18),
              child: KeycapPaletteSwatch(way, key: const ValueKey('18')),
            ),
            KeycapPaletteSwatch(way, size: 16, key: const ValueKey('16')),
          ],
        ),
      ),
    );
    expect(
      tester.getSize(find.byKey(const ValueKey('18'))),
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
    final way = testPalettes.first;
    await tester.pumpWidget(
      _app(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            KeycapPaletteSwatch(way),
            KeycapPaletteSwatch(way, semanticLabel: 'Its keys'),
          ],
        ),
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Its keys')),
      isSemantics(label: 'Its keys', isImage: true),
    );
    h.dispose();
  });

  testWidgets('a list of the colourways leads each row with its swatch', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        KeycapListGroup(
          header: const Text('Colourway'),
          children: [
            for (final p in testPalettes)
              KeycapListTile(
                leading: KeycapPaletteSwatch(p),
                title: Text(p.label),
                selected: p == testPalettes.first,
                onTap: () {},
              ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    for (final p in testPalettes) {
      final name = tester.getRect(find.text(p.label));
      final swatch = tester.getRect(
        find.byWidgetPredicate(
          (w) => w is KeycapPaletteSwatch && identical(w.palette, p),
        ),
      );
      expect(swatch.right, lessThan(name.left), reason: p.id);
      // Centred on its row, as an icon in the leading slot is.
      final row = tester.getRect(
        find.ancestor(
          of: find.text(p.label),
          matching: find.byType(KeycapListTile),
        ),
      );
      expect(
        (swatch.center.dy - row.center.dy).abs(),
        lessThan(1),
        reason: p.id,
      );
    }
  });
}
