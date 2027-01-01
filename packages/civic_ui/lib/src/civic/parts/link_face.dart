import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';
import 'paint.dart';
import 'spring.dart';
import 'underline.dart';

/// A text that looks like a link, without the pressing.
class CivicLinkText extends StatelessWidget {
  /// [child] as a link in [states].
  const CivicLinkText({
    super.key,
    required this.states,
    required this.child,
    this.quiet = false,
    this.isCurrent = false,
    this.textStyle,
    this.style,
  });

  /// The states to show.
  final Set<WidgetState> states;

  /// The text.
  final Widget child;

  /// Whether it has the text colour, not the link colour.
  final bool quiet;

  /// Whether it is where the reader is: bold, in the text colour and without a
  /// line.
  final bool isCurrent;

  /// The text style, over the theme's.
  final TextStyle? textStyle;

  /// Its style, over [CivicThemeData.linkStyle].
  ///
  /// Uses only `foreground`, `padding`, `textStyle` and `iconSize`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final so = RawStyleOf([style, t.linkStyle], states);
    final base = context.civicText.body.merge(so.textStyle).merge(textStyle);
    final disabled = states.contains(WidgetState.disabled);
    // A colour in [textStyle] is the link's ink at rest.
    final ink = disabled
        ? t.textDisabled
        : textStyle?.color ??
              so.foregroundColor ??
              (quiet || isCurrent ? t.textPrimary : t.action);
    // A pointer over it thickens the line under the words and deepens
    // their colour; a press takes them the rest of the way to the ink, as
    // a link held down does on a public service's page.
    final held = states.contains(WidgetState.pressed) ? 1.0 : 0.0;
    Color deep(double amount) =>
        Color.lerp(ink, t.textPrimary, 0.45 * amount + 0.55 * held)!;
    final touched =
        states.contains(WidgetState.pressed) ||
        states.contains(WidgetState.hovered);
    return CivicSpringValue(
      value: touched ? 1 : 0,
      role: CivicMotionRole.press,
      builder: (context, press, _) => CivicSpringValue(
        value: states.contains(WidgetState.focused) ? 1 : 0,
        role: CivicMotionRole.focus,
        effects: true,
        builder: (context, focus, _) => CustomPaint(
          painter: CivicSurfacePainter(
            fill: t.focus.withValues(alpha: 0),
            edgeColor: t.onFocus,
            edgeHeight: 0,
            press: 0,
            focus: focus,
            focusColor: t.focus,
            barColor: t.focusBar,
            outset: CivicMetrics.edge,
          ),
          child: Padding(
            padding:
                so.padding(Directionality.of(context)) ??
                const EdgeInsets.only(bottom: CivicMetrics.bar),
            child: IconTheme.merge(
              data: IconThemeData(
                color: Color.lerp(deep(press), t.onFocus, focus),
                size: so.iconSize,
              ),
              child: CivicUnderlined(
                style: base.copyWith(
                  color: Color.lerp(deep(press), t.onFocus, focus),
                  fontWeight: isCurrent ? FontWeight.w700 : null,
                  decoration: disabled || isCurrent
                      ? TextDecoration.none
                      : TextDecoration.underline,
                  decorationColor: Color.lerp(
                    t.underline.colorAt(deep(press), press),
                    t.onFocus.withValues(alpha: 0),
                    focus,
                  ),
                  decorationThickness: t.underline.thicknessAt(press),
                  decorationStyle: t.underline.style,
                ),
                // Words over two lines are as wide as their longest.
                child: DefaultTextStyle.merge(
                  textWidthBasis: TextWidthBasis.longestLine,
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
