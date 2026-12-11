// What a pointer does to a part's light. Not exported: the look's own parts read it.
import 'package:flutter/widgets.dart';

import 'theme.dart';

/// How bright a part's keyboard light stands under a pointer: a lamp warming up, well short of lit.
const double studioPointerLight = 0.4;

/// A part's keyboard light in [states]: whole while the keyboard is on it, warming under a pointer, out otherwise. A
/// part that can't be pressed stays dark, and so does one held down: a key pressed home is in shadow.
Color studioEdgeLight(StudioColors c, Set<WidgetState> states) {
  if (states.contains(WidgetState.focused)) return c.focusRing;
  final warming =
      states.contains(WidgetState.hovered) &&
      !states.contains(WidgetState.disabled) &&
      !states.contains(WidgetState.pressed);
  return c.focusRing.withValues(alpha: warming ? studioPointerLight : 0);
}
