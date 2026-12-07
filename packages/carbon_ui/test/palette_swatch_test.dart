// CarbonPaletteSwatch: a palette as a settings choice shows it. Its squares
// (Carbon's corners) are edged in the theme's border-strong-01, 3:1 or more
// on the background and on layer-01, so the background's own square shows;
// it shows the palette's primary, strong border and background in order, is
// 56 by 16 and says nothing.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'support/host.dart';
import 'palettes.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  for (final brightness in Brightness.values) {
    for (final palette in inkPalettes) {
      testWidgets('${palette.id} by ${brightness.name}: edged 3:1 or more on '
          'every ground, its inks in order', (t) async {
        final c = inkColors(palette.id, brightness);
        for (final ground in [c.background, c.layer01]) {
          expect(
            _contrast(c.borderStrong01, ground),
            greaterThanOrEqualTo(3),
            reason: 'edge on $ground',
          );
        }
        await pumpCarbon(
          t,
          CarbonPaletteSwatch(palette: palette, brightness: brightness),
          brightness: brightness,
        );
        final swatch = find.byType(CarbonPaletteSwatch);
        final pencil = CarbonTheme.of(t.element(swatch)).colors.borderStrong01;
        final inks = [
          for (final f in t.widgetList<CarbonFrame>(
            find.descendant(of: swatch, matching: find.byType(CarbonFrame)),
          ))
            f.decoration,
        ];
        expect(
          [for (final i in inks) i.fill],
          [...palette.swatchesFor(brightness).take(3)],
        );
        expect([for (final i in inks) i.edge], everyElement(pencil));
        expect([for (final i in inks) i.round], everyElement(isFalse));
      });
    }
  }

  testWidgets('56 by 16 after a choice\'s words, silent: the row is heard by '
      'its name alone', (t) async {
    final semantics = t.ensureSemantics();
    final palette = inkPalettes.first;
    await pumpCarbon(
      t,
      CarbonRadioGroup<RawNamedPalette>(
        options: [palette],
        groupValue: palette,
        labelOf: (p) => p.label,
        secondaryOf: (p) => CarbonPaletteSwatch(palette: p),
        onChanged: (_) {},
      ),
    );
    expect(t.getSize(find.byType(CarbonPaletteSwatch)), const Size(56, 16));
    expect(find.bySemanticsLabel(palette.label), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('null brightness shows the face the app shows now', (t) async {
    final palette = inkPalettes[3];
    for (final b in Brightness.values) {
      await pumpCarbon(t, CarbonPaletteSwatch(palette: palette), brightness: b);
      final fills = [
        for (final f in t.widgetList<CarbonFrame>(find.byType(CarbonFrame)))
          f.decoration.fill,
      ];
      expect(fills, [...palette.swatchesFor(b).take(3)]);
    }
  });
}
