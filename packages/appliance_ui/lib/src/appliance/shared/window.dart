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

/// The same as [applianceWindowDecoration].
@Deprecated(
  'Use applianceWindowDecoration. This was deprecated in appliance_ui 4.1.0.',
)
ApplianceSurfaceDecoration applianceWindowFace(
  ApplianceThemeData theme,
  ApplianceSurfaceDecoration well,
) => applianceWindowDecoration(theme, well);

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
