import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme.dart';
import 'spring_value.dart';

/// Keyboard focus in Keycap: the keyboard's backlight. A key is lit from
/// under its foot, a well through the cut round it, a row through the floor
/// along its front edge and a legend with no cap of its own in its own ink.
/// Nothing is drawn round a part.
///
/// The light is the colourway's [KeycapColors.focus]: deep by day, where a
/// pale light would not show on the plate, and bright by night.
Color keycapFocusLight(KeycapColors c) => c.focus.withValues(alpha: 1);

/// How far the foot light shows all round the foot.
const double keycapFootSpill = 2.4;

/// The spill's strength beside the light along the front.
const double keycapFootSpillAlpha = 0.85;

/// How far below the foot the light along the front reaches.
const double keycapFootFront = 5;

/// Paints the backlight spilling from under [foot] in [color]: a soft spill
/// all round, deepest along the front where the cap stands off the plate.
/// [draw] draws a rounded rectangle in the part's own outline (a shaped cap's
/// path); the canvas's own when null. What stands on the foot is painted
/// after it.
void paintKeycapFootLight(
  Canvas canvas,
  RRect foot,
  Color color, {
  void Function(RRect rect, Paint paint)? draw,
}) {
  if (color.a == 0) return;
  final put = draw ?? canvas.drawRRect;
  put(
    foot.inflate(keycapFootSpill),
    Paint()
      ..color = color.withValues(alpha: color.a * keycapFootSpillAlpha)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.2),
  );
  put(
    foot.shift(const Offset(0, keycapFootFront)).inflate(1),
    Paint()
      ..color = color
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.8),
  );
}

/// The backlight under a part that fills its box ([paintKeycapFootLight]):
/// a well's focus, a tile's, a bar's. Painted behind the part.
class KeycapFootLight extends CustomPainter {
  /// Light in [color] under a foot of [radius] ([shape] when the part is
  /// shaped), [inset] inside the box.
  const KeycapFootLight(
    this.color, {
    this.radius = BorderRadius.zero,
    this.shape,
    this.direction = TextDirection.ltr,
    this.inset = EdgeInsets.zero,
  });

  /// The light; clear paints nothing.
  final Color color;

  /// The foot's corners.
  final BorderRadius radius;

  /// The foot's outline when the part is shaped.
  final OutlinedBorder? shape;

  /// The reading direction [shape] resolves in.
  final TextDirection direction;

  /// How far inside the box the foot lies.
  final EdgeInsets inset;

  @override
  void paint(Canvas canvas, Size size) {
    if (color.a == 0 || size.isEmpty) return;
    final outline = shape;
    paintKeycapFootLight(
      canvas,
      radius.toRRect(inset.deflateRect(Offset.zero & size)),
      color,
      draw: outline == null
          ? null
          : (rect, paint) => canvas.drawPath(
              outline.getOuterPath(rect.outerRect, textDirection: direction),
              paint,
            ),
    );
  }

  @override
  bool shouldRepaint(KeycapFootLight old) =>
      old.color != color ||
      old.radius != radius ||
      old.shape != shape ||
      old.direction != direction ||
      old.inset != inset;
}

/// The backlight coming up through a well's floor under a row, a cell or a
/// day that has no cap of its own: the floor lit, deepest along the part's
/// front edge, fading toward its back. Painted behind the part's words,
/// inside its box.
class KeycapFloorLight extends CustomPainter {
  /// Light in [color] in a floor of [radius] ([shape] when shaped).
  const KeycapFloorLight(
    this.color, {
    this.radius = BorderRadius.zero,
    this.shape,
    this.direction = TextDirection.ltr,
  });

  /// The light; clear paints nothing.
  final Color color;

  /// The lit floor's corners.
  final BorderRadius radius;

  /// The lit floor's outline when the part is shaped.
  final OutlinedBorder? shape;

  /// The reading direction [shape] resolves in.
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    if (color.a == 0 || size.isEmpty) return;
    final rect = Offset.zero & size;
    final outline = shape;
    canvas.save();
    if (outline == null) {
      canvas.clipRRect(radius.toRRect(rect));
    } else {
      canvas.clipPath(outline.getOuterPath(rect, textDirection: direction));
    }
    // The floor takes a little of the light all over.
    canvas.drawRect(
      rect,
      Paint()..color = color.withValues(alpha: color.a * 0.12),
    );
    // And the most along its front edge, where the light comes up.
    final reach = math.min(18.0, size.height * 0.5);
    canvas.drawRect(
      Rect.fromLTRB(0, size.height - reach, size.width, size.height),
      Paint()
        ..shader =
            LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                color.withValues(alpha: 0),
                color.withValues(alpha: color.a * 0.45),
                color.withValues(alpha: color.a * 0.9),
              ],
              stops: const [0, 0.62, 1],
            ).createShader(
              Rect.fromLTRB(0, size.height - reach, size.width, size.height),
            ),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(KeycapFloorLight old) =>
      old.color != color ||
      old.radius != radius ||
      old.shape != shape ||
      old.direction != direction;
}

/// The backlight under a legend with no cap of its own (a link, a crumb, a
/// text key): light spilling from under the words, along their front.
/// Painted behind the words, which take the light's ink as well.
class KeycapLegendLight extends CustomPainter {
  /// Light in [color] under the words in the box, [inset] inside it.
  const KeycapLegendLight(this.color, {this.inset = EdgeInsets.zero});

  /// The light; clear paints nothing.
  final Color color;

  /// How far inside the box the words lie.
  final EdgeInsets inset;

  @override
  void paint(Canvas canvas, Size size) {
    if (color.a == 0 || size.isEmpty) return;
    final words = inset.deflateRect(Offset.zero & size);
    final bar = Rect.fromLTRB(
      words.left,
      words.bottom - 2,
      words.right,
      words.bottom + 2,
    );
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(bar.inflate(1), const Radius.circular(3)),
        Paint()
          ..color = color.withValues(alpha: color.a * 0.7)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      )
      ..drawRRect(
        RRect.fromRectAndRadius(bar, const Radius.circular(2)),
        Paint()
          ..color = color
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.6),
      );
  }

  @override
  bool shouldRepaint(KeycapLegendLight old) =>
      old.color != color || old.inset != inset;
}

/// How a part with no cap of its own shows the backlight ([KeycapLit]).
enum KeycapLight {
  /// From under the part's foot, on what it stands on ([KeycapFootLight]).
  foot,

  /// Up through the floor the part lies in ([KeycapFloorLight]).
  floor,

  /// From under the part's words ([KeycapLegendLight]).
  legend,
}

/// [child] with the keyboard's backlight behind it while [lit]: Keycap's
/// keyboard focus on a part that draws no cap. The light comes on and goes
/// off on the theme's colour motion.
///
/// ```dart
/// KeycapLit(lit: states.contains(WidgetState.focused), light: KeycapLight.floor, child: row)
/// ```
class KeycapLit extends StatelessWidget {
  /// [child], lit from behind while [lit].
  const KeycapLit({
    super.key,
    required this.lit,
    required this.child,
    this.light = KeycapLight.foot,
    this.radius = BorderRadius.zero,
    this.shape,
    this.inset = EdgeInsets.zero,
    this.color,
  });

  /// Whether the light is on.
  final bool lit;

  /// Where the light shows.
  final KeycapLight light;

  /// The part's corners.
  final BorderRadius radius;

  /// The part's outline when it is shaped.
  final OutlinedBorder? shape;

  /// How far inside the box the part lies.
  final EdgeInsets inset;

  /// The light's colour; the theme's focus light ([keycapFocusLight]) when
  /// null.
  final Color? color;

  /// The part.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final glow = color ?? keycapFocusLight(theme.colors);
    final direction = Directionality.of(context);
    return KeycapSpringValue(
      value: lit ? 1 : 0,
      spring: theme.motion.colour,
      spatial: false,
      builder: (context, t, child) {
        final now = glow.withValues(alpha: glow.a * t.clamp(0.0, 1.0));
        return CustomPaint(
          painter: switch (light) {
            KeycapLight.foot => KeycapFootLight(
              now,
              radius: radius,
              shape: shape,
              direction: direction,
              inset: inset,
            ),
            KeycapLight.floor => KeycapFloorLight(
              now,
              radius: radius,
              shape: shape,
              direction: direction,
            ),
            KeycapLight.legend => KeycapLegendLight(now, inset: inset),
          },
          child: child,
        );
      },
      child: child,
    );
  }
}

/// A flat part's floor in [color] with the backlight coming up through it
/// ([KeycapFloorLight]) in [light]: a row's, a cell's, a day's decoration.
class KeycapLitFloor extends Decoration {
  /// A floor in [color], lit in [light].
  const KeycapLitFloor({
    required this.color,
    required this.light,
    this.borderRadius = BorderRadius.zero,
    this.shape,
  });

  /// The floor.
  final Color color;

  /// The light through it; clear paints the floor alone.
  final Color light;

  /// The floor's corners.
  final BorderRadius borderRadius;

  /// The floor's outline when the part is shaped; its side is drawn.
  final OutlinedBorder? shape;

  @override
  Path getClipPath(Rect rect, TextDirection textDirection) =>
      shape?.getOuterPath(rect, textDirection: textDirection) ??
      (Path()..addRRect(borderRadius.toRRect(rect)));

  @override
  KeycapLitFloor? lerpFrom(Decoration? a, double t) => a is KeycapLitFloor
      ? KeycapLitFloor(
          color: Color.lerp(a.color, color, t)!,
          light: Color.lerp(a.light, light, t)!,
          borderRadius: BorderRadius.lerp(a.borderRadius, borderRadius, t)!,
          shape: t < 0.5 ? a.shape : shape,
        )
      : null;

  @override
  KeycapLitFloor? lerpTo(Decoration? b, double t) => b is KeycapLitFloor
      ? KeycapLitFloor(
          color: Color.lerp(color, b.color, t)!,
          light: Color.lerp(light, b.light, t)!,
          borderRadius: BorderRadius.lerp(borderRadius, b.borderRadius, t)!,
          shape: t < 0.5 ? shape : b.shape,
        )
      : null;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) =>
      _LitFloorPainter(this);

  @override
  bool operator ==(Object other) =>
      other is KeycapLitFloor &&
      other.color == color &&
      other.light == light &&
      other.borderRadius == borderRadius &&
      other.shape == shape;

  @override
  int get hashCode => Object.hash(color, light, borderRadius, shape);
}

class _LitFloorPainter extends BoxPainter {
  _LitFloorPainter(this.floor);

  final KeycapLitFloor floor;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final size = configuration.size;
    if (size == null || size.isEmpty) return;
    final rect = offset & size;
    final direction = configuration.textDirection ?? TextDirection.ltr;
    final outline = floor.shape;
    if (floor.color.a > 0) {
      final paint = Paint()..color = floor.color;
      if (outline == null) {
        canvas.drawRRect(floor.borderRadius.toRRect(rect), paint);
      } else {
        canvas.drawPath(
          outline.getOuterPath(rect, textDirection: direction),
          paint,
        );
      }
    }
    canvas
      ..save()
      ..translate(offset.dx, offset.dy);
    KeycapFloorLight(
      floor.light,
      radius: floor.borderRadius,
      shape: outline,
      direction: direction,
    ).paint(canvas, size);
    canvas.restore();
    outline?.paint(canvas, rect, textDirection: direction);
  }
}
