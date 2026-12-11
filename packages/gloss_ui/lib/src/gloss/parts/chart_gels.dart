/// What Gloss's gauge, heatmap and scatter share: the gels a series takes
/// in turn, a gel for any colour, the well a chart lies in and the smoke
/// capsule of a readout.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface.dart';
import '../theme.dart';
import 'corners.dart';
import 'menu_parts.dart';

/// Gloss's gels for series in turn (jade, lagoon, amber, plum), by day and
/// by night: the line, bar and pie charts' set.
List<Color> glossSeriesGels(GlossColors c) => c.brightness == Brightness.light
    ? const [
        Color(0xFF1FA77A),
        Color(0xFF2F86C8),
        Color(0xFFE09A22),
        Color(0xFF9A5AB8),
      ]
    : const [
        Color(0xFF3CC596),
        Color(0xFF55A6E2),
        Color(0xFFEDB04A),
        Color(0xFFB57DD0),
      ];

/// A gel surface for [color]: lighter at the top, deeper at the foot, the
/// lens's sheen on it.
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

/// The shallow well a chart lies in; while the keyboard is on the chart the
/// jade light glows up from its foot, as the keys' row does, and no edge
/// lights.
GlossSurfaceDecoration glossChartTray(
  GlossThemeData theme,
  Set<WidgetState> states,
) {
  final c = theme.colors;
  final tray = GlossSurfaceDecoration.well(
    c,
    radius: glossCorner(theme, RawCorner.medium),
  ).copyWith(lift: -0.55);
  return states.contains(WidgetState.focused)
      ? tray.copyWith(glow: glossKeyedGlow(c))
      : tray;
}

/// A readout's capsule: the tooltip's dark tinted gel, its text white.
GlossSurfaceDecoration glossReadoutSmoke(GlossThemeData theme) {
  final light = theme.colors.brightness == Brightness.light;
  return GlossSurfaceDecoration(
    top: light ? const Color(0xF2505A64) : const Color(0xF25E6872),
    middle: light ? const Color(0xF2363E46) : const Color(0xF2434B53),
    bottom: light ? const Color(0xF22B3238) : const Color(0xF2383F46),
    edge: light ? const Color(0xFF1C2227) : const Color(0xFF15191D),
    glow: const Color(0x33FFFFFF),
    foreground: const Color(0xFFF7F9FA),
    lens: 0.6,
    lift: 0.6,
    radius: glossCorner(theme, RawCorner.small, 10),
  );
}
