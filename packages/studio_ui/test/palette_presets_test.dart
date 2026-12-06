// Studio's six palettes and its colour API: an app's light and finish are used
// as given, the roles not given drawn from them, by day and by night.
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/ui_core_test.dart' show DesignPalette;

import 'palettes.dart';

/// The palettes' ids, in their order.
final List<String> _ids = [for (final p in studioPalettes) p.id];

void main() {
  test("each palette's swatches are its lamp and its metal", () {
    for (final palette in studioPalettes) {
      for (final b in Brightness.values) {
        final c = paletteTheme(palette.id, b).colors;
        expect(palette.swatchesFor(b), [
          c.indicator,
          c.panel,
        ], reason: '${palette.id} ${b.name}');
      }
      expect(palette.label, isNotEmpty);
    }
  });

  test('Studio has six presets, its own first', () {
    expect(_ids, hasLength(6));
    expect(_ids.first, 'anodised');
    expect(_ids.toSet(), hasLength(6));
    final lights = {
      for (final id in _ids)
        paletteTheme(id, Brightness.light).colors.indicator,
    };
    expect(lights, hasLength(6), reason: 'each preset has its own light');
    for (final b in Brightness.values) {
      expect(
        paletteTheme('anodised', b).colors,
        StudioThemeData.anodised(b).colors,
      );
    }
  });

  test('by day the readout glass keeps its brightness for a dark light', () {
    final own = const StudioColors.light();
    for (final p in DesignPalette.briefs) {
      final c = StudioThemeData.from(indicator: p.accent).colors;
      expect(c.litReadout, isTrue, reason: p.name);
      expect(
        RawHct.fromColor(c.readout).tone,
        closeTo(RawHct.fromColor(own.readout).tone, 1),
        reason: p.name,
      );
      expect(
        RawHct.fromColor(c.readoutLow).tone,
        closeTo(RawHct.fromColor(own.readoutLow).tone, 1),
        reason: p.name,
      );
    }
  });

  test('a cream finish anodises the night metal to a charcoal, not brown', () {
    final c = StudioThemeData.from(
      indicator: DesignPalette.pastel.accent,
      finish: DesignPalette.pastel.neutral,
      brightness: Brightness.dark,
    ).colors;
    for (final metal in [c.chassis, c.panel, c.panelLow, c.bar, c.key]) {
      expect(RawHct.fromColor(metal).chroma, lessThanOrEqualTo(6.5));
    }
    final day = StudioThemeData.from(
      indicator: DesignPalette.pastel.accent,
      finish: DesignPalette.pastel.neutral,
    ).colors;
    expect(
      RawHct.fromColor(day.panel).chroma,
      greaterThan(2),
      reason: 'by day the metal keeps the finish',
    );
  });

  test("the glass takes the finish's hue, at a breath", () {
    // On plum or brass metal a mint-grey pane would read as dirt: the
    // display glass leans to the finish too, far fainter than the metal.
    for (final finish in [const Color(0xFF5B4570), const Color(0xFFC2A46E)]) {
      final hue = RawHct.fromColor(finish).hue;
      for (final b in Brightness.values) {
        final c = StudioThemeData.from(
          indicator: const Color(0xFFFFAE3A),
          finish: finish,
          brightness: b,
        ).colors;
        for (final pane in [c.display, c.displayLow]) {
          final h = RawHct.fromColor(pane);
          expect(h.chroma, lessThanOrEqualTo(4.5), reason: '${b.name} $pane');
          if (b == Brightness.light) {
            final off = (h.hue - hue).abs() % 360;
            expect(
              off > 180 ? 360 - off : off,
              lessThan(20),
              reason: 'the day glass under $finish',
            );
          }
        }
      }
    }
  });

  test('a vivid finish tints the metal, never paints it', () {
    // A brand's full orange and blue as finishes: the metal takes their hue
    // at a tint (chroma 7 at most), as anodising does.
    for (final finish in [const Color(0xFFFF5A00), const Color(0xFF0050FF)]) {
      for (final b in Brightness.values) {
        final c = StudioThemeData.from(
          indicator: const Color(0xFFFFAE3A),
          finish: finish,
          brightness: b,
        ).colors;
        for (final metal in [c.chassis, c.panel, c.bar, c.key]) {
          expect(
            RawHct.fromColor(metal).chroma,
            lessThanOrEqualTo(7.5),
            reason: '${b.name} metal under $finish',
          );
        }
      }
    }
  });

  test('an app\'s light is used as given: lamps, lit legends and the ring', () {
    for (final light in [
      const Color(0xFF7A7A7A),
      const Color(0xFF1F3A68),
      const Color(0xFFFFF4C2),
    ]) {
      for (final b in Brightness.values) {
        final c = StudioThemeData.from(indicator: light, brightness: b).colors;
        expect(c.indicator, light);
        expect(c.litLegend, light);
        expect(c.focusRing, light);
        expect(
          c.onIndicator,
          StudioColors.wordsOn(light) == const Color(0xFFFFFFFF)
              ? const Color(0xFFFFFFFF)
              : isNot(const Color(0xFFFFFFFF)),
        );
      }
    }
  });

  test('a named light keeps its colour where its words read on it', () {
    for (final light in [
      const Color(0xFFFFAE3A),
      const Color(0xFF1F3A68),
      const Color(0xFFC9A227),
    ]) {
      for (final b in Brightness.values) {
        expect(
          StudioThemeData.from(
            indicator: light,
            brightness: b,
          ).colors.indicator,
          light,
        );
      }
    }
  });

  // The hue distance between two colours, 0 to 180 degrees.
  double hueGap(Color a, Color b) {
    final d = (RawHct.fromColor(a).hue - RawHct.fromColor(b).hue).abs() % 360;
    return d > 180 ? 360 - d : d;
  }

  test('the words on a preset\'s lit glass take the glass\'s hue', () {
    for (final id in _ids.skip(1)) {
      final c = paletteTheme(id, Brightness.light).colors;
      for (final ink in [c.onReadout, c.onReadoutMuted]) {
        expect(
          hueGap(ink, c.readout),
          lessThan(20),
          reason: '$id: $ink on ${c.readout}',
        );
      }
    }
    final own = StudioThemeData.light().colors;
    expect(own.onReadout, const Color(0xFF2A2116));
  });

  test('graphite is the one hue-free set: neutral steel, ice glass, a cool '
      'white light', () {
    for (final b in Brightness.values) {
      final c = paletteTheme('graphite', b).colors;
      final metals = [c.chassis, c.panel, c.panelLow, c.bar, c.key, c.keyLow];
      for (final metal in [...metals, c.display, c.displayLow]) {
        expect(
          RawHct.fromColor(metal).chroma,
          lessThan(2),
          reason: '${b.name} $metal',
        );
      }
      final light = RawHct.fromColor(c.lightInDark);
      expect(light.chroma, lessThan(8), reason: 'a cool white, not a tint');
      expect(light.tone, greaterThan(80), reason: '${b.name}: a white light');
      // The white light is used as given, by day too.
      expect(c.indicator, c.lightInDark);
      final words = [
        c.readoutLit,
        c.onReadout,
        c.onReadoutMuted,
        c.litLegend,
        c.lampOff,
      ];
      for (final w in words) {
        expect(
          RawHct.fromColor(w).chroma,
          lessThan(8),
          reason: '${b.name}: $w keeps no hue of its own',
        );
      }
      expect(
        RawHct.fromColor(c.onIndicator).chroma,
        lessThan(3),
        reason: 'a lit key\'s words are a neutral black or white',
      );
      if (b == Brightness.light) {
        final glass = RawHct.fromColor(c.readout);
        expect(glass.tone, greaterThan(85), reason: 'ice-white glass');
        expect(glass.chroma, lessThan(8));
        expect(
          hueGap(c.readout, c.indicator),
          lessThan(30),
          reason: 'the glass lit as the light is, not cream',
        );
        for (final w in [c.readoutLit, c.onReadout]) {
          expect(
            RawHct.fromColor(w).tone,
            lessThan(20),
            reason: 'near-black $w',
          );
        }
      } else {
        for (final w in [c.readoutLit, c.onReadout, c.lightInDark]) {
          expect(RawHct.fromColor(w).tone, greaterThan(80), reason: 'white $w');
          expect(
            hueGap(w, c.indicator),
            lessThan(30),
            reason: 'cool, not warm: $w',
          );
        }
      }
    }
  });

  test('a preset\'s unlit lamps are its own lamp, dark', () {
    for (final b in Brightness.values) {
      for (final id in _ids.skip(1)) {
        final c = paletteTheme(id, b).colors;
        expect(
          hueGap(c.lampOff, c.indicator),
          lessThan(20),
          reason: '$id ${b.name}',
        );
      }
    }
    expect(StudioThemeData.dark().colors.lampOff, const Color(0xFF5A4E3C));
  });
}
