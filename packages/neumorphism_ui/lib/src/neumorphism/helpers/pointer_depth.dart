// What a pointer does to a moulded part, said in depth as every state is: a face swells off the wall, and a hollow
// that is itself the control (a box's socket, a field's well, a switch's slot) goes part of the way to its focus.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme.dart';
import 'relief.dart';

/// How much of the keyboard lift's wide pair a pointer raises round a face.
const double neumorphicHoverSwell = .6;

/// How far a hollow deepens under a pointer, of the depth its keyboard focus takes.
const double neumorphicHoverDepth = .45;

/// The pointer on a face: it swells off the wall. The wide pair of the keyboard's lift at [neumorphicHoverSwell] of
/// its strength and none of its near pair: a longer, softer shadow than the relief at rest, in the wall's own light
/// and shade, round [shape] and never over it. Never a tint. [amount] eases it in and out; [reach] scales it to a
/// small part, as the lift's does.
void neumorphicPaintHoverSwell(
  Canvas canvas,
  Path shape,
  NeumorphicColors c, {
  double amount = 1,
  double reach = 1,
  NeumorphicReliefDepth elevation = const NeumorphicReliefDepth(),
}) {
  if (amount <= 0) return;
  final d = math.max(elevation.depth, .75) * reach;
  final share = amount * neumorphicHoverSwell;
  final shade = c.shadowDeep;
  // The lit side as the keyboard's lift lights it: the day's white, and at night the wall lit toward its ink.
  final lit = c.dark
      ? Color.lerp(c.background, c.text, .7)!
      : const Color(0xFFFFFFFF);
  Paint blurred(Color color, double blur) => Paint()
    ..color = color
    ..isAntiAlias = true
    ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur / 2);
  canvas.save();
  canvas.clipPath(
    Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(shape.getBounds().inflate(40 * d + 16))
      ..addPath(shape, Offset.zero),
  );
  canvas.drawPath(
    shape.shift(c.lit(const Offset(9, 9)) * d),
    blurred(
      shade.withValues(alpha: math.min(1, shade.a * 1.5) * share),
      18 * d,
    ),
  );
  // At night the shade is lost on the wall and a wide light reads as a glow, so the lit side comes in close under the
  // edge and carries the swell: a soft lip, wider and fainter than the lift's crisp one.
  final (reachLit, blurLit, alphaLit) = c.dark
      ? (4.0, 9.0, .85)
      : (7.0, 16.0, 1.0);
  canvas.drawPath(
    shape.shift(c.lit(Offset(-reachLit, -reachLit)) * d),
    blurred(lit.withValues(alpha: alphaLit * share), blurLit * d),
  );
  canvas.restore();
}

/// The pointer on a part shaped [border] that draws its own surface ([neumorphicPaintHoverSwell]), [reach] scaling it
/// to a small part among others. Null unless [states] say a pointer is on it and nothing stronger is: a part held,
/// out of use or risen for the keys draws that instead.
CustomPainter? neumorphicPointerSwell(
  NeumorphicThemeData t,
  OutlinedBorder border,
  Set<WidgetState> states, {
  double reach = 1,
}) =>
    states.contains(WidgetState.hovered) &&
        !states.contains(WidgetState.pressed) &&
        !states.contains(WidgetState.focused) &&
        !states.contains(WidgetState.disabled)
    ? _Swell(t.colors, t.reliefDepth, border, reach)
    : null;

class _Swell extends CustomPainter {
  const _Swell(this.c, this.elevation, this.border, this.reach);
  final NeumorphicColors c;
  final NeumorphicReliefDepth elevation;
  final OutlinedBorder border;
  final double reach;

  @override
  void paint(Canvas canvas, Size size) => neumorphicPaintHoverSwell(
    canvas,
    border.getOuterPath(Offset.zero & size),
    c,
    reach: reach,
    elevation: elevation,
  );

  @override
  bool shouldRepaint(_Swell old) =>
      old.c != c ||
      old.elevation != elevation ||
      old.border != border ||
      old.reach != reach;
}

/// Whether the pressable around [child] answers a pointer by swelling its own face (a key, a row, a card).
///
/// The hollows inside such a part keep their depth under the pointer, as they do while it rises for keyboard focus:
/// the swell already says where the pointer is. A hollow that is itself the control stands under a pressable that
/// does not swell, and deepens.
class NeumorphicSwellingFace extends InheritedWidget {
  /// Marks whether [child]'s pressable swells under a pointer.
  const NeumorphicSwellingFace({
    super.key,
    required this.swells,
    required super.child,
  });

  /// Whether the pressable swells under a pointer.
  final bool swells;

  /// Whether the nearest pressable round [context] swells under a pointer; false outside one.
  static bool of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<NeumorphicSwellingFace>()
          ?.swells ??
      false;

  @override
  bool updateShouldNotify(NeumorphicSwellingFace oldWidget) =>
      oldWidget.swells != swells;
}
