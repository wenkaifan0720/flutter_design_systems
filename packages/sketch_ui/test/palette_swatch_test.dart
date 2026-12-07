// SketchPaletteSwatch: a palette as a settings choice shows it. Its circles
// are edged in the theme's pencil, 3:1 or more on the paper, a card and a
// raised surface in all twelve, so the paper's own circle shows; it shows the
// palette's accent, pencil and paper in order, is 56 by 16 and says nothing.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';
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
        for (final ground in [c.paper, c.surface, c.raised]) {
          expect(
            _contrast(c.pencil, ground),
            greaterThanOrEqualTo(3),
            reason: 'edge on $ground',
          );
        }
        await pumpSketch(
          t,
          SketchPaletteSwatch(palette: palette, brightness: brightness),
          brightness: brightness,
        );
        final swatch = find.byType(SketchPaletteSwatch);
        final pencil = SketchTheme.of(t.element(swatch)).colors.pencil;
        final inks = [
          for (final f in t.widgetList<SketchFrame>(
            find.descendant(of: swatch, matching: find.byType(SketchFrame)),
          ))
            f.decoration,
        ];
        expect(
          [for (final i in inks) i.fill],
          [...palette.swatchesFor(brightness).take(3)],
        );
        expect([for (final i in inks) i.edge], everyElement(pencil));
        expect([for (final i in inks) i.round], everyElement(isTrue));
      });
    }
  }

  testWidgets('56 by 16 after a choice\'s words, silent: the row is heard by '
      'its name alone', (t) async {
    final semantics = t.ensureSemantics();
    final palette = inkPalettes.first;
    await pumpSketch(
      t,
      SketchRadioGroup<RawNamedPalette>(
        options: [palette],
        groupValue: palette,
        labelOf: (p) => p.label,
        secondaryOf: (p) => SketchPaletteSwatch(palette: p),
        onChanged: (_) {},
      ),
    );
    expect(t.getSize(find.byType(SketchPaletteSwatch)), const Size(56, 16));
    expect(find.bySemanticsLabel(palette.label), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('null brightness shows the face the app shows now', (t) async {
    final palette = inkPalettes[3];
    for (final b in Brightness.values) {
      await pumpSketch(t, SketchPaletteSwatch(palette: palette), brightness: b);
      final fills = [
        for (final f in t.widgetList<SketchFrame>(find.byType(SketchFrame)))
          f.decoration.fill,
      ];
      expect(fills, [...palette.swatchesFor(b).take(3)]);
    }
  });
}
