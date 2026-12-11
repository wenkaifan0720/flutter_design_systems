/// A readout window as the theme's [ApplianceThemeData.display] makes it.
library;

import 'package:flutter/widgets.dart';

import '../finish.dart';
import '../material.dart';
import '../theme.dart';

/// [well], a readout window's surface, as the theme's display kind has it: an
/// LCD's and a VFD's sunk in the panel under their glass, an e-text colour's nearly
/// flush (no glass to sink).
ApplianceSurfaceDecoration applianceWindowDecoration(
  ApplianceThemeData theme,
  ApplianceSurfaceDecoration well,
) => theme.display == ApplianceDisplayKind.eInk
    ? well.copyWith(lift: well.lift * 0.35)
    : well;

/// [child], a readout window's figures, as the theme's display kind has
/// them: a VFD's glow in the display's figure colour
/// ([ApplianceColors.onDisplay]); an LCD's and an e-text colour's flat.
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

/// [child] behind a readout window's glass: the display's well, sunk in the
/// panel (or nearly flush, for e-text), its figures as the display kind has
/// them, and, while [focused], the window's focus backlight at its rim.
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

/// The display's faint words (a scale, a caption): [night]'s strength on the
/// glass, stronger on a pale LCD, where dark figures fade faster.
Color applianceDisplayFaint(ApplianceColors c, double night) =>
    c.onDisplay.withValues(
      alpha: c.display.computeLuminance() > 0.4
          ? (night > 0.76 ? night : 0.76)
          : night,
    );

/// A recessed slot on the display's glass, that a lit segment fills.
Color applianceDisplaySlot(ApplianceColors c) =>
    Color.lerp(c.display, c.onDisplay, 0.08)!;
