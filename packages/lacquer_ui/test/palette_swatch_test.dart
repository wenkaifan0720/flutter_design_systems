// LacquerPaletteSwatch: a lacquer as a settings choice shows it. Its rim is
// an empty control's (lineStrong, 3:1 or more on its lacquer) on the ground,
// a card and a raised plate in all twelve; it shows the palette's inks in
// order strung apart in brass, is 40 by 16 and says nothing.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'palettes.dart';
import 'support/host.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

Color _rim(WidgetTester t, Finder swatch) {
  final box = t.widget<DecoratedBox>(
    find.descendant(of: swatch, matching: find.byType(DecoratedBox)).first,
  );
  return ((box.decoration as ShapeDecoration).shape as OutlinedBorder)
      .side
      .color;
}

List<Color> _inks(WidgetTester t, Finder swatch) => [
  for (final box in t.widgetList<ColoredBox>(
    find.descendant(of: swatch, matching: find.byType(ColoredBox)),
  ))
    box.color,
];

void main() {
  for (final brightness in Brightness.values) {
    for (final palette in lacquerPalettes) {
      testWidgets('${palette.id} by ${brightness.name}: rimmed 3:1 or more '
          'on its lacquer, its inks in order', (t) async {
        final c = lacquerPreset(palette.id, brightness).colors;
        for (final ground in [c.background, c.surface, c.raised]) {
          expect(
            _contrast(c.lineStrong, ground),
            greaterThanOrEqualTo(3),
            reason: 'rim on $ground',
          );
        }
        await pumpLacquer(
          t,
          LacquerPaletteSwatch(palette: palette, brightness: brightness),
          brightness: brightness,
        );
        final swatch = find.byType(LacquerPaletteSwatch);
        final theme = LacquerTheme.of(t.element(swatch)).colors;
        expect(_rim(t, swatch), theme.lineStrong);
        expect(_inks(t, swatch), [
          for (final (i, s) in palette.swatchesFor(brightness).indexed) ...[
            if (i > 0) theme.metal,
            s,
          ],
        ]);
      });
    }
  }

  testWidgets('40 by 16 at a row\'s end, silent: the row is heard by its '
      'name alone', (t) async {
    final semantics = t.ensureSemantics();
    final palette = lacquerPalettes.first;
    await pumpLacquer(
      t,
      LacquerRadioGroup<RawNamedPalette>(
        options: [palette],
        groupValue: palette,
        labelOf: (p) => p.label,
        secondaryOf: (p) => LacquerPaletteSwatch(palette: p),
        onChanged: (_) {},
      ),
    );
    expect(t.getSize(find.byType(LacquerPaletteSwatch)), const Size(40, 16));
    expect(find.bySemanticsLabel(palette.label), findsOneWidget);
    semantics.dispose();
  });
}
