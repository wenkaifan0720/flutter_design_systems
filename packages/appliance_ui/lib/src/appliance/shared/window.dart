/// The displays, as [ApplianceThemeData.display] says.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../finish.dart';
import '../material.dart';
import '../theme.dart';

/// [well] as the surface of a display of the theme's kind; one of e-ink is
/// nearly level.
ApplianceSurfaceDecoration applianceWindowDecoration(
  ApplianceThemeData theme,
  ApplianceSurfaceDecoration well,
) => theme.display == ApplianceDisplayKind.eInk
    ? well.copyWith(lift: well.lift * 0.35)
    : well;

/// [child] as the numbers of a display of the theme's kind; those of a vacuum
/// fluorescent one glow.
Widget applianceWindowFigures(ApplianceThemeData theme, Widget child) {
  if (theme.display != ApplianceDisplayKind.vfd) return child;
  final glow = theme.colors.onDisplay;
  return DefaultTextStyle.merge(
    style: TextStyle(
      shadows: [
        Shadow(color: glow.withValues(alpha: 0.7), blurRadius: 4),
        Shadow(color: glow.withValues(alpha: 0.35), blurRadius: 12),
      ],
    ),
    child: child,
  );
}

/// [child] on a display, with a light inside when [focused].
Widget applianceGlass(
  ApplianceThemeData theme, {
  required Widget child,
  bool focused = false,
  EdgeInsetsGeometry padding = EdgeInsets.zero,
}) {
  final c = theme.colors;
  return ApplianceSurface(
    decoration: applianceWindowDecoration(
      theme,
      ApplianceSurfaceDecoration.well(
        c,
        fill: c.display,
        radius: theme.radiusWell,
      ).copyWith(focus: focused ? c.focus : c.focus.withValues(alpha: 0)),
    ),
    child: applianceWindowFigures(
      theme,
      Padding(padding: padding, child: child),
    ),
  );
}

/// The colour of faint text on a display.
Color applianceDisplayFaint(ApplianceColors c, double strength) =>
    c.onDisplay.withValues(
      alpha: c.display.computeLuminance() > 0.4
          ? (strength > 0.76 ? strength : 0.76)
          : strength,
    );

/// The colour of what is off on a display.
Color applianceDisplaySlot(ApplianceColors c) =>
    Color.lerp(c.display, c.onDisplay, 0.08)!;

/// The colours of the series in a chart. The accent colour isn't one of them,
/// as it marks the picked value.
List<Color> applianceTraces(ApplianceColors c, {int count = 4}) {
  final soft = c.display.computeLuminance() > 0.4 ? 0.34 : 0.3;
  // A softer ink still reads 3:1 on the glass, as a chart's marks must.
  Color softer(Color ink) => RawPalette.readableTone(
    Color.lerp(ink, c.display, soft)!,
    on: [c.display],
    ratio: 3,
  );
  final traces = [c.onDisplay, c.ready, softer(c.onDisplay), softer(c.ready)];
  return [
    for (var i = 0; i < count; i++)
      RawPalette.seriesColor(traces, i, on: [c.display], ratio: 3),
  ];
}
