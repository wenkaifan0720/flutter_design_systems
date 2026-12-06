/// The palette swatch: painted as the theme shows it, an icon's size where
/// it stands, quiet to a screen reader beside its name.
library;

import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawNamedPalette;

import 'palette_fixtures.dart';

import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
          label: const Text('Palette'),
          value: palette,
          onChanged: (_) {},
          options: [
            for (final p in testPalettes)
              Fluent2Radio(
                p,
                Text(p.label),
                secondary: Fluent2PaletteSwatch(p),
              ),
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
