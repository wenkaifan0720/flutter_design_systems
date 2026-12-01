import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import 'palettes.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (x > y ? x + .05 : y + .05) / (x > y ? y + .05 : x + .05);
}

List<double> _lab(Color color) {
  double linear(double value) => value <= .04045
      ? value / 12.92
      : math.pow((value + .055) / 1.055, 2.4).toDouble();
  final r = linear(color.r), g = linear(color.g), b = linear(color.b);
  double f(double value) => value > .008856
      ? math.pow(value, 1 / 3).toDouble()
      : 7.787 * value + 16 / 116;
  final x = f((.4124564 * r + .3575761 * g + .1804375 * b) / .95047);
  final y = f(.2126729 * r + .7151522 * g + .072175 * b);
  final z = f((.0193339 * r + .119192 * g + .9503041 * b) / 1.08883);
  return [116 * y - 16, 500 * (x - y), 200 * (y - z)];
}

void _chartReads(RetroDesktopColors colors) {
  final inks = colors.chartTones;
  expect(inks, hasLength(5));
  for (var i = 0; i < inks.length; i++) {
    for (final ground in [
      colors.paper,
      colors.paperDim,
      colors.platinum,
      colors.platinumLight,
      colors.platinumDark,
      colors.highlightContainer,
    ]) {
      expect(_contrast(inks[i], ground), greaterThanOrEqualTo(3));
    }
    final a = _lab(inks[i]);
    for (var j = i + 1; j < inks.length; j++) {
      final b = _lab(inks[j]);
      final distance = math.sqrt(
        List.generate(
          3,
          (k) => math.pow(a[k] - b[k], 2),
        ).reduce((a, b) => a + b),
      );
      expect(distance, greaterThanOrEqualTo(20), reason: 'Series $i and $j');
    }
  }
}

void main() {
  test(
    'theme settings survive copy, interpolation, highlight and width changes',
    () {
      final base = RetroDesktopThemeData.classic();
      final custom = base.copyWith(
        appearance: RetroDesktopAppearance.chisel,
        density: RetroDesktopDensity.comfortable,
        typeface: const RetroDesktopTypeface(
          chrome: RawTypeface(family: 'Application Chrome'),
          body: RawTypeface(family: 'Application Body'),
          mono: RawTypeface(family: 'Application Mono'),
        ),
      );
      expect(custom, custom.copyWith());
      expect(custom.hashCode, custom.copyWith().hashCode);
      expect(custom.atWidth(1440).typeface, custom.typeface);
      expect(custom.atWidth(1440).density, custom.density);
      expect(custom.onHighlight.shapes, custom.shapes);
      expect(custom.onHighlight.density, custom.density);
      expect(custom.lerp(base, 0), custom);
      expect(custom.lerp(base, 1), base);
      // The corners follow the appearance unless the app gives its own.
      expect(custom.shapes, RetroDesktopAppearance.chisel.shapes);
      expect(base.shapes, RetroDesktopAppearance.platinum.shapes);
      const round = RetroDesktopShapes(
        small: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
      );
      expect(custom.copyWith(shapes: round).shapes, round);
      // The ring is the appearance's until the app gives its own, drawn as given: any ink, width and gap.
      expect(custom.focus.width, 1);
      const own = RetroDesktopFocusRing(
        color: Color(0xffe8e8e8),
        width: 4,
        gap: 3,
      );
      expect(custom.copyWith(focus: own).focus, own);
      // A ring that gives no ink takes the theme's.
      expect(
        custom
            .copyWith(focus: const RetroDesktopFocusRing(width: 3))
            .focus
            .color,
        custom.colors.highlight,
      );
      // The sizes are the look's; only the faces change.
      expect(custom.textTheme.body.fontSize, base.textTheme.body.fontSize);
      expect(custom.textTheme.body.fontFamily, 'Application Body');
      expect(custom.textTheme.pixel(20, 24).fontSize, 20);
      expect(custom.textTheme.mono(10, 12).fontFamily, 'Application Mono');
      expect(custom.textTheme.text(10, 12).fontSize, 10);
      expect(
        custom.density.apply(
          const EdgeInsetsDirectional.fromSTEB(10, 20, 30, 40),
          TextDirection.rtl,
        ),
        const EdgeInsets.fromLTRB(36, 24, 12, 48),
      );
      // Unless an app chooses, the platform's: compact under a pointer,
      // standard on touch.
      for (final (platform, step) in const [
        (TargetPlatform.macOS, RetroDesktopDensity.compact),
        (TargetPlatform.windows, RetroDesktopDensity.compact),
        (TargetPlatform.linux, RetroDesktopDensity.compact),
        (TargetPlatform.android, RetroDesktopDensity.standard),
        (TargetPlatform.iOS, RetroDesktopDensity.standard),
      ]) {
        debugDefaultTargetPlatformOverride = platform;
        expect(base.density, step, reason: platform.name);
      }
      debugDefaultTargetPlatformOverride = null;
    },
  );

  for (final preset in paletteIds) {
    for (final brightness in Brightness.values) {
      test('chart data stays visible in $preset ${brightness.name}', () {
        final colors = paletteTheme(preset, brightness).colors;
        final inks = colors.chartTones;
        _chartReads(colors);
        for (final ink in inks) {
          for (final ground in [colors.paper, colors.highlightContainer]) {
            expect(_contrast(ink, ground), greaterThanOrEqualTo(3));
          }
        }
        expect(() => inks.add(colors.text), throwsUnsupportedError);
        expect(colors.copyWith(tones: []).chartTones, hasLength(5));
      });
    }
  }
}
