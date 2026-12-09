/// An inline action set as words: a link.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../helpers/slots.dart';
import '../helpers/styled.dart';
import '../component_themes.dart';
import '../theme.dart';
import 'pressable.dart';

/// Words that act: "Forgot password?", "View all", "Terms". The accent's
/// colour with a thin underline a little below the baseline, in the size of
/// the line it sits in ([style] unless stated, else the body). A link that
/// leaves the app ([external]) ends in a small arrow out, mirrored right to
/// left.
///
/// It is a control, not decoration: the pointer turns to a hand over it,
/// the keyboard focuses it (a ring on the `shapes.mark` step around the
/// words), Enter follows it, and a press takes the look's faint overlay. It
/// never changes under a hovering pointer. A screen reader hears a link.
/// A null [onPressed] prints the text in the quiet text colour with no underline.
///
/// ```dart
/// MinimalLink(Text('Forgot password?'), onPressed: reset)
/// ```
class MinimalLink extends StatelessWidget {
  /// A link saying [label].
  const MinimalLink(
    this.label, {
    super.key,
    this.onPressed,
    this.external = false,
    this.textStyle,
    this.style,
    this.focusNode,
    this.autofocus = false,
  });

  /// What it says.
  final Widget label;

  /// Follows it; null disables it.
  final VoidCallback? onPressed;

  /// The link leaves the app (a web page, the mail app): an arrow out ends
  /// it.
  final bool external;

  /// The text style before the link's colour and underline; null takes
  /// the theme's body.
  final TextStyle? textStyle;

  /// The link's style, over `components.link` (`disabled` without an
  /// action): `foreground` the text's and the underline's colour (the accent's
  /// colour, the quiet text colour when disabled, unless given), `textStyle` merged
  /// over the text style, `iconColor` and `iconSize` the arrow out,
  /// `shape`, `borderRadius` and `corners` the pressed overlay's outline,
  /// `padding` the overlay's reach past the text (2 either side unless given),
  /// `minimumSize`, `maximumSize` and `fixedSize` the text's box, and
  /// `tapTargetSize` its press target.
  final MinimalStyle? style;

  /// {@macro minimal.focusNode}
  final FocusNode? focusNode;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final live = onPressed != null;
    final so = RawStyleOf(
      [style, t.components.link],
      {if (!live) WidgetState.disabled},
    );
    final ink =
        so.foregroundColor ?? (live ? t.primaryText : t.mutedForeground);
    final layered = so.textStyle;
    final own = textStyle ?? t.body;
    // The underline stands at half the ink at rest and firms to the whole
    // of it under the pointer (shadcn/ui's link answers with its underline).
    Widget words(Set<WidgetState> states) {
      final over = live && states.contains(WidgetState.hovered);
      final base = (layered == null ? own : own.merge(layered)).copyWith(
        color: ink,
        decoration: live ? TextDecoration.underline : TextDecoration.none,
        decorationColor: ink.withValues(alpha: over ? 1 : 0.5),
        decorationThickness: 1,
      );
      return so.sized(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: minimalText(label, style: base)),
            if (external) ...[
              const SizedBox.square(dimension: MinimalSpacing.s2),
              // Out and onward: it points up and to the line's end, so right
              // to left it mirrors.
              MinimalIcon(
                LucideIcons.arrowUpRightDir,
                size: so.iconSize ?? (base.fontSize ?? 14) * 0.95,
                color: so.iconColor ?? ink,
              ),
            ],
          ],
        ),
      );
    }

    // The link role rides the pressable's own node, the one that holds the
    // words, so a screen reader says "Terms, link". With no action the words
    // keep the room the target took, so switching it off moves nothing.
    final link = MinimalPressable(
      focusNode: focusNode,
      autofocus: autofocus,
      // No action: plain words, not a dimmed control.
      onPressed: onPressed,
      link: true,
      shape: so.outlineOr(t, RawCorner.extraSmall, t.shapes.mark),
      style: so.press,
      // A hair of air so the ring and the wash clear the words, reaching
      // past the words' box: the words themselves start where the line
      // does, flush with the text above and beside them.
      outset:
          so.paddingIn(context) ??
          const EdgeInsets.symmetric(horizontal: MinimalSpacing.s2),
      builder: (context, states) => words(states),
    );
    return live ? link : RawTapTargetPadding(child: link);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(FlagProperty('external', value: external, ifTrue: 'external'))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'textStyle',
          textStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}
