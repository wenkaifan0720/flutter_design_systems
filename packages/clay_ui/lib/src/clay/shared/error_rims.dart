import 'package:flutter/widgets.dart';

import '../surface.dart';
import '../theme.dart';

/// [face] for a part in error ([error]) and with the keys on it ([focused]).
/// Clay draws no line for either. In error its clay takes the danger tint,
/// and a well presses deeper; focused, it swells or glows as any part does
/// ([ClaySurfaceDecoration.focus], in [focusColor], else the face's own), so
/// the error and the focus both read. The message under the part says the
/// error in words. [tint] overrides how far a well's clay goes toward the
/// danger colour: a small well with no words in it (a box, a ring) takes more.
ClaySurfaceDecoration clayErrorFace(
  ClaySurfaceDecoration face,
  ClayColors colors, {
  required bool error,
  required bool focused,
  Color? focusColor,
  double? tint,
}) {
  final shown = face.copyWith(focus: focused ? 1 : 0, focusColor: focusColor);
  if (!error) return shown;
  final night = colors.brightness == Brightness.dark;
  final well = shown.elevation < 0;
  // A part moulded in the accent (a box ticked) is moulded in the danger
  // colour instead, as Material fills it; other clay takes a tint of it,
  // a well's floor a light one so its words still read.
  final moulded = shown.color.withValues(alpha: 1) == colors.accent
      ? colors.danger.withValues(alpha: shown.color.a)
      : Color.lerp(
          shown.color,
          colors.danger.withValues(alpha: shown.color.a),
          tint ?? (well ? (night ? 0.24 : 0.18) : (night ? 0.3 : 0.24)),
        )!;
  return shown.copyWith(
    color: moulded,
    shade: well
        ? Color.lerp(shown.shade, colors.shadeOf(colors.danger), 0.35)
        : colors.shadeOf(moulded),
    elevation: well ? shown.elevation * 1.5 : null,
    shadeOpacity: well ? (shown.shadeOpacity * 1.35).clamp(0.0, 1.0) : null,
  );
}
