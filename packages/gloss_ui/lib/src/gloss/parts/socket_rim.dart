import 'package:flutter/widgets.dart';

import '../theme.dart';

/// The fine border round a socket's mouth, so an empty one (a box not ticked,
/// a dot not chosen, a step to come) reads on its background, in light and dark mode;
/// fainter when off.
Color glossSocketBorderColor(GlossColors c, {bool disabled = false}) {
  final light = c.brightness == Brightness.light;
  if (disabled) {
    return light ? const Color(0x1A000000) : const Color(0x1AFFFFFF);
  }
  return light ? const Color(0x33000000) : const Color(0x33FFFFFF);
}

/// The same as [glossSocketBorderColor].
@Deprecated(
  'Use glossSocketBorderColor. This was deprecated in gloss_ui 4.1.0.',
)
Color glossSocketRim(GlossColors c, {bool disabled = false}) =>
    glossSocketBorderColor(c, disabled: disabled);
