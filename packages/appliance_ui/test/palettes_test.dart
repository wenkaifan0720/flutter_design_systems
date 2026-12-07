// Appliance's six palettes as the docs site gives them (the fixtures in palettes.dart,
// built with ApplianceColors.from): warm first, the package's own, each the
// warm plastic at its own tones in another hue with a signal of its own. An
// app's own palette (ApplianceThemeData.fromPalette) lights its signal.
// Each palette's plastic and print stand at warm's tones, by day and by
// night.
import 'package:appliance_ui/appliance_parts.dart';
import 'package:flutter_test/flutter_test.dart';

import 'palettes.dart';

typedef _Pick = Color Function(ApplianceColors c);

void main() {
  test('six finishes, warm first', () {
    expect(
      [for (final p in appliancePalettes) p.id],
      ['warm', 'mint', 'butter', 'powder', 'blush', 'slate'],
    );
  });

  for (final b in Brightness.values) {
    final warm = b == Brightness.dark
        ? ApplianceColors.dark
        : ApplianceColors.light;

    test('${b.name}: warm is the look by day and by night', () {
      expect(paletteNamed('warm').colors(b), warm);
      expect(paletteNamed('warm').theme(b).colors, warm);
      expect(
        ApplianceThemeData.fromPalette(
          ApplianceThemeData.defaultPalette,
          b,
        ).colors,
        warm,
      );
    });

    test("${b.name}: an app's own palette, its signal and its plastic", () {
      const sea = RawNamedPalette(
        id: 'sea',
        label: 'Sea',
        swatches: [Color(0xFF1F6FA8), Color(0xFFE3EEF6)],
        darkSwatches: [Color(0xFF1F6FA8), Color(0xFF32373C)],
      );
      expect(
        ApplianceThemeData.fromPalette(sea, b).colors,
        ApplianceColors.from(
          brightness: b,
          signal: const Color(0xFF1F6FA8),
          finish: const Color(0xFFE3EEF6),
        ),
      );
    });

    test('${b.name}: each finish its own signal', () {
      final signals = {
        for (final p in appliancePalettes) paletteNamed(p.id).colors(b).signal,
      };
      expect(signals, hasLength(appliancePalettes.length));
    });

    for (final name in [for (final p in appliancePalettes) p.id]) {
      final c = paletteNamed(name).theme(b).colors;

      test('${b.name}, $name: its theme wears its colours', () {
        expect(c, paletteNamed(name).colors(b));
        expect(c.brightness, b);
      });

      test("${b.name}, $name: its plastic at warm's tones", () {
        for (final (part, pick) in <(String, _Pick)>[
          ('housing top', (p) => p.housingTop),
          ('housing bottom', (p) => p.housingBottom),
          ('faceplate', (p) => p.surface),
          ('well', (p) => p.well),
          ('trough', (p) => p.trough),
          ('key top', (p) => p.keyTop),
          ('key bottom', (p) => p.keyBottom),
          ('latched key', (p) => p.keyDownTop),
          ('print', (p) => p.text),
          ('muted print', (p) => p.textMuted),
        ]) {
          expect(
            RawHct.fromColor(pick(c)).tone,
            closeTo(RawHct.fromColor(pick(warm)).tone, 1),
            reason: part,
          );
        }
      });
    }
  }
}
