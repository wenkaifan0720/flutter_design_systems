// Terminal's palette as ui_core's named palette, for a picker: the default
// is Terminal's own theme by day and by night, and a palette of an app's own
// (the five the docs site shows beside it, kept here as fixtures, or any other)
// takes its first swatch as the accent, stepped until it reads.
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

import 'palettes.dart';

void main() {
  test("the default palette is Terminal's own, by day and by night", () {
    const p = TermThemeData.defaultPalette;
    // Lower case, as every word Terminal shows.
    expect(p.id, 'standard');
    expect(p.label, 'standard');
    for (final b in Brightness.values) {
      final named = TermThemeData.fromPalette(p, b);
      final own = TermThemeData.of(b);
      expect(named.background, own.background);
      expect(named.accent, own.accent);
      // The swatches show the palette as the picker draws it.
      expect(p.swatchesFor(b).first, own.accent);
      expect(p.swatchesFor(b).last, own.background);
    }
  });

  test("the five fixtures' swatches show their themes", () {
    expect(termPalettes.map((p) => p.id), [
      'standard',
      'harbor',
      'dusk',
      'mono',
      'phosphor',
      'amber',
    ]);
    for (final p in termPalettes) {
      for (final b in Brightness.values) {
        final theme = termPaletteTheme(p, b);
        expect(p.swatchesFor(b).first, theme.accent, reason: p.id);
        expect(p.swatchesFor(b).last, theme.background, reason: p.id);
      }
    }
  });

  test("an app's own palette takes its swatch as the accent", () {
    const own = RawNamedPalette(
      id: 'brand',
      label: 'Brand',
      swatches: [Color(0xFF7DD3FC)],
      darkSwatches: [Color(0xFF0A7D4F)],
    );
    for (final b in Brightness.values) {
      final t = TermThemeData.fromPalette(own, b);
      expect(t.brightness, b);
      // The accent is the palette's own swatch, stepped to read.
      expect(
        t.accent,
        TermThemeData.from(
          b == Brightness.dark ? TermPalette.night : TermPalette.paper,
          brightness: b,
          accent: own.swatchesFor(b).first,
        ).accent,
      );
      expect(
        RawPalette.contrastRatio(t.accent, t.background),
        greaterThanOrEqualTo(4.5),
      );
    }
  });
}
