/// The pointer's mark on a control: a text colour change, lighter than the
/// keyboard's cursor.
library;

import 'package:flutter/widgets.dart';

import '../theme.dart';

/// Whether [states] say a pointer is over an enabled control.
bool termHovered(Set<WidgetState> states) =>
    states.contains(WidgetState.hovered) &&
    !states.contains(WidgetState.disabled);

/// The same as [termHoverTextColor].
@Deprecated('Use termHoverTextColor. This was deprecated in terminal_ui 4.1.0.')
Color termHoverInk(
  TermThemeData theme,
  Color rest,
  Set<WidgetState> states, {
  Color? to,
}) => termHoverTextColor(theme, rest, states, to: to);

/// [rest], or [to] (the accent when null) while a pointer is over an
/// enabled control: the colour a control's edge takes under the pointer (its
/// brackets, a slider's block, a tab's text).
///
/// Only the text colour changes, never the cells' background. The keyboard's cursor is
/// a block of the accent over the cells, so the pointer's mark stays the
/// lighter of the two and the two never read as one, as Material's hover
/// overlay is fainter than its focus.
Color termHoverTextColor(
  TermThemeData theme,
  Color rest,
  Set<WidgetState> states, {
  Color? to,
}) => termHovered(states) ? to ?? theme.accent : rest;
