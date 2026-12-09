/// What a pointer resting on a part draws: Brutal's hover.
///
/// A part on a hard shadow slides half way into it, and the press takes it
/// home. A flat part's rule goes heavy: a box in its own rule (a field, a
/// chip, a checkbox) takes a second rule's width round it, and a cell of a
/// ruled group (a segment, a row, a day) takes a rule round it inside its
/// edges, the mark a menu's row takes. Nothing is tinted: Brutal has two
/// inks, and a held part turns them over.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface.dart';
import '../theme.dart';
import 'keyed_row.dart';

/// Whether [states] are a pointer resting on a part it could press: under
/// it, in use and not held.
bool brutalPointed(Set<WidgetState> states) =>
    states.contains(WidgetState.hovered) &&
    !states.contains(WidgetState.disabled) &&
    !states.contains(WidgetState.pressed);

/// How far a part on a hard shadow has slid into it in [states]: home while
/// held, half way under a pointer.
double brutalTravel(Set<WidgetState> states) =>
    states.contains(WidgetState.disabled)
    ? 0
    : states.contains(WidgetState.pressed)
    ? 1
    : states.contains(WidgetState.hovered)
    ? 0.5
    : 0;

/// What marks a flat cell in [states]: the keyboard's bar inside its lower
/// edge in [focus], or, under a pointer, a rule round it inside its edges in
/// [ink]. Nothing at rest.
CustomPainter? brutalCellMark(
  Set<WidgetState> states, {
  required Color focus,
  required Color ink,
}) => states.contains(WidgetState.focused)
    ? BrutalInsetFocusPainter(focus)
    : brutalPointed(states)
    ? BrutalKeyedRowPainter(ink)
    : null;

/// A flat box in its own rule (a field, a chip, a checkbox), moving to
/// [decoration] as an [AnimatedBrutalSurface] does. Under a pointer its rule
/// goes heavy: a second rule's width round it, outside its edges, so what
/// stands in it keeps its room.
class BrutalRuledSurface extends StatelessWidget {
  /// [child] on a surface that moves to [decoration], in [states].
  const BrutalRuledSurface({
    super.key,
    required this.states,
    required this.decoration,
    this.motion,
    this.child,
  });

  /// The part's states.
  final Set<WidgetState> states;

  /// The surface to arrive at.
  final BrutalSurfaceDecoration decoration;

  /// How it moves: null for the theme's [BrutalMotion.press].
  final RawMotion? motion;

  /// What stands on the surface.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final width = decoration.borderWidth ?? theme.borderWidth;
    final corners = decoration.corners;
    return CustomPaint(
      foregroundPainter:
          brutalPointed(states) && decoration.border.a > 0 && width > 0
          ? BrutalHeavyRulePainter(
              color: decoration.border,
              width: width,
              shape:
                  decoration.shape ??
                  (corners == null
                      ? null
                      : theme.cornerScale.borderOf(corners)) ??
                  theme.shape,
              direction: Directionality.of(context),
            )
          : null,
      child: AnimatedBrutalSurface(
        decoration: decoration,
        motion: motion,
        child: child,
      ),
    );
  }
}

/// A second rule round a box, outside its edges: [width] of [color] along
/// its [shape] (a square box's when null).
class BrutalHeavyRulePainter extends CustomPainter {
  /// A rule of [width] in [color] round the box.
  BrutalHeavyRulePainter({
    required this.color,
    required this.width,
    this.shape,
    this.direction = TextDirection.ltr,
  });

  /// The colour of the rule.
  final Color color;

  /// How wide it is.
  final double width;

  /// The box's outline.
  final OutlinedBorder? shape;

  /// The direction [shape] is read in.
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final shaped = shape;
    if (shaped == null) {
      canvas.drawRect(
        box.inflate(width / 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..color = color,
      );
      return;
    }
    // The band between the two outlines, filled by the even-odd rule.
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addPath(
          shaped.getOuterPath(box.inflate(width), textDirection: direction),
          Offset.zero,
        )
        ..addPath(
          shaped.getOuterPath(box, textDirection: direction),
          Offset.zero,
        ),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(BrutalHeavyRulePainter old) =>
      old.color != color ||
      old.width != width ||
      old.shape != shape ||
      old.direction != direction;
}
