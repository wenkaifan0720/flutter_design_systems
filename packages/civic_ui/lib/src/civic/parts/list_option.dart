import 'content.dart';

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';
import 'paint.dart';
import 'glyph_slot.dart';

/// The surface shared by select and combobox lists: what floats in Civic,
/// as a menu, a popover and a dialog do: the field's surface (in dark mode the
/// raised band, its options on it), a control's corners, a hairline round
/// it and the soft shadow, at the field's width under it. The 2 pt text colour edge
/// stays the field's alone.
class CivicOptionSurface extends StatelessWidget {
  /// Clips [child] to the inside of the list's edge.
  const CivicOptionSurface({super.key, required this.child});

  /// The scrolling list of options.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final face = t.isDark ? t.surface : t.background;
    return DecoratedBox(
      decoration: civicFloating(
        color: face,
        hairline: t.floatingEdge,
        dark: t.isDark,
        shape: t.shapeScheme.corners.border(RawCorner.small),
      ),
      child: Padding(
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
    );
  }
}

/// One option of a list a field opens (a select's, a combobox's), in
/// Civic's own material, each state its own and none read as another:
///
/// * chosen: the text bold and ticked, standing on the inset rule in the
///   action colour, as the side navigation marks the current place, so the
///   answer is seen at a glance and never only by its tick;
/// * a pointer over it: the row greys between the list's edges (a press a
///   step deeper), a fill and never a line, so it reads as no divider and no
///   second answer;
/// * the keyboard's: the yellow plate over the text colour bar, the look's focus.
///   On the plate the chosen option keeps its bold words and tick, and its
///   inset rule gives way: a text-coloured rule at the plate's start read as a gap at
///   the list's edge in dark mode and a second, heavier edge in light mode.
///
/// Plumbing; pages never place one.
class CivicListOption extends StatelessWidget {
  /// The option saying [label].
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

  /// What it says.
  final String label;

  /// What stands in place of [label]'s words; null shows [label].
  final Widget? labelWidget;

  /// Whether it is the answer chosen.
  final bool chosen;

  /// Whether a pointer is over it.
  final bool hovered;

  /// Whether a press is held on it.
  final bool pressed;

  /// Whether the keyboard has reached it.
  final bool focused;

  /// Whether it can be chosen.
  final bool enabled;

  /// The tick's space, kept by every option so the text never move.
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
          padding: const EdgeInsets.symmetric(
            horizontal: CivicSpacing.s12,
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

/// The chosen option's inset rule, down its start.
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
