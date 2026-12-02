/// A style's side and outline colour as Expressive's parts draw them: a
/// plain one faded in a disabled part, for an app's own parts to match.
library;

import 'package:flutter/widgets.dart';

/// Expressive's fade for a disabled part's outline: Material's 12%.
const double expressiveDisabledOutlineOpacity = 0.12;

/// [side] for [states]. A plain side (the same out of disabled) draws
/// disabled in its own colour at [opacity] of its alpha, at its own width,
/// as Expressive fades the part's own edge; a side that resolves a disabled
/// value of its own keeps it.
BorderSide? expressiveStyleSide(
  WidgetStateProperty<BorderSide?>? side,
  Set<WidgetState> states, {
  double opacity = expressiveDisabledOutlineOpacity,
}) {
  final given = side?.resolve(states);
  if (given == null || !states.contains(WidgetState.disabled)) return given;
  final live = side!.resolve(
    <WidgetState>{...states}..remove(WidgetState.disabled),
  );
  return live == given
      ? given.copyWith(color: _faded(given.color, opacity))
      : given;
}

/// [outline] for [states], faded as [expressiveStyleSide] fades a side.
Color? expressiveStyleOutline(
  WidgetStateProperty<Color?>? outline,
  Set<WidgetState> states, {
  double opacity = expressiveDisabledOutlineOpacity,
}) {
  final given = outline?.resolve(states);
  if (given == null || !states.contains(WidgetState.disabled)) return given;
  final live = outline!.resolve(
    <WidgetState>{...states}..remove(WidgetState.disabled),
  );
  return live == given ? _faded(given, opacity) : given;
}

Color _faded(Color color, double opacity) =>
    color.withValues(alpha: color.a * opacity);
