import 'content.dart';

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';
import 'corners.dart';
import 'paint.dart';
import 'glyph_slot.dart';
import 'style_slots.dart' show civicInsideLine;

/// The inset of an option inside the surface's line: its label begins where the
/// text of the field does.
double civicListInset(CivicThemeData t) =>
    CivicSpacing.s12 + civicFieldEdge(t) - CivicMetrics.hairline;

/// How the list of a field opens and closes, as that of a [CivicSelect].
const RawMotion civicOptionsMotion = RawMotion.spring(
  dampingRatio: 1,
  stiffness: 1400,
);

/// [list] as far as it is open in its field: it fades in and out.
Widget civicOptionsFade(BuildContext context, Widget list) => FadeTransition(
  // Of a list of mentions, else of a combobox or a multi-select.
  opacity:
      (RawMentions.placeOf(context)?.animation ??
              RawCombobox.animationOf(context))
          .drive(_shown),
  child: list,
);

final Animatable<double> _shown = Animatable<double>.fromCallback(
  (v) => v.clamp(0.0, 1.0),
);

/// The background of an open list.
class CivicOptionSurface extends StatelessWidget {
  /// A background for [child].
  const CivicOptionSurface({
    super.key,
    this.field = const [],
    required this.child,
  });

  /// The styles of the field that opens it, for the corners.
  final List<CivicStyle?> field;

  /// The options.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final face = t.isDark ? t.surface : t.background;
    final shape = civicFieldPanelOutline(t, RawStyleOf(field, const {}));
    return DecoratedBox(
      decoration: civicFloating(
        color: face,
        hairline: t.floatingEdge,
        dark: t.isDark,
        shape: shape,
      ),
      child: civicInsideLine(
        context,
        shape,
        CivicMetrics.hairline,
        Padding(
          // The options' faces stop inside the hairline, clear of the
          // rounded corners above and below.
          padding: const EdgeInsets.symmetric(
            vertical: CivicSpacing.s4,
            horizontal: 1,
          ),
          child: ClipRect(
            child: CivicTheme(
              data: t.copyWith(background: face),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// An option of an open list, without the pressing.
class CivicListOption extends StatelessWidget {
  /// A row with [label].
  const CivicListOption({
    super.key,
    required this.label,
    required this.chosen,
    this.labelWidget,
    this.hovered = false,
    this.pressed = false,
    this.focused = false,
    this.enabled = true,
  });

  /// The label.
  final String label;

  /// Shown instead of [label].
  final Widget? labelWidget;

  /// Whether it is selected.
  final bool chosen;

  /// Whether the pointer is over it.
  final bool hovered;

  /// Whether it is pressed.
  final bool pressed;

  /// Whether it has the focus.
  final bool focused;

  /// Whether it can be selected.
  final bool enabled;

  /// The width of the check mark.
  static const double tick = 24;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final ink = !enabled
        ? t.textDisabled
        : focused
        ? t.onFocus
        : t.textPrimary;
    final touched = enabled && !focused && (hovered || pressed);
    return CustomPaint(
      painter: CivicSurfacePainter(
        fill: touched
            ? Color.lerp(t.surface, civicRowWash(t), pressed ? 0.8 : 0.5)!
            : t.background,
        edgeColor: t.onFocus,
        edgeHeight: 0,
        press: 0,
        focus: focused ? 1 : 0,
        focusColor: t.focus,
        barColor: t.focusBar,
      ),
      foregroundPainter: chosen && !focused
          ? _ChosenRule(color: t.action, direction: Directionality.of(context))
          : null,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: t.controlHeight),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: civicListInset(t),
            vertical: CivicSpacing.s8,
          ),
          child: Row(
            spacing: CivicSpacing.s8,
            children: [
              Expanded(
                child: civicText(
                  labelWidget ?? Text(label),
                  (chosen ? text.label : text.body).copyWith(color: ink),
                ),
              ),
              if (chosen)
                CivicGlyph(
                  RawGlyph.check,
                  size: tick,
                  color: ink,
                  applyTextScaling: true,
                )
              else
                const SizedBox(width: tick),
            ],
          ),
        ),
      ),
    );
  }
}

/// The line beside the selected option.
class _ChosenRule extends CustomPainter {
  _ChosenRule({required this.color, required this.direction});

  final Color color;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    const w = CivicMetrics.insetRule;
    final x = direction == TextDirection.rtl ? size.width - w : 0.0;
    canvas.drawRect(
      Rect.fromLTWH(x, 0, w, size.height),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_ChosenRule old) =>
      old.color != color || old.direction != direction;
}
