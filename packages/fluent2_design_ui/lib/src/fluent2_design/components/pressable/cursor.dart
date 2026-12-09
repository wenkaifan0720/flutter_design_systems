import 'package:flutter/widgets.dart';

/// Fluent's cursor over a button, a tab, a menu's row or a page's number:
/// the hand, and the not-allowed sign where the part is out of use
/// (`cursor: 'not-allowed'` in Fluent React's disabled styles). A checkbox,
/// a radio, a switch and a slider out of use keep the arrow, as Fluent's do.
const WidgetStateMouseCursor fluent2PressCursor = _PressCursor();

class _PressCursor extends WidgetStateMouseCursor {
  const _PressCursor();

  @override
  MouseCursor resolve(Set<WidgetState> states) =>
      states.contains(WidgetState.disabled)
      ? SystemMouseCursors.forbidden
      : SystemMouseCursors.click;

  @override
  String get debugDescription => 'fluent2PressCursor';
}
