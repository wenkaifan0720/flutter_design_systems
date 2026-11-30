/// The palette swatch: edged on every ground by day and by night, an icon's
/// size where it stands, quiet to a screen reader beside its name.
library;

import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:flutter_test/flutter_test.dart';

import 'palette_fixtures.dart';

import 'package:fluent2_design_ui/fluent2_design_ui.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

Widget _app(Widget child, Brightness brightness) => MaterialApp(
  debugShowCheckedModeBanner: false,
  builder: (context, route) =>
      Fluent2Host(brightness: brightness, child: route!),
  home: Builder(
    builder: (context) => ColoredBox(
      color: context.fluent2Theme.background,
      child: Align(alignment: Alignment.topLeft, child: child),
    ),
  ),
);

void main() {
  for (final palette in testPalettes) {
    for (final brightness in Brightness.values) {
      test('${palette.label} by ${brightness.name}: the edge stands 3:1 from '
          'every ground a choice sits on', () {
        final t = testTheme(palette.id, brightness);
        final grounds = <String, Color>{
          'background': t.background,
          'neutralBackground1': t.colors.neutralBackground1,
          'neutralBackground2': t.colors.neutralBackground2,
          'neutralBackground3': t.colors.neutralBackground3,
          'neutralBackground1Selected': t.colors.neutralBackground1Selected,
        };
        for (final MapEntry(:key, :value) in grounds.entries) {
          expect(
            _contrast(t.edge, value),
            greaterThanOrEqualTo(3),
            reason: 'edge on $key',
          );
        }
      });
    }
  }

  testWidgets('it paints the palette as the theme shows it, edged in the '
      'accessible stroke', (tester) async {
    for (final brightness in Brightness.values) {
      final palette = testPalettes[2];
      await tester.pumpWidget(_app(Fluent2PaletteSwatch(palette), brightness));
      // The host eases a change of brightness.
      await tester.pumpAndSettle();
      final edge = Fluent2ThemeData.lapis(brightness).edge;
      final swatches = palette.swatchesFor(brightness);
      expect(
        find.descendant(
          of: find.byType(Fluent2PaletteSwatch),
          matching: find.byType(CustomPaint),
        ),
        paints
          ..rrect(color: swatches.last)
          ..circle(color: swatches.first)
          ..rrect(color: edge, style: PaintingStyle.stroke),
      );
    }
  });

  testWidgets('it takes the size of an icon where it stands', (tester) async {
    final palette = testPalettes.first;
    await tester.pumpWidget(
      _app(
        IconTheme(
          data: const IconThemeData(size: 16),
          child: Fluent2PaletteSwatch(palette),
        ),
        Brightness.light,
      ),
    );
    expect(
      tester.getSize(find.byType(Fluent2PaletteSwatch)),
      const Size(16, 16),
    );
    await tester.pumpWidget(
      _app(Fluent2PaletteSwatch(palette, size: 32), Brightness.light),
    );
    expect(
      tester.getSize(find.byType(Fluent2PaletteSwatch)),
      const Size(32, 32),
    );
  });

  testWidgets('a screen reader hears the name beside it, not the swatch', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final palette = testPalettes.first;
    await tester.pumpWidget(
      _app(
        Fluent2RadioGroup<RawNamedPalette>(
          label: 'Palette',
          value: palette,
          onChanged: (_) {},
          options: [
            for (final p in testPalettes)
              Fluent2Radio(p, p.label, secondary: Fluent2PaletteSwatch(p)),
          ],
        ),
        Brightness.dark,
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.bySemanticsLabel(palette.label), findsOneWidget);
    await tester.pumpWidget(
      _app(
        Fluent2PaletteSwatch(palette, semanticLabel: palette.label),
        Brightness.light,
      ),
    );
    expect(find.bySemanticsLabel(palette.label), findsOneWidget);
    handle.dispose();
  });
}
