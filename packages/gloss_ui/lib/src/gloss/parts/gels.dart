/// Colours for things that stand side by side, as in a chart.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface.dart';
import '../theme.dart';

/// The colours for [count] series: the accent colour, then four turned from it round the
/// colour circle, and then darker and lighter ones of the same. In dark mode the
/// accent colour is as light as they are: it is made for a button with a label,
/// too deep for a point or a line.
List<Color> glossGels(GlossColors c, [int count = 5]) {
  final jade = HSLColor.fromColor(c.jade);
  // The turned gels as bright as a gel reads on the panel: mid-tone in light
  // mode, lifted in dark mode.
  final light = c.brightness == Brightness.light ? .48 : .62;
  // Each reads 3:1 on the well it stands in, as a chart's marks must.
  final turned = [
    for (final turn in const [48.0, -120.0, 120.0, 180.0])
      RawPalette.readableTone(
        jade
            .withHue((jade.hue + turn) % 360)
            .withSaturation(jade.saturation.clamp(.5, .75))
            .withLightness(light)
            .toColor(),
        on: [c.well],
        ratio: 3,
      ),
  ];
  final gels = [_seen(c), ...turned];
  return [
    for (var i = 0; i < count; i++)
      RawPalette.seriesColor(gels, i, on: [c.well], ratio: 3),
  ];
}

// The accent colour for a series. In dark mode a deep one is lighter, and a
// little stronger, as it looks paler when it is light.
Color _seen(GlossColors c) {
  final own = RawHct.fromColor(c.jade);
  if (c.brightness == Brightness.light || own.tone >= 70) return c.jade;
  return own.withTone(70).withChroma(math.min(own.chroma * 1.2, 56)).toColor();
}

/// [given], or the colour of the [i]th thing.
Color glossGelAt(GlossColors c, Color? given, int i) =>
    given ?? glossGels(c, i + 1).last;

/// A glossy surface in [color].
GlossSurfaceDecoration glossGelOf(Color color, {double? radius}) {
  final hsl = HSLColor.fromColor(color);
  Color by(double d) =>
      hsl.withLightness((hsl.lightness + d).clamp(0.0, 1.0)).toColor();
  return GlossSurfaceDecoration(
    top: by(0.16),
    middle: color,
    bottom: by(-0.06),
    edge: by(-0.22),
    glow: by(0.3).withValues(alpha: 0.45),
    foreground: const Color(0xFFFFFFFF),
    lens: 0.7,
    lift: 0.4,
    radius: radius,
  );
}
