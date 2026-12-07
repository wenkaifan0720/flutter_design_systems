// StudioPaletteSwatch (2b): a palette as a settings choice shows it, by day
// and by night: its lamp lit on a plate of its metal, edged in the groove,
// at its size, silent to a screen reader beside the row that names it.
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core/ui_core.dart';

final _teal = (
  StudioThemeData.from(
    indicator: const Color(0xFF2CD4C0),
    finish: const Color(0xFF7FA8AC),
  ),
  StudioThemeData.from(
    indicator: const Color(0xFF2CD4C0),
    finish: const Color(0xFF7FA8AC),
    brightness: Brightness.dark,
  ),
);

final _palette = RawNamedPalette(
  id: 'teal',
  label: 'Teal',
  swatches: [_teal.$1.colors.indicator, _teal.$1.colors.panel],
  darkSwatches: [_teal.$2.colors.indicator, _teal.$2.colors.panel],
);

Widget _on(Brightness brightness, Widget child) => Directionality(
  textDirection: TextDirection.ltr,
  child: StudioTheme(
    data: brightness == Brightness.dark
        ? StudioThemeData.dark()
        : StudioThemeData.light(),
    child: Center(child: child),
  ),
);

void main() {
  for (final brightness in Brightness.values) {
    testWidgets(
      'a lamp on its metal, edged, at its size (${brightness.name})',
      (tester) async {
        await tester.pumpWidget(
          _on(brightness, StudioPaletteSwatch(palette: _palette)),
        );
        final swatch = find.byType(StudioPaletteSwatch);
        expect(tester.getSize(swatch), StudioPaletteSwatch.size);
        final shown = _palette.swatchesFor(brightness);
        expect(
          tester
              .widget<StudioLamp>(
                find.descendant(of: swatch, matching: find.byType(StudioLamp)),
              )
              .color,
          shown.first,
        );
        final plate = tester.widget<StudioSurface>(
          find.descendant(of: swatch, matching: find.byType(StudioSurface)),
        );
        expect(plate.decoration.fill, shown.last);
        expect(plate.decoration.depth, StudioDepth.raised);
        // Edged in the theme's groove, painted over the plate, so a metal as
        // pale or as dark as the panel still stands apart from it.
        final c = StudioTheme.of(tester.element(swatch)).colors;
        final edge = tester
            .widgetList<DecoratedBox>(
              find.descendant(of: swatch, matching: find.byType(DecoratedBox)),
            )
            .firstWhere((b) => b.position == DecorationPosition.foreground);
        expect(
          ((edge.decoration as BoxDecoration).border! as Border).top.color,
          c.groove,
        );
        expect(c.groove, isNot(c.panel));
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('it shows the face asked, whatever the theme', (tester) async {
    await tester.pumpWidget(
      _on(
        Brightness.light,
        StudioPaletteSwatch(palette: _palette, brightness: Brightness.dark),
      ),
    );
    expect(
      tester.widget<StudioLamp>(find.byType(StudioLamp)).color,
      _teal.$2.colors.indicator,
    );
  });

  testWidgets('silent to a screen reader: the row names the palette', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var palette = _palette;
    await tester.pumpWidget(
      _on(
        Brightness.light,
        StatefulBuilder(
          builder: (context, setState) => StudioRadioGroup<RawNamedPalette>(
            options: [_palette],
            value: palette,
            labelOf: (p) => p.label,
            secondaryOf: (p) => StudioPaletteSwatch(palette: p),
            onChanged: (p) => setState(() => palette = p),
          ),
        ),
      ),
    );
    expect(find.bySemanticsLabel('Teal'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(StudioPaletteSwatch),
        matching: find.byType(ExcludeSemantics),
      ),
      findsOneWidget,
    );
    semantics.dispose();
  });
}
