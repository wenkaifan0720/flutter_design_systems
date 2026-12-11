// The layers of a Lacquer button's plate in each kind and state, shared by
// the button and the split button.
import 'package:flutter/widgets.dart';

import 'theme.dart';

/// A button's kind: lacquer, the primary, or brass text.
enum LacquerButtonKind {
  /// A lacquer plate strung with brass.
  lacquer,

  /// The screen's main action.
  primary,

  /// Brass text.
  text,
}

/// A button plate's layers: its fill (null, none), whether it is brass,
/// its border, its inlaid line, its text and its focus lines.
typedef LacquerButtonLook = ({
  Color? fill,
  bool brass,
  Color edge,
  Color inlay,
  Color ink,
  Color lines,
});

/// The plate of a [kind] button on [theme], [off] when disabled and
/// [danger] when it destroys something.
LacquerButtonLook lacquerButtonLook(
  LacquerThemeData theme,
  LacquerButtonKind kind, {
  required bool off,
  bool danger = false,
}) {
  final c = theme.colors;
  const none = Color(0x00000000);
  if (off) {
    return (
      fill: kind == LacquerButtonKind.text
          ? null
          : Color.lerp(c.background, c.text, 0.08),
      brass: false,
      edge: kind == LacquerButtonKind.text
          ? none
          : Color.lerp(c.background, c.text, 0.14)!,
      inlay: none,
      ink: c.textDisabled,
      lines: none,
    );
  }
  switch (kind) {
    case LacquerButtonKind.primary:
      if (danger) {
        // Oxblood strung with brass, as a main action is: brass is the
        // line, never red.
        final (fill, ink) = c.dangerFill;
        return (
          fill: fill,
          brass: false,
          edge: c.metal,
          inlay: c.metalLight.withValues(alpha: 0.8),
          ink: ink,
          lines: ink,
        );
      }
      if (c.brightness != Brightness.dark) {
        // By day the main action is lacquer, strung with brass.
        return (
          fill: c.lacquer,
          brass: false,
          edge: c.metal,
          inlay: c.metalLight.withValues(alpha: 0.8),
          ink: c.onLacquer,
          lines: c.onLacquer,
        );
      }
      return (
        fill: null,
        brass: true,
        // Inlaid flush: the frames' brass hairline round a polished field.
        edge: c.metal,
        inlay: c.inlayOnMetal,
        ink: c.onMetal,
        lines: c.onMetal,
      );
    case LacquerButtonKind.lacquer:
      final fill = c.brightness == Brightness.dark ? c.background : c.raised;
      final ink = danger ? c.danger : c.text;
      // A destructive one says so in its words alone; its rim, inlay
      // and focus lines stay brass.
      return (
        fill: fill,
        brass: false,
        edge: c.metal.withValues(alpha: 0.75),
        inlay: c.inlay,
        ink: ink,
        lines: c.accent,
      );
    case LacquerButtonKind.text:
      return (
        fill: null,
        brass: false,
        edge: none,
        inlay: none,
        ink: danger ? c.danger : c.accent,
        lines: c.accent,
      );
  }
}
