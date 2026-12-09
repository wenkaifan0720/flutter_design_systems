import 'package:flutter/widgets.dart';

import 'cut.dart';
import 'theme.dart';

/// Whether the pointer rests on a part or presses it: its cut box is then
/// outlined in the line's ink, as a button's.
bool cyberdeckTouched(Set<WidgetState> states) =>
    !states.contains(WidgetState.disabled) &&
    (states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.pressed));

/// [rest] under the pointer and under a press, for a part that is a well or
/// bare (a select's field, a day, a page's dot): the text's ink over it, 9%
/// under the pointer and 18% under a press, as a checkbox's box takes it.
Color cyberdeckTouchedFill(
  CyberdeckColors c,
  Set<WidgetState> states,
  Color rest,
) {
  if (states.contains(WidgetState.disabled)) return rest;
  if (states.contains(WidgetState.pressed)) {
    return cyberdeckOver(rest, c.text, 0.18);
  }
  if (states.contains(WidgetState.hovered)) {
    return cyberdeckOver(rest, c.text, 0.09);
  }
  return rest;
}
