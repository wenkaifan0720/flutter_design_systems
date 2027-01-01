/// Keycap's surfaces: raised like a key ([KeycapCap]), recessed ([KeycapWell]),
/// and flat over the page ([KeycapPanel]).
library;

import 'dart:math' as math;
import 'dart:ui' show PointMode, lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'foot_light.dart';
import 'parts/backlight.dart';
import 'theme.dart';

/// How a [KeycapCap] is drawn: its colours, its corners, how far it is pressed
/// and the light round it. [keycapKeyDecoration] makes that of a button.
@immutable
class KeycapCapDecoration with Diagnosticable {
  /// A decoration with every value given.
  const KeycapCapDecoration({
    required this.top,
    required this.wall,
    required this.front,
    required this.legend,
    required this.edge,
    required this.shadow,
    this.back,
    this.backlight = const Color(0x00000000),
    this.glow = KeycapGlow.halo,
    this.focus = const Color(0x00000000),
    this.radius = KeycapMetrics.keyRadius,
    this.shape,
    this.edgeWidth = 1,
    this.dish = KeycapDish.cylindrical,
    this.finish = KeycapFinish.smooth,
    this.travel = 0,
    this.sculpt = 1,
    this.depth = 1,
    this.shadows,
  });

  /// The decoration of a button in the colours [cap] that isn't pressed.
  ///
  /// ```dart
  /// final face = KeycapCapDecoration.of(theme.colors.alpha, theme.colors);
  /// ```
  factory KeycapCapDecoration.of(KeycapCapColors cap, KeycapColors colors) =>
      KeycapCapDecoration(
        top: cap.top,
        wall: cap.wall,
        front: cap.front,
        legend: cap.legend,
        back: keycapGivenBack(cap),
        edge: colors.edge,
        shadow: colors.shadow.withValues(
          alpha: colors.brightness == Brightness.light ? 0.26 : 0.6,
        ),
      );

  /// The colour of the top.
  final Color top;

  /// The colour of the left, the right and the back side.
  final Color wall;

  /// The colour of the front side.
  final Color front;

  /// The colour of the back side; null mixes it from [top] and [wall].
  final Color? back;

  // The back wall as drawn.
  Color get _backWall => back ?? Color.lerp(top, wall, 0.35)!;

  /// The colour of the text and the icons on it.
  final Color legend;

  /// The colour of the thin line round it.
  final Color edge;

  /// The colour of its shadow; transparent for none.
  final Color shadow;

  /// The colour of the light below it.
  final Color backlight;

  /// How the [backlight] shows: softly round it, or as a thin line.
  final KeycapGlow glow;

  /// The colour of the ring for the keyboard focus; transparent without the
  /// focus.
  final Color focus;

  /// The corner radius.
  final double radius;

  /// A shape of your own in place of the corners; null uses the [radius].
  final OutlinedBorder? shape;

  /// The width of the line in the colour [edge].
  final double edgeWidth;

  /// How the top is curved.
  final KeycapDish dish;

  /// The finish of the top.
  final KeycapFinish finish;

  /// How far it is pressed: 0 is not at all, 1 is all the way, and 0.55 is for
  /// a button that is switched on.
  final double travel;

  /// How much of its relief shows: 1 is all of it, and 0 is a flat surface,
  /// such as of a disabled button.
  final double sculpt;

  /// How high it is, and how far it goes down when it is pressed. 1 is the
  /// default, and 0 is flat and doesn't move.
  final double depth;

  /// Shadows of your own in place of the [shadow]; null keeps that.
  final List<BoxShadow>? shadows;

  /// A copy with the given values replaced.
  KeycapCapDecoration copyWith({
    Color? top,
    Color? wall,
    Color? front,
    Color? legend,
    Color? back,
    Color? edge,
    Color? shadow,
    Color? backlight,
    KeycapGlow? glow,
    Color? focus,
    double? radius,
    OutlinedBorder? shape,
    double? edgeWidth,
    KeycapDish? dish,
    KeycapFinish? finish,
    double? travel,
    double? sculpt,
    double? depth,
    List<BoxShadow>? shadows,
  }) => KeycapCapDecoration(
    top: top ?? this.top,
    wall: wall ?? this.wall,
    front: front ?? this.front,
    legend: legend ?? this.legend,
    back: back ?? this.back,
    edge: edge ?? this.edge,
    shadow: shadow ?? this.shadow,
    backlight: backlight ?? this.backlight,
    glow: glow ?? this.glow,
    focus: focus ?? this.focus,
    radius: radius ?? this.radius,
    shape: shape ?? this.shape,
    edgeWidth: edgeWidth ?? this.edgeWidth,
    dish: dish ?? this.dish,
    finish: finish ?? this.finish,
    travel: travel ?? this.travel,
    sculpt: sculpt ?? this.sculpt,
    depth: depth ?? this.depth,
    shadows: shadows ?? this.shadows,
  );

  /// This decoration for a disabled button: flat, without a shadow, and in a
  /// colour nearer to [background]. Its text gets the colour [text].
  KeycapCapDecoration disabled(Color background, Color text) {
    final plate = Color.lerp(top, background, 0.55)!;
    return copyWith(
      top: plate,
      wall: plate,
      front: plate,
      back: back == null ? null : plate,
      legend: text,
      shadow: shadow.withValues(alpha: 0),
      backlight: backlight.withValues(alpha: 0),
      travel: 0,
      sculpt: 0,
      shadows: shadows == null ? null : const <BoxShadow>[],
    );
  }

  /// This decoration without a raised surface: only its text, on [plate] and
  /// with a line in [edge], if they are given.
  KeycapCapDecoration printed({Color? plate, Color? edge, Color? legend}) =>
      copyWith(
        top: plate ?? top.withValues(alpha: 0),
        wall: (plate ?? wall).withValues(alpha: 0),
        front: (plate ?? front).withValues(alpha: 0),
        back: (plate ?? _backWall).withValues(alpha: 0),
        edge: edge ?? this.edge.withValues(alpha: 0),
        shadow: shadow.withValues(alpha: 0),
        backlight: backlight.withValues(alpha: 0),
        legend: legend,
        travel: 0,
        shadows: shadows == null ? null : const <BoxShadow>[],
      );

  /// Between [a] and [b] at [t].
  static KeycapCapDecoration lerp(
    KeycapCapDecoration a,
    KeycapCapDecoration b,
    double t,
  ) {
    if (identical(a, b)) return a;
    Color c(Color x, Color y) => Color.lerp(x, y, t)!;
    return KeycapCapDecoration(
      top: c(a.top, b.top),
      wall: c(a.wall, b.wall),
      front: c(a.front, b.front),
      legend: c(a.legend, b.legend),
      back: a.back == null && b.back == null
          ? null
          : c(a._backWall, b._backWall),
      edge: c(a.edge, b.edge),
      shadow: c(a.shadow, b.shadow),
      backlight: c(a.backlight, b.backlight),
      glow: t < 0.5 ? a.glow : b.glow,
      focus: c(a.focus, b.focus),
      radius: lerpDouble(a.radius, b.radius, t)!,
      shape: a.shape != null && b.shape != null
          ? ShapeBorder.lerp(a.shape, b.shape, t) as OutlinedBorder?
          : (t < 0.5 ? a.shape : b.shape),
      edgeWidth: lerpDouble(a.edgeWidth, b.edgeWidth, t)!,
      dish: t < 0.5 ? a.dish : b.dish,
      finish: KeycapFinish.lerp(a.finish, b.finish, t),
      travel: lerpDouble(a.travel, b.travel, t)!,
      sculpt: lerpDouble(a.sculpt, b.sculpt, t)!,
      depth: lerpDouble(a.depth, b.depth, t)!,
      shadows: a.shadows == null && b.shadows == null
          ? null
          : BoxShadow.lerpList(a.shadows ?? const [], b.shadows ?? const [], t),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is KeycapCapDecoration &&
      other.top == top &&
      other.wall == wall &&
      other.front == front &&
      other.legend == legend &&
      other.back == back &&
      other.edge == edge &&
      other.shadow == shadow &&
      other.backlight == backlight &&
      other.glow == glow &&
      other.focus == focus &&
      other.radius == radius &&
      other.shape == shape &&
      other.edgeWidth == edgeWidth &&
      other.dish == dish &&
      other.finish == finish &&
      other.travel == travel &&
      other.sculpt == sculpt &&
      other.depth == depth &&
      listEquals(other.shadows, shadows);

  @override
  int get hashCode => Object.hash(
    top,
    wall,
    front,
    legend,
    back,
    edge,
    shadow,
    backlight,
    glow,
    focus,
    radius,
    shape,
    edgeWidth,
    dish,
    finish,
    travel,
    sculpt,
    depth,
    shadows == null ? null : Object.hashAll(shadows!),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('top', top))
      ..add(ColorProperty('legend', legend))
      ..add(ColorProperty('back', back, defaultValue: null))
      ..add(DoubleProperty('travel', travel))
      ..add(DoubleProperty('sculpt', sculpt, defaultValue: 1))
      ..add(DoubleProperty('depth', depth, defaultValue: 1))
      ..add(
        IterableProperty<BoxShadow>('shadows', shadows, defaultValue: null),
      );
  }
}

/// [face] for a component with an error: a little more red.
KeycapCapDecoration keycapWrongFace(KeycapCapDecoration face, KeycapColors c) {
  Color tint(Color plastic) =>
      Color.lerp(plastic, c.danger.top, 0.22)!.withValues(alpha: plastic.a);
  final back = face.back;
  return face.copyWith(
    top: tint(face.top),
    wall: tint(face.wall),
    front: tint(face.front),
    back: back == null ? null : tint(back),
  );
}

/// The outline from a component's [style] in its current state; null if it sets
/// none.
BorderSide? keycapStateSide(
  RawStyleOf style, {
  Color? errorColor,
  Color? background,
}) {
  final side = style.side;
  final edge = style.sideColor;
  final ordinary = side?.color ?? edge;
  if (ordinary == null) return null;
  final border = side ?? const BorderSide();
  if (border.style == BorderStyle.none) {
    return border.copyWith(color: const Color(0x00000000));
  }
  final error = style.states.contains(WidgetState.error);
  final disabled = style.states.contains(WidgetState.disabled);
  if (!error && !disabled) return border.copyWith(color: edge ?? ordinary);
  final rest = style.at(
    style.states.difference(const {WidgetState.error, WidgetState.disabled}),
  );
  if (side != null && side.color != rest.side?.color) return side;
  if (edge != null && edge != rest.sideColor) {
    return border.copyWith(color: edge);
  }
  if (error && errorColor != null) return border.copyWith(color: errorColor);
  // A disabled key retains 45 percent of its plastic. Its app rim fades with it.
  final faint = ordinary.withValues(alpha: ordinary.a * .45);
  return border.copyWith(
    color: background == null ? faint : Color.alphaBlend(faint, background),
  );
}

/// Puts a style on a [KeycapCapDecoration]: its colours, corners, outline,
/// depth and shadows.
extension KeycapStyleFace on RawStyleOf {
  /// [decoration] with the values of this style.
  KeycapCapDecoration on(
    KeycapCapDecoration decoration, [
    RawCornerScale? scale,
    RawCorner step = RawCorner.small,
  ]) {
    final fill = backgroundColor;
    var out = decoration;
    if (fill != null) {
      final wall = Color.lerp(fill, const Color(0xFF000000), 0.12)!;
      out = out.copyWith(
        top: fill,
        wall: wall,
        front: Color.lerp(fill, const Color(0xFF000000), 0.28),
        back: out.back == null ? null : Color.lerp(fill, wall, 0.35),
      );
    }
    final tint = overlayColor?.resolve(states);
    if (tint != null && tint.a > 0) {
      out = out.copyWith(top: Color.alphaBlend(tint, out.top));
    }
    final fg = foregroundColor;
    if (fg != null) out = out.copyWith(legend: fg);
    final stroke = keycapStateSide(this, errorColor: decoration.edge);
    if (stroke != null) {
      out = out.copyWith(
        edge: stroke.color,
        edgeWidth: side?.width ?? out.edgeWidth,
      );
    }
    final given = shape;
    final radii = borderRadius;
    final steps = corners;
    if (given != null) {
      out = out.copyWith(shape: given);
    } else if (radii != null) {
      final style = (scale ?? keycapShapeScheme.corners).style;
      out = out.copyWith(
        shape: style == RawCornerStyle.round
            ? RoundedRectangleBorder(borderRadius: radii)
            : RawCornerBorder(style: style, borderRadius: radii),
      );
    } else if (steps != null) {
      out = out.copyWith(
        shape: (scale ?? keycapShapeScheme.corners).borderOf(
          steps.over(RawCorners.all(step)),
        ),
      );
    }
    final deep = depth;
    if (deep != null) out = out.copyWith(depth: deep);
    final cast = shadows;
    if (cast != null) out = out.copyWith(shadows: cast);
    return out;
  }
}

/// A raised surface like a key of a keyboard, drawn as [decoration] says, with
/// [child] on top. To let it move when it is pressed, use an
/// [AnimatedKeycapCap].
///
/// ```dart
/// KeycapCap(decoration: KeycapCapDecoration.of(colors.alpha, colors), walls: theme.profile.walls(48), child: const Text('Save'))
/// ```
class KeycapCap extends StatelessWidget {
  /// A raised surface with [child].
  const KeycapCap({
    super.key,
    required this.decoration,
    required this.walls,
    this.seated = true,
    this.child,
  });

  /// How it is drawn.
  final KeycapCapDecoration decoration;

  /// How much of its sides shows when it isn't pressed.
  final KeycapWalls walls;

  /// Whether it has a small recess round it when it is on a card or a sheet.
  /// Set it to false for a knob on a track, or for something that floats over
  /// the page.
  final bool seated;

  /// The content.
  final Widget? child;

  /// How far a surface with these [walls] goes down when it is pressed.
  static double depth(KeycapWalls walls) => walls.front * 0.5;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final walls = _deep(this.walls, decoration.depth);
    final dy = decoration.travel * depth(walls);
    // A cap that stands on a card or a sheet sits in a socket cut into it;
    // on the plate (no host given) it stands as it is, at no cost.
    final ground = KeycapGroundScope.of(context);
    final stands =
        seated &&
        theme.sockets &&
        decoration.top.a == 1 &&
        (decoration.shadows != null || decoration.shadow.a > 0);
    final seat =
        stands && (ground == KeycapGround.card || ground == KeycapGround.sheet)
        ? _Seat.of(theme)
        : null;
    return CustomPaint(
      painter: _CapPainter(
        decoration,
        walls,
        Directionality.of(context),
        seat: seat,
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          walls.side,
          walls.back,
          walls.side,
          walls.front,
        ),
        child: Transform.translate(
          offset: Offset(0, dy),
          child: DefaultTextStyle.merge(
            style: TextStyle(color: decoration.legend),
            child: IconTheme.merge(
              data: IconThemeData(color: decoration.legend),
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<KeycapCapDecoration>('decoration', decoration),
    );
  }
}

// [walls] standing [depth] of their height ([KeycapCapDecoration.depth]).
KeycapWalls _deep(KeycapWalls walls, double depth) => depth == 1
    ? walls
    : (
        side: walls.side * depth,
        back: walls.back * depth,
        front: walls.front * depth,
      );

/// A [KeycapCap] that moves to each new [decoration], such as when it is
/// pressed.
///
/// ```dart
/// AnimatedKeycapCap(decoration: pressed ? down : up, walls: walls, child: label)
/// ```
class AnimatedKeycapCap extends StatefulWidget {
  /// A raised surface that moves to [decoration].
  const AnimatedKeycapCap({
    super.key,
    required this.decoration,
    required this.walls,
    this.motion,
    this.seated = true,
    this.child,
  });

  /// How it is drawn; a new one starts a change.
  final KeycapCapDecoration decoration;

  /// How much of its sides shows when it isn't pressed.
  final KeycapWalls walls;

  /// Whether it has a small recess round it when it is on a card or a sheet;
  /// see [KeycapCap.seated].
  final bool seated;

  /// How it moves; null uses the values of the theme.
  final RawMotion? motion;

  /// The content.
  final Widget? child;

  @override
  State<AnimatedKeycapCap> createState() => _AnimatedKeycapCapState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<KeycapCapDecoration>('decoration', decoration),
    );
  }
}

class _AnimatedKeycapCapState extends State<AnimatedKeycapCap>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(vsync: this)
    ..value = 1;
  late KeycapCapDecoration _from = widget.decoration;
  late KeycapCapDecoration _to = widget.decoration;

  KeycapCapDecoration get _now =>
      _t.value >= 1 ? _to : KeycapCapDecoration.lerp(_from, _to, _t.value);

  @override
  void didUpdateWidget(AnimatedKeycapCap old) {
    super.didUpdateWidget(old);
    if (widget.decoration == _to) return;
    final now = _now;
    final down = widget.decoration.travel > now.travel + 0.01;
    final up = widget.decoration.travel < now.travel - 0.01;
    final motion = KeycapTheme.of(context).motion;
    final s =
        widget.motion ??
        (down && widget.decoration.travel >= 0.9
            ? motion.press
            : up && now.travel >= 0.9 && widget.decoration.travel < 0.1
            ? motion.release
            : down || up
            ? motion.latch
            : motion.colour);
    _from = now;
    _to = widget.decoration;
    _t.value = 0;
    s.drive(_t, 1, mode: RawMotionScope.of(context));
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _t,
    child: widget.child,
    builder: (context, child) => KeycapCap(
      decoration: _now,
      walls: widget.walls,
      seated: widget.seated,
      child: child,
    ),
  );
}

// How wide the light lies along the front of a cut of [depth]: a pixel, less
// in a cut shallower than one.
double _lipOf(double depth) => math.min(1, depth);

// The colours of a cut's edge from its back to its front: in shade behind,
// lit in front, plain where nothing is cut.
List<Color> _cutEdge(Color edge, Color shade, Color lip, double depth) {
  final cut = _lipOf(depth);
  Color on(Color over) =>
      Color.alphaBlend(over.withValues(alpha: over.a * cut), edge);
  return [on(shade), edge, on(lip)];
}

// The socket a cap sits in on a card or a sheet: a well cut to the cap's
// foot, in the well's own colours.
@immutable
class _Seat {
  const _Seat(this.floor, this.shade, this.lip, this.edge, this.depth);

  factory _Seat.of(KeycapThemeData theme) {
    final c = theme.colors;
    return _Seat(c.well, c.wellShade, c.wellLip, c.edge, theme.wellDepth);
  }

  final Color floor;
  final Color shade;
  final Color lip;
  final Color edge;

  // How deep the socket is cut.
  final double depth;

  // How far the cut stands off the cap's foot.
  static const double gap = 2.5;

  @override
  bool operator ==(Object other) =>
      other is _Seat &&
      other.floor == floor &&
      other.shade == shade &&
      other.lip == lip &&
      other.edge == edge &&
      other.depth == depth;

  @override
  int get hashCode => Object.hash(floor, shade, lip, edge, depth);
}

/// How far the recess round a button reaches past the button at [context]; 0
/// unless it is on a card or a sheet. Not exported.
double keycapSocketReach(BuildContext context) {
  final ground = KeycapGroundScope.of(context);
  return KeycapTheme.of(context).sockets &&
          (ground == KeycapGround.card || ground == KeycapGround.sheet)
      ? _Seat.gap
      : 0;
}

// Fills [box] with [color] but for itself moved by [by]. The canvas is clipped to it, or, of a [shape], needs no clip.
// As one outline with a hole in it the web's engine would draw a picture as large as the card for it, in every frame, and
// another for a clip that is no round box; a round box within a plain one costs none.
void _fillAround(
  Canvas canvas,
  RRect box,
  Offset by,
  Color color, {
  required OutlinedBorder? shape,
  required TextDirection direction,
}) {
  if (shape != null) {
    return paintInnerShadow(
      canvas,
      box,
      color: color,
      sigma: 0,
      offset: by,
      shape: shape,
      textDirection: direction,
      clip: true,
    );
  }
  final hole = box.shift(by);
  canvas.drawDRRect(
    RRect.fromRectAndRadius(hole.outerRect.inflate(24), Radius.zero),
    RawClipRRect.outlineOf(hole),
    Paint()..color = color,
  );
}

class _CapPainter extends CustomPainter {
  _CapPainter(this.face, this.walls, this.direction, {this.seat});

  final KeycapCapDecoration face;
  final KeycapWalls walls;
  final TextDirection direction;
  final _Seat? seat;

  // The cap's shadow on the case, or the shadows a style gave it, each round
  // its foot. As under a real key it is as long and as soft as the cap stands
  // high: away from the light, which comes from the top at the reading start,
  // by a third or so of its front wall. It draws in as the cap goes down, and
  // under one pressed home little more is left than the dark along its foot.
  void _cast(Canvas canvas, RRect foot) {
    final given = face.shadows;
    if (given != null) {
      for (final s in given) {
        final cast = foot.shift(s.offset).inflate(s.spreadRadius);
        if (s.blurStyle == BlurStyle.normal) {
          _soft(canvas, cast, s.color, s.blurSigma);
        } else {
          _draw(canvas, cast, s.toPaint());
        }
      }
      return;
    }
    final shadow = face.shadow;
    if (shadow.a == 0) return;
    // A flat key, too, stands a little over the case.
    final high =
        (2 + 0.9 * walls.front) * (1 - 0.85 * face.travel.clamp(0.0, 1.0));
    final long = 0.6 + 0.38 * high;
    final away = direction == TextDirection.ltr ? 0.4 : -0.4;
    _soft(
      canvas,
      foot.shift(Offset(long * away, long)),
      shadow,
      0.8 + 0.32 * high,
    );
    _soft(canvas, foot.shift(const Offset(0, 0.6)), shadow, 0.9);
  }

  // A shaped cap (a bevel, a notch) draws each outline as its shape's path over
  // the rounded rectangle's box; a round one draws the rectangle.
  Path _outline(RRect box) =>
      face.shape!.getOuterPath(box.outerRect, textDirection: direction);

  void _draw(Canvas canvas, RRect box, Paint paint) => face.shape == null
      ? canvas.drawRRect(box, paint)
      : paintShape(
          canvas,
          face.shape!,
          box.outerRect,
          paint,
          textDirection: direction,
        );

  // The same in [color] with a soft edge.
  void _soft(Canvas canvas, RRect box, Color color, double sigma) =>
      paintSoftShadow(
        canvas,
        box,
        color: color,
        sigma: sigma,
        shape: face.shape,
        textDirection: direction,
      );

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final f = face;
    final travel = f.travel.clamp(0.0, 1.0);
    final dy = f.travel * KeycapCap.depth(walls);
    final r = math.min(f.radius, math.min(size.width, size.height) / 2);
    final shape = f.shape;
    Path outline(RRect box) => _outline(box);
    void draw(RRect box, Paint paint) => _draw(canvas, box, paint);

    // The cap sinks into the case as it travels: its foot's top comes down
    // with its top face, so the front wall shortens by as much, and the side
    // walls narrow as the skirt goes below the plate.
    final side = walls.side * (1 - 0.3 * travel);
    final foot = RRect.fromRectAndRadius(
      Rect.fromLTRB(0, dy, size.width, size.height),
      Radius.circular(r),
    );
    final faceRect = Rect.fromLTRB(
      side,
      walls.back + dy,
      size.width - side,
      size.height - walls.front + dy,
    );

    // On a card or a sheet the cap sits in a socket cut into its host: the
    // cut's floor, the plate's thickness along its back edge and the light
    // caught along its front. The cap's shadow and its light stay in the cut.
    final seat = this.seat;
    if (seat != null) {
      // Its shadow runs on over the cut's edge onto the host.
      _cast(canvas, foot);
      const g = _Seat.gap;
      final cut = RRect.fromRectAndRadius(
        Rect.fromLTRB(-g, -g, size.width + g, size.height + g + 0.5),
        Radius.circular(r + g),
      );
      draw(cut, Paint()..color = seat.floor);
      canvas.save();
      if (shape == null) canvas.clipRRect(RawClipRRect.outlineOf(cut));
      _fillAround(
        canvas,
        cut,
        Offset(0, seat.depth),
        seat.shade,
        shape: shape,
        direction: direction,
      );
      _fillAround(
        canvas,
        cut,
        Offset(0, -_lipOf(seat.depth)),
        seat.lip,
        shape: shape,
        direction: direction,
      );
      canvas.restore();
      draw(
        cut.deflate(0.5),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..shader = RawLinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: _cutEdge(seat.edge, seat.shade, seat.lip, seat.depth),
            stops: const [0, 0.35, 1],
          ).createShader(cut.outerRect),
      );
      canvas.save();
      if (shape == null) {
        canvas.clipRRect(RawClipRRect.outlineOf(cut.deflate(1)));
      } else {
        canvas.clipPath(outline(cut.deflate(1)));
      }
    }
    // The lamp lies under the cap: through one that is coming or going its light
    // shows round the foot alone.
    void lamp(VoidCallback paint) {
      if (f.wall.a >= 1) return paint();
      canvas
        ..save()
        ..clipPath(
          Path()
            ..fillType = PathFillType.evenOdd
            ..addRect(foot.outerRect.inflate(40))
            ..addPath(
              shape == null ? (Path()..addRRect(foot)) : outline(foot),
              Offset.zero,
            ),
        );
      paint();
      canvas.restore();
    }

    // The backlight, under a lit cap in dark mode: a soft spill on the case
    // under the cap's shadow.
    if (f.backlight.a > 0 && f.glow == KeycapGlow.halo) {
      lamp(() => _soft(canvas, foot.inflate(1), f.backlight, 7));
    }
    _cast(canvas, foot);
    // Or the light in the seam round the foot, over the shadow: a thin line
    // along the sides, deepest along the front where the cap stands off the
    // plate, sinking with the cap.
    if (f.backlight.a > 0 && f.glow == KeycapGlow.seam) {
      lamp(() {
        _soft(
          canvas,
          foot.inflate(1.2).shift(const Offset(0, 1.4)),
          f.backlight,
          1.1,
        );
        _soft(
          canvas,
          foot.inflate(0.6).shift(const Offset(0, 0.6)),
          Color.lerp(f.backlight, const Color(0xFFFFFFFF), 0.35)!,
          0.5,
        );
      });
    }

    // Keyboard focus: the backlight comes on under the cap, spilling from
    // under its foot, deepest along the front. In a socket it fills the cut.
    final cap = math.max(f.top.a, f.wall.a);
    if (f.focus.a > 0 && cap < 1) {
      // A key with no cap of its own (a place not chosen) has nothing to
      // hide the light under: it comes up through the floor the legend lies
      // on, the most along the front. It goes as a cap comes.
      final light = f.focus.withValues(alpha: f.focus.a * (1 - cap));
      final floor = foot.outerRect;
      final reach = math.min(18.0, floor.height * 0.5);
      final front = Rect.fromLTRB(
        floor.left,
        floor.bottom - reach,
        floor.right,
        floor.bottom,
      );
      canvas.save();
      if (shape == null) {
        canvas.clipRRect(RawClipRRect.outlineOf(foot));
      } else {
        canvas.clipPath(outline(foot));
      }
      canvas.drawRect(
        floor,
        Paint()..color = light.withValues(alpha: light.a * 0.12),
      );
      canvas.drawRect(
        front,
        Paint()
          ..shader = RawLinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              light.withValues(alpha: 0),
              light.withValues(alpha: light.a * 0.45),
              light.withValues(alpha: light.a * 0.9),
            ],
            stops: const [0, 0.62, 1],
          ).createShader(front),
      );
      canvas.restore();
    }
    if (f.focus.a > 0 && cap > 0) {
      final light = f.focus.withValues(alpha: f.focus.a * cap);
      // Through a cap that is coming or going it shows round the foot alone.
      if (cap < 1) {
        canvas
          ..save()
          ..clipPath(
            Path()
              ..fillType = PathFillType.evenOdd
              ..addRect(foot.outerRect.inflate(40))
              ..addPath(
                shape == null ? (Path()..addRRect(foot)) : outline(foot),
                Offset.zero,
              ),
          );
      }
      if (seat != null) {
        // The cut fills with light from its front: faint along the back and
        // the sides' upper run, full along the front.
        final cut = foot.outerRect.inflate(6);
        canvas.drawRect(
          cut,
          Paint()
            ..shader = RawLinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                light.withValues(alpha: light.a * 0.06),
                light.withValues(alpha: light.a * 0.3),
                light,
              ],
              stops: const [0, 0.55, 1],
            ).createShader(cut),
        );
      }
      paintKeycapFootLight(
        canvas,
        foot,
        light,
        outline: shape,
        direction: direction,
      );
      if (cap < 1) canvas.restore();
    }
    if (seat != null) canvas.restore();
    // And comes up over the socket's front lip onto the host.
    if (seat != null && f.focus.a > 0) {
      final color = f.focus.withValues(alpha: f.focus.a * 0.9);
      final box = RawCornerBorder.outsetRRect(
        foot,
        2,
      ).shift(const Offset(0, 5));
      paintSoftShadow(
        canvas,
        box,
        color: color,
        sigma: 2,
        shape: shape == null ? null : keycapAround(shape, 2),
        textDirection: direction,
      );
    }

    // The skirt: the side walls, the back catching the light and the deep
    // front, meeting at the corners along the diagonals as moulded walls do.
    // A browser clips to four straight sides or a round box as it draws, and to
    // another shape by a mask it paints in script, again in every frame: of a
    // shape, the foot is drawn within each wall.
    void wall(Path side, Paint paint) {
      if (shape == null) return canvas.drawPath(side, paint);
      canvas
        ..save()
        ..clipPath(side);
      draw(foot, paint);
      canvas.restore();
    }

    canvas.save();
    if (shape == null) {
      canvas
        ..clipRRect(RawClipRRect.outlineOf(foot))
        ..drawRect(foot.outerRect, Paint()..color = f.wall);
    } else {
      draw(foot, Paint()..color = f.wall);
    }
    wall(
      Path()
        ..moveTo(0, dy)
        ..lineTo(size.width, dy)
        ..lineTo(faceRect.right, faceRect.top)
        ..lineTo(faceRect.left, faceRect.top)
        ..close(),
      Paint()..color = f._backWall,
    );
    wall(
      Path()
        ..moveTo(faceRect.left, faceRect.bottom)
        ..lineTo(faceRect.right, faceRect.bottom)
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close(),
      Paint()
        ..shader =
            RawLinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              // Darkened in the front's own opacity: a clear cap (a place
              // not chosen) leaves no shadow of a skirt on the case.
              // A metal ring's rim (a cap with a back of its own) takes no
              // colour from the cap's top.
              colors: [
                f.back == null ? Color.lerp(f.front, f.top, 0.18)! : f.front,
                Color.lerp(
                  f.front,
                  const Color(0xFF000000),
                  0.06 * f.sculpt,
                )!.withValues(alpha: f.front.a),
              ],
            ).createShader(
              Rect.fromLTRB(0, faceRect.bottom, size.width, size.height),
            ),
    );
    canvas.restore();

    // The dished top face, smaller than the skirt: shaded under the back
    // rim, lighter toward the front where the dish turns up to the light,
    // and shaded softly all round its edge where it curves down. Every shade
    // keeps the plastic's own opacity, so a clear cap (a place in the
    // navigation that is not current) stays clear.
    final faceR = math.max(3.0, r - side * 0.6);
    final top = RRect.fromRectAndRadius(faceRect, Radius.circular(faceR));
    final dark = f.top.computeLuminance() < 0.2;
    draw(
      top,
      Paint()
        ..shader = switch (f.dish) {
          KeycapDish.cylindrical => _cylinder(f, dark, faceRect),
          // A bowl: deepest a little behind its middle, lit round its rim,
          // stretched along a wide or tall face so it fits the face whole.
          KeycapDish.spherical => RawRadialGradient(
            center: const Alignment(0, -0.3),
            radius: 0.9,
            transform: const _AlongFace(),
            colors: [
              Color.lerp(
                f.top,
                const Color(0xFF000000),
                (dark ? 0.12 : 0.07) * f.sculpt,
              )!.withValues(alpha: f.top.a),
              f.top,
              Color.lerp(
                f.top,
                const Color(0xFFFFFFFF),
                (dark ? 0.07 : 0.11) * f.sculpt,
              )!.withValues(alpha: f.top.a),
            ],
            stops: const [0, 0.55, 1],
          ).createShader(faceRect),
          KeycapDish.flat => RawLinearGradient(
            colors: [f.top, f.top],
          ).createShader(faceRect),
        },
    );
    if (f.dish != KeycapDish.flat && f.top.a > 0 && f.sculpt > 0) {
      final shade = const Color(0xFF000000)
          .withValues(alpha: (dark ? 0.16 : 0.10) * f.top.a * f.sculpt);
      canvas.save();
      if (shape == null) {
        canvas.clipRRect(RawClipRRect.outlineOf(top));
      } else {
        canvas.clipPath(outline(top));
      }
      paintInnerShadow(
        canvas,
        top,
        color: shade,
        sigma: 2.2,
        shape: shape,
        textDirection: direction,
      );
      canvas.restore();
    }
    // The finish: a gloss across the top of the face, a matte grain.
    final finish = f.finish;
    if (f.top.a > 0 && f.sculpt > 0) {
      if (finish.sheen > 0) {
        final shine = const Color(0xFFFFFFFF)
            .withValues(alpha: finish.sheen * f.top.a * f.sculpt);
        draw(
          top,
          Paint()
            ..shader = RawLinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                shine.withValues(alpha: shine.a * (dark ? 0.22 : 0.42)),
                shine.withValues(alpha: shine.a * (dark ? 0.06 : 0.12)),
                shine.withValues(alpha: 0),
              ],
              stops: const [0, 0.4, 0.62],
            ).createShader(faceRect),
        );
      }
      if (finish.grain > 0) {
        canvas
          ..save()
          ..translate(faceRect.left, faceRect.top);
        draw(
          top.shift(-faceRect.topLeft),
          _grain(math.min(1, finish.grain * f.top.a * f.sculpt), dark),
        );
        canvas.restore();
      }
    }
    // The rim where the face turns down into the walls.
    draw(
      top.deflate(0.25),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5
        ..color = Color.lerp(
          f.wall,
          const Color(0xFF000000),
          0.12,
        )!.withValues(alpha: 0.43 * f.top.a * f.sculpt),
    );

    // The edge round the foot, a full pixel, so the cap's outline reads on
    // the case and in a well alike.
    if (f.edge.a > 0 && f.edgeWidth > 0) {
      draw(
        foot.deflate(f.edgeWidth / 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = f.edgeWidth
          ..color = f.edge,
      );
    }
  }

  // Keycap's own dish, scooped across: shaded under the back rim, lighter
  // toward the front where it turns up to the light.
  static Shader _cylinder(KeycapCapDecoration f, bool dark, Rect faceRect) =>
      RawLinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color.lerp(
            f.top,
            const Color(0xFF000000),
            (dark ? 0.13 : 0.075) * f.sculpt,
          )!.withValues(alpha: f.top.a),
          f.top,
          // A small lift, the same on every plastic: a larger one turns a
          // coloured face glossy and convex.
          Color.lerp(
            f.top,
            const Color(0xFFFFFFFF),
            (dark ? 0.06 : 0.10) * f.sculpt,
          )!.withValues(alpha: f.top.a),
        ],
        stops: const [0, 0.55, 1],
      ).createShader(faceRect);

  // A fine matte grain: specks a shade darker and a shade lighter, the same specks
  // on every cap and in every frame.
  static Paint _grain(double amount, bool dark) => Paint()
    ..color = Color.from(alpha: amount, red: 0, green: 0, blue: 0)
    ..shader = tileShader(
      (_CapPainter, dark),
      size: const Size(128, 64),
      filterQuality: FilterQuality.none,
      draw: (canvas) => _specks(canvas, const Size(128, 64), dark),
    );

  static void _specks(Canvas canvas, Size size, bool dark) {
    final shade = <Offset>[];
    final light = <Offset>[];
    var seed = 0x2545F491;
    int next() {
      seed ^= (seed << 13) & 0xFFFFFFFF;
      seed ^= seed >> 17;
      seed ^= (seed << 5) & 0xFFFFFFFF;
      return seed;
    }

    for (var y = 0.0; y < size.height; y += 2) {
      for (var x = 0.0; x < size.width; x += 2) {
        final n = next();
        final at = Offset(
          x + (n & 0xFF) / 255 * 2,
          y + ((n >> 8) & 0xFF) / 255 * 2,
        );
        final v = (n >> 16) & 0xFF;
        if (v < 48) {
          shade.add(at);
        } else if (v > 207) {
          light.add(at);
        }
      }
    }
    canvas
      ..drawPoints(
        PointMode.points,
        shade,
        Paint()
          ..strokeWidth = 1
          ..color = Color.fromRGBO(0, 0, 0, dark ? 0.22 : 0.10),
      )
      ..drawPoints(
        PointMode.points,
        light,
        Paint()
          ..strokeWidth = 1
          ..color = Color.fromRGBO(255, 255, 255, dark ? 0.08 : 0.22),
      );
  }

  @override
  bool shouldRepaint(_CapPainter old) =>
      old.face != face ||
      old.walls != walls ||
      old.direction != direction ||
      old.seat != seat;
}

/// What a component is on. A button on a card or a sheet has a small recess
/// round it.
enum KeycapGround {
  /// The page; the default.
  plate,

  /// A light card ([KeycapWell.page]).
  card,

  /// A panel over the page, such as a dialog, a sheet or a menu
  /// ([KeycapPanel]).
  sheet,

  /// A recessed surface, such as a field, a track or the background of a group
  /// of buttons ([KeycapWell]).
  well,
}

/// Tells the components in it what they are on, so that they are drawn to fit.
/// Keycap's cards, panels and recessed surfaces do this themselves; put one
/// round the content of a card or a sheet of your own.
///
/// ```dart
/// KeycapGroundScope(ground: KeycapGround.card, child: KeycapButton(onPressed: save, child: const Text('Save')))
/// ```
class KeycapGroundScope extends InheritedWidget {
  /// Says that [child] is on [ground].
  const KeycapGroundScope({
    super.key,
    required this.ground,
    required super.child,
  });

  /// What the components in it are on.
  final KeycapGround ground;

  /// What [context] is on; [KeycapGround.plate] without a scope.
  static KeycapGround of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<KeycapGroundScope>()?.ground ??
      KeycapGround.plate;

  @override
  bool updateShouldNotify(KeycapGroundScope oldWidget) =>
      oldWidget.ground != ground;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<KeycapGround>('ground', ground));
  }
}

/// A recessed surface, such as for a field. With [page] it is a light card, for
/// a group of rows, a table or a text.
///
/// ```dart
/// KeycapWell(child: Column(children: rows))
/// ```
class KeycapWell extends StatelessWidget {
  /// A recessed surface round [child].
  const KeycapWell({
    super.key,
    this.child,
    this.radius,
    this.backgroundColor,
    this.borderColor,
    this.borderWidth = 2,
    this.outlineStyle,
    this.padding = EdgeInsets.zero,
    this.style,
    this.clip = true,
    this.page = false,
  });

  /// The content.
  final Widget? child;

  /// Whether it is a light card, for something to read or to write in.
  final bool page;

  /// Whether [context] is on a light card ([page]).
  static bool isPage(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_PageScope>()?.page ?? false;

  /// The corners; null uses [RawCorner.medium] of the theme.
  final BorderRadiusGeometry? radius;

  /// The colour; null uses that of the theme.
  final Color? backgroundColor;

  /// The colour of a line inside its edge, such as for a field with the focus;
  /// null shows none.
  final Color? borderColor;

  /// The style and the states of the control round it, which give it its
  /// outline.
  final RawStyleOf? outlineStyle;

  /// The width of the line in [borderColor].
  final double borderWidth;

  /// The space round [child].
  final EdgeInsetsGeometry padding;

  /// The style; it overrides [KeycapThemeData.wellStyle]. Its corners come
  /// before [radius]. Uses only `backgroundColor`, `sideColor`, `side`,
  /// `shape`, `borderRadius`, `corners` and `padding`.
  final KeycapStyle? style;

  /// Whether [child] is clipped at the corners.
  final bool clip;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.wellStyle], const {});
    final direction = Directionality.of(context);
    final given = layered.borderRadius ?? radius;
    final corners =
        given ?? BorderRadius.circular(theme.radius(RawCorner.medium));
    final resolved = corners.resolve(direction);
    final steps = layered.corners;
    final shape =
        layered.shape ??
        (steps != null
            ? theme.shapeScheme.corners.borderOf(
                steps.over(const RawCorners.all(RawCorner.medium)),
              )
            : given == null
            ? theme.shapeOf(RawCorner.medium)
            : theme.shapeFor(resolved));
    final parent = outlineStyle;
    final strokeStyle = parent == null
        ? layered
        : RawStyleOf([...parent.layers, style, theme.wellStyle], parent.states);
    final side = layered.side;
    final hasSignal =
        strokeStyle.states.contains(WidgetState.error) ||
        strokeStyle.states.contains(WidgetState.disabled);
    final signal = hasSignal
        ? keycapStateSide(
            strokeStyle,
            errorColor: c.dangerText,
            background: c.background,
          )
        : null;
    final paint = _WellLook(
      floor:
          backgroundColor ??
          layered.backgroundColor ??
          (page ? c.page : c.well),
      shade: c.wellShade,
      lip: c.wellLip,
      depth: theme.wellDepth,
      edge: signal == null
          ? layered.sideColor ?? side?.color ?? c.edge
          : c.edge,
      rim: signal?.color ?? c.focus.withValues(alpha: 0),
      light: borderColor ?? keycapFocusLight(c).withValues(alpha: 0),
    );
    // The well's own style sets its room over [padding]; the theme's well
    // style leaves each part's room as the part sets it.
    final room = RawStyleOf([style], const {}).padding(direction) ?? padding;
    Widget inner = KeycapGroundScope(
      ground: page ? KeycapGround.card : KeycapGround.well,
      child: _PageScope(
        page: page,
        child: Padding(padding: room, child: child),
      ),
    );
    if (clip) {
      inner = shape == null
          ? ClipRRect(borderRadius: resolved, child: inner)
          : ClipPath(
              clipper: ShapeBorderClipper(
                shape: shape,
                textDirection: direction,
              ),
              child: inner,
            );
    }
    return _AnimatedWell(
      look: paint,
      radius: resolved,
      shape: shape,
      edgeWidth: signal == null ? side?.width ?? 1 : 1,
      direction: direction,
      rimWidth: signal?.width ?? borderWidth,
      child: inner,
    );
  }
}

class _PageScope extends InheritedWidget {
  const _PageScope({required this.page, required super.child});

  final bool page;

  @override
  bool updateShouldNotify(_PageScope old) => old.page != page;
}

class _AnimatedWell extends StatefulWidget {
  const _AnimatedWell({
    required this.look,
    required this.radius,
    required this.shape,
    required this.edgeWidth,
    required this.direction,
    required this.rimWidth,
    required this.child,
  });

  final _WellLook look;
  final BorderRadius radius;
  final OutlinedBorder? shape;
  final double edgeWidth;
  final TextDirection direction;
  final double rimWidth;
  final Widget child;

  @override
  State<_AnimatedWell> createState() => _AnimatedWellState();
}

class _AnimatedWellState extends State<_AnimatedWell>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(vsync: this)
    ..value = 1;
  late _WellLook _from = widget.look;
  late _WellLook _to = widget.look;

  _WellLook get _now =>
      _t.value >= 1 ? _to : _WellLook.lerp(_from, _to, _t.value);

  @override
  void didUpdateWidget(_AnimatedWell old) {
    super.didUpdateWidget(old);
    if (widget.look == _to) return;
    _from = _now;
    _to = widget.look;
    final s = KeycapTheme.of(context).motion.colour;
    _t.value = 0;
    s.drive(_t, 1, mode: RawMotionScope.of(context), effects: true);
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _t,
    child: widget.child,
    builder: (context, child) {
      final look = _now;
      return CustomPaint(
        painter: _WellPainter(
          look,
          widget.radius,
          widget.rimWidth,
          shape: widget.shape,
          edgeWidth: widget.edgeWidth,
          direction: widget.direction,
          under: true,
        ),
        foregroundPainter: _WellPainter(
          look,
          widget.radius,
          widget.rimWidth,
          shape: widget.shape,
          edgeWidth: widget.edgeWidth,
          direction: widget.direction,
          under: false,
        ),
        child: child,
      );
    },
  );
}

@immutable
class _WellLook {
  const _WellLook({
    required this.floor,
    required this.shade,
    required this.lip,
    required this.depth,
    required this.edge,
    required this.rim,
    required this.light,
  });

  final Color floor;
  final Color shade;
  final Color lip;

  /// How deep it is.
  final double depth;
  final Color edge;
  final Color rim;
  final Color light;

  static _WellLook lerp(_WellLook a, _WellLook b, double t) => _WellLook(
    floor: Color.lerp(a.floor, b.floor, t)!,
    shade: Color.lerp(a.shade, b.shade, t)!,
    lip: Color.lerp(a.lip, b.lip, t)!,
    depth: lerpDouble(a.depth, b.depth, t)!,
    edge: Color.lerp(a.edge, b.edge, t)!,
    rim: Color.lerp(a.rim, b.rim, t)!,
    light: Color.lerp(a.light, b.light, t)!,
  );

  @override
  bool operator ==(Object other) =>
      other is _WellLook &&
      other.floor == floor &&
      other.shade == shade &&
      other.lip == lip &&
      other.depth == depth &&
      other.edge == edge &&
      other.rim == rim &&
      other.light == light;

  @override
  int get hashCode => Object.hash(floor, shade, lip, depth, edge, rim, light);
}

class _WellPainter extends CustomPainter {
  _WellPainter(
    this.look,
    this.radius,
    this.rimWidth, {
    required this.shape,
    required this.edgeWidth,
    required this.direction,
    required this.under,
  });

  final _WellLook look;
  final BorderRadius radius;
  final double rimWidth;
  final OutlinedBorder? shape;
  final double edgeWidth;
  final TextDirection direction;
  final bool under;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final well = radius.toRRect(rect);
    // A shaped well draws each outline as its shape's path over the rounded
    // rectangle's box.
    final shape = this.shape;
    void draw(RRect rr, Paint paint) {
      if (shape == null) {
        canvas.drawRRect(rr, paint);
      } else {
        paintShape(
          canvas,
          shape,
          rr.outerRect,
          paint,
          textDirection: direction,
        );
      }
    }

    if (under) {
      // Keyboard focus: the backlight shows through the cut round the well,
      // deepest along its front, with no line round it.
      paintKeycapFootLight(
        canvas,
        well,
        look.light,
        outline: shape,
        direction: direction,
      );
      draw(well, Paint()..color = look.floor);
      return;
    }
    canvas.save();
    if (shape == null) canvas.clipRRect(RawClipRRect.outlineOf(well));
    // The plate's thickness, seen along the top inside edge of the cut: a
    // hard band, no soft shadow, so the opening reads as a hole cut in the
    // plate and never as a tray or a card.
    _fillAround(
      canvas,
      well,
      Offset(0, look.depth),
      look.shade,
      shape: shape,
      direction: direction,
    );
    // The light caught along the bottom inside edge.
    canvas.save();
    canvas.clipRect(Rect.fromLTRB(0, size.height / 2, size.width, size.height));
    _fillAround(
      canvas,
      well,
      Offset(0, -_lipOf(look.depth)),
      look.lip,
      shape: shape,
      direction: direction,
    );
    canvas.restore();
    canvas.restore();
    // The cut's edge, a hard pixel: darker along the top, lit along the
    // bottom.
    draw(
      well.deflate(edgeWidth / 2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = edgeWidth
        ..shader = RawLinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: _cutEdge(look.edge, look.shade, look.lip, look.depth),
          stops: const [0, 0.35, 1],
        ).createShader(rect),
    );
    if (look.rim.a > 0) {
      draw(
        well.deflate(rimWidth / 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = rimWidth
          ..color = look.rim,
      );
    }
  }

  @override
  bool shouldRepaint(_WellPainter old) =>
      old.look != look ||
      old.radius != radius ||
      old.rimWidth != rimWidth ||
      old.shape != shape ||
      old.edgeWidth != edgeWidth ||
      old.direction != direction ||
      old.under != under;
}

/// A flat panel over the page, such as for a dialog, a sheet or a menu.
///
/// ```dart
/// KeycapPanel(child: Padding(padding: const EdgeInsets.all(24), child: body))
/// ```
class KeycapPanel extends StatelessWidget {
  /// A panel with [child].
  const KeycapPanel({
    super.key,
    required this.child,
    this.radius,
    this.shape,
    this.color,
    this.elevated = true,
    this.extendBelow = 0,
  }) : assert(extendBelow >= 0);

  /// The content.
  final Widget child;

  /// The corners; null uses [RawCorner.medium] of the theme.
  final BorderRadiusGeometry? radius;

  /// A shape of your own, in place of the [radius].
  final OutlinedBorder? shape;

  /// The colour; null uses that of the theme.
  final Color? color;

  /// Whether it has a shadow. Set it to false for a panel inside another one.
  final bool elevated;

  /// How far it is drawn on below its box. A panel at the bottom of the screen
  /// runs off it, and shows no edge there. Defaults to 0.
  final double extendBelow;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final corners =
        radius ?? BorderRadius.circular(theme.radius(RawCorner.medium));
    final outline =
        shape ??
        (radius == null
            ? theme.shapeOf(RawCorner.medium)
            : theme.shapeFor(corners));
    final light = c.brightness == Brightness.light;
    final shadows = elevated
        ? [
            BoxShadow(
              color: c.shadow.withValues(alpha: light ? 0.14 : 0.5),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
            BoxShadow(
              color: c.shadow.withValues(alpha: light ? 0.10 : 0.4),
              blurRadius: 3,
              offset: const Offset(0, 1),
            ),
          ]
        : null;
    final direction = Directionality.of(context);
    if (outline != null) {
      return DecoratedBox(
        decoration: _ExtendBelow.of(
          ShapeDecoration(
            color: color ?? c.panel,
            shape: outline.copyWith(
              side: BorderSide(color: c.edge, width: 0.5),
            ),
            shadows: shadows,
          ),
          extendBelow,
        ),
        child: ClipPath(
          clipper: ShapeBorderClipper(shape: outline, textDirection: direction),
          child: KeycapGroundScope(ground: KeycapGround.sheet, child: child),
        ),
      );
    }
    final own = corners.resolve(direction);
    // Below the box all four corners may be round. A browser has the programs for that
    // from the page's cards and keys, and would compile more as the first sheet opens.
    final isEven =
        own == BorderRadius.vertical(top: own.topLeft) &&
        own.topLeft.y <= extendBelow;
    final drawn = isEven ? BorderRadius.all(own.topLeft) : own;
    return DecoratedBox(
      decoration: _ExtendBelow.of(
        RawBoxDecoration(
          color: color ?? c.panel,
          borderRadius: drawn,
          border: Border.all(color: c.edge, width: 0.5),
          boxShadow: shadows,
        ),
        extendBelow,
      ),
      child: ClipRRect(
        borderRadius: own,
        clipper: _PanelClipper(drawn, isEven ? extendBelow : 0),
        child: KeycapGroundScope(ground: KeycapGround.sheet, child: child),
      ),
    );
  }
}

// A panel's [corners], [by] below its box.
class _PanelClipper extends CustomClipper<RRect> {
  const _PanelClipper(this.corners, this.by);

  final BorderRadius corners;
  final double by;

  @override
  RRect getClip(Size size) => RawClipRRect.outlineOf(
    corners.toRRect(Rect.fromLTWH(0, 0, size.width, size.height + by)),
  );

  @override
  bool shouldReclip(_PanelClipper old) =>
      old.corners != corners || old.by != by;
}

// [panel] painted on [by] below its box.
class _ExtendBelow extends Decoration {
  const _ExtendBelow(this.panel, this.by);

  static Decoration of(Decoration panel, double by) =>
      by == 0 ? panel : _ExtendBelow(panel, by);

  final Decoration panel;
  final double by;

  @override
  EdgeInsetsGeometry get padding => panel.padding;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) =>
      _ExtendBelowPainter(panel.createBoxPainter(onChanged ?? () {}), by);

  @override
  bool operator ==(Object other) =>
      other is _ExtendBelow && other.panel == panel && other.by == by;

  @override
  int get hashCode => Object.hash(panel, by);
}

class _ExtendBelowPainter extends BoxPainter {
  _ExtendBelowPainter(this._panel, this._by);

  final BoxPainter _panel;
  final double _by;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final box = configuration.size!;
    _panel.paint(
      canvas,
      offset,
      configuration.copyWith(size: Size(box.width, box.height + _by)),
    );
  }

  @override
  void dispose() {
    _panel.dispose();
    super.dispose();
  }
}

/// The text of a [slot] that is a [Text]; null for another widget.
///
/// ```dart
/// final text = keycapTextOf(const Text('Save')); // 'Save'
/// ```
String? keycapTextOf(Widget? slot) => slot is Text
    ? (slot.data ?? slot.textSpan?.toPlainText(includeSemanticsLabels: false))
    : null;

/// [child] in capital letters if it is a [Text]; any other widget as given. A
/// screen reader still reads the text as you wrote it.
///
/// ```dart
/// keycapCaps(
///   const Text('Editor'),
///   locale: Localizations.maybeLocaleOf(context),
/// )
/// ```
Widget keycapCaps(Widget child, {Locale? locale}) {
  if (child is! Text || child.data == null) return child;
  final words = child.data!;
  return Text(
    upperCaseFor(words, child.locale ?? locale),
    key: child.key,
    style: child.style,
    strutStyle: child.strutStyle,
    textAlign: child.textAlign,
    textDirection: child.textDirection,
    locale: child.locale,
    softWrap: child.softWrap,
    overflow: child.overflow,
    textScaler: child.textScaler,
    maxLines: child.maxLines,
    semanticsLabel: child.semanticsLabel ?? words,
    textWidthBasis: child.textWidthBasis,
    textHeightBehavior: child.textHeightBehavior,
    selectionColor: child.selectionColor,
  );
}

/// Draws the content that a component got. A [Text] takes the values here where
/// it sets none itself. Any other widget stays as it is, with [style] as its
/// default text style and the colour of [style] for its icons.
///
/// ```dart
/// keycapText(title, style: theme.textTheme.body, maxLines: 1, overflow: TextOverflow.ellipsis)
/// ```
Widget keycapText(
  Widget child, {
  TextStyle? style,
  int? maxLines,
  TextOverflow? overflow,
  TextAlign? textAlign,
  bool? softWrap,
}) => DefaultTextStyle.merge(
  style: style,
  maxLines: maxLines,
  overflow: overflow,
  textAlign: textAlign,
  softWrap: softWrap,
  child: child,
);

/// The kinds of buttons, each with a colour of its own.
enum KeycapKind {
  /// A light one, for any action.
  alpha,

  /// A darker one, for a less important action.
  modifier,

  /// One in the accent colour, for the main action of a screen.
  accent,

  /// A red one, for a dialog that asks before something is destroyed.
  danger,
}

/// How far down a button is while it is switched on, from 0 to 1.
const double keycapLatchTravel = 0.55;

/// The decoration of a button of the given [kind] in its [states]. [latched] is
/// for one that is switched on, and [backlit] says whether the light of the
/// theme shows below it. The corners are the step [corner], or [radius].
///
/// ```dart
/// final face = keycapKeyDecoration(theme, KeycapKind.accent, states);
/// ```
KeycapCapDecoration keycapKeyDecoration(
  KeycapThemeData theme,
  KeycapKind kind,
  Set<WidgetState> states, {
  bool latched = false,
  bool backlit = true,
  double? radius,
  RawCorner corner = RawCorner.small,
  KeycapStrength? strength,
  bool chosen = false,
  KeycapGround? ground,
}) {
  strength ??= theme.strength;
  final c = theme.colors;
  final full = strength == KeycapStrength.full;
  final flat = strength == KeycapStrength.low;
  final off = states.contains(WidgetState.disabled);
  final cap = switch (kind) {
    KeycapKind.accent || KeycapKind.danger when off => c.alpha,
    KeycapKind.alpha when latched => c.modifier,
    KeycapKind.alpha when ground != null && !full => keycapGroundCap(c, ground),
    KeycapKind.alpha => c.alpha,
    KeycapKind.modifier => c.modifier,
    KeycapKind.accent => c.accent,
    KeycapKind.danger => c.danger,
  };
  final light = theme.backlight;
  final main = full && (kind == KeycapKind.accent || kind == KeycapKind.danger);
  final under =
      backlit &&
      (!light.mainOnly || main || chosen) &&
      switch (light.mode) {
        KeycapBacklightMode.accent => kind == KeycapKind.accent,
        KeycapBacklightMode.under || KeycapBacklightMode.full => true,
        KeycapBacklightMode.off || KeycapBacklightMode.legends => false,
      };
  final lights = switch (light.mode) {
    KeycapBacklightMode.legends || KeycapBacklightMode.full => true,
    _ => false,
  };
  // On a gaming board the accent key, the main thing, shines at the light's
  // full strength.
  final lit =
      light.mode == KeycapBacklightMode.full && kind == KeycapKind.accent
      ? light.copyWith(strength: math.max(1, light.strength)).lightIn(c)
      : light.lightIn(c);
  final own = KeycapCapDecoration.of(cap, c);
  var face = own.copyWith(
    radius: radius ?? theme.radius(corner),
    shape: radius == null
        ? theme.shapeOf(corner)
        : theme.shapeFor(BorderRadius.circular(radius)),
    dish: flat ? KeycapDish.flat : theme.profile.dish,
    finish: flat ? KeycapFinish.smooth : theme.finish,
    sculpt: strength == KeycapStrength.half ? theme.halfDepth : null,
    focus: states.contains(WidgetState.focused)
        ? keycapFocusLight(c)
        : keycapFocusLight(c).withValues(alpha: 0),
    backlight: under ? lit : c.backlight.withValues(alpha: 0),
    glow: light.glow,
    // A lit legend glows in the light's hue near white, by its strength,
    // wherever the light shows: in light mode the colourway's own light shows
    // not.
    legend: backlit && lights && lit.a > 0
        ? Color.lerp(
            own.legend,
            RawHct.fromColor(lit.withValues(alpha: 1)).withTone(92).toColor(),
            light.strength.clamp(0.0, 1.0),
          )
        : null,
  );
  if (off) return face.disabled(c.background, c.textDisabled);
  final pressed = states.contains(WidgetState.pressed);
  if (pressed) {
    face = face.copyWith(travel: 1, top: Color.lerp(face.top, c.shadow, 0.035));
  }
  if (latched) {
    face = face.copyWith(
      travel: pressed ? 1 : keycapLatchTravel,
      legend: kind == KeycapKind.alpha || kind == KeycapKind.modifier
          ? c.latchedLegend
          : null,
    );
  }
  return face;
}

// A radial gradient's circle (sized by the face's short side) stretched
// along its long side to an ellipse that fits the face: a wide key's bowl
// shades across its whole width rather than pooling in a spot at its
// middle. A square face is unchanged.
class _AlongFace extends GradientTransform {
  const _AlongFace();

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    final short = bounds.shortestSide;
    if (short <= 0) return Matrix4.identity();
    final sx = bounds.width / short, sy = bounds.height / short;
    final c = bounds.center;
    return Matrix4(
      sx,
      0,
      0,
      0, //
      0,
      sy,
      0,
      0, //
      0,
      0,
      1,
      0, //
      c.dx * (1 - sx),
      c.dy * (1 - sy),
      0,
      1,
    );
  }
}

/// The mouse cursor from the styles in [layers]; null if none of them sets one.
///
/// ```dart
/// RawButton(mouseCursor: keycapCursor([style, theme.buttonStyle]), onPressed: save, builder: build)
/// ```
MouseCursor? keycapCursor(List<RawStyle?> layers) =>
    layers.any((layer) => layer?.mouseCursor != null)
    ? WidgetStateMouseCursor.resolveWith(
        (states) =>
            RawStyleOf(layers, states).mouseCursor ??
            (states.contains(WidgetState.disabled)
                ? SystemMouseCursors.basic
                : SystemMouseCursors.click),
      )
    : null;

/// [child] in the size that [style] sets, or [child] itself if it sets none.
///
/// ```dart
/// keycapSized(RawStyleOf([style], states), cap)
/// ```
Widget keycapSized(RawStyleOf style, Widget child) =>
    style.fixedSize == null &&
        style.minimumSize == null &&
        style.maximumSize == null
    ? child
    : ConstrainedBox(constraints: keycapConstraints(style), child: child);

/// The size limits of a component: those of its [style], or else the given
/// ones.
///
/// ```dart
/// ConstrainedBox(constraints: keycapConstraints(RawStyleOf([style], const {}), minHeight: 44), child: row)
/// ```
BoxConstraints keycapConstraints(
  RawStyleOf style, {
  double minWidth = 0,
  double minHeight = 0,
  double maxWidth = double.infinity,
  double maxHeight = double.infinity,
}) {
  final fixed = style.fixedSize;
  final least = style.minimumSize;
  final most = style.maximumSize;
  if (fixed == null && least == null && most == null) {
    return BoxConstraints(
      minWidth: minWidth,
      minHeight: minHeight,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
    );
  }
  double low(double? f, double? lo, double? hi, double own) =>
      f != null && f.isFinite
      ? f
      : (lo ?? (hi == null ? own : math.min(own, hi)));
  double high(double? f, double? hi, double own) =>
      f != null && f.isFinite ? f : (hi ?? own);
  return BoxConstraints(
    minWidth: low(fixed?.width, least?.width, most?.width, minWidth),
    minHeight: low(fixed?.height, least?.height, most?.height, minHeight),
    maxWidth: high(fixed?.width, most?.width, maxWidth),
    maxHeight: high(fixed?.height, most?.height, maxHeight),
  ).normalize();
}

/// The size of a control that is [own] by default, with the sizes of its
/// [style].
///
/// ```dart
/// keycapControlSize(RawStyleOf([style], states), const Size.square(24))
/// ```
Size keycapControlSize(RawStyleOf style, Size own) {
  final fixed = style.fixedSize;
  final least = style.minimumSize;
  final most = style.maximumSize;
  double side(double own, double? f, double? lo, double? hi) {
    var v = f != null && f.isFinite ? f : own;
    if (f == null && lo != null) v = math.max(v, lo);
    return hi == null ? v : math.min(v, hi);
  }

  return Size(
    side(own.width, fixed?.width, least?.width, most?.width),
    side(own.height, fixed?.height, least?.height, most?.height),
  );
}

/// Whether [style] gives a component corners or a shape of its own.
///
/// ```dart
/// keycapShaped(RawStyleOf([style, theme.cardStyle], const {}))
/// ```
bool keycapShaped(RawStyleOf style) =>
    style.shape != null || style.borderRadius != null || style.corners != null;

/// The outline [border], moved in by [by], for a surface inside it. Its corners
/// fit those outside.
///
/// ```dart
/// keycapInset(slot, const EdgeInsets.all(2))
/// ```
OutlinedBorder keycapInset(OutlinedBorder border, EdgeInsetsGeometry by) =>
    switch (border) {
      final RawCornerBorder corner => corner.inset(by),
      BeveledRectangleBorder(:final side, :final borderRadius) =>
        RawCornerBorder(
          side: side,
          style: RawCornerStyle.bevel,
          borderRadius: borderRadius,
        ).inset(by),
      RoundedRectangleBorder(:final side, :final borderRadius) =>
        RawCornerBorder(side: side, borderRadius: borderRadius).inset(by),
      RoundedSuperellipseBorder(:final side, :final borderRadius) =>
        RawCornerBorder(
          side: side,
          style: RawCornerStyle.continuous,
          borderRadius: borderRadius,
        ).inset(by),
      StadiumBorder(:final side) => RawCornerBorder(
        side: side,
        full: true,
      ).inset(by),
      _ => border,
    };

/// The outline round [border] at the distance [by], with corners that fit; null
/// for a shape without corner radii.
///
/// ```dart
/// keycapOutset(key.shape!, 2)
/// ```
OutlinedBorder? keycapOutset(OutlinedBorder border, double by) {
  final grow = BorderRadius.all(Radius.circular(by));
  return switch (border) {
    RawCornerBorder(full: true) || StadiumBorder() => const StadiumBorder(),
    final RawCornerBorder corner => corner.copyWith(
      borderRadius: corner.borderRadius.add(grow),
    ),
    RoundedRectangleBorder(:final borderRadius) => RoundedRectangleBorder(
      borderRadius: borderRadius.add(grow),
    ),
    BeveledRectangleBorder(:final borderRadius) => BeveledRectangleBorder(
      borderRadius: borderRadius.add(grow),
    ),
    RoundedSuperellipseBorder(:final borderRadius) => RoundedSuperellipseBorder(
      borderRadius: borderRadius.add(grow),
    ),
    _ => null,
  };
}

/// The outline that [style] gives a component; null if it gives none.
///
/// ```dart
/// keycapStyledOutline(theme, RawStyleOf([style], const {}))
/// ```
OutlinedBorder? keycapStyledOutline(
  KeycapThemeData theme,
  RawStyleOf style, [
  RawCorner step = RawCorner.medium,
]) {
  final steps = style.corners;
  final radii = style.borderRadius;
  return style.shape ??
      (steps != null
          ? theme.shapeScheme.corners.borderOf(steps.over(RawCorners.all(step)))
          : radii != null
          ? theme.shapeFor(radii) ?? RoundedRectangleBorder(borderRadius: radii)
          : null);
}

/// The corner radii of [border] in [direction]; zero for a shape without any.
///
/// ```dart
/// keycapRadii(outline, Directionality.of(context)).topLeft
/// ```
BorderRadius keycapRadii(OutlinedBorder border, TextDirection direction) =>
    switch (border) {
      RawCornerBorder(full: true) ||
      StadiumBorder() => const BorderRadius.all(Radius.circular(1e4)),
      RawCornerBorder(:final borderRadius) => borderRadius.resolve(direction),
      RoundedRectangleBorder(:final borderRadius) ||
      BeveledRectangleBorder(:final borderRadius) ||
      RoundedSuperellipseBorder(
        :final borderRadius,
      ) => borderRadius.resolve(direction),
      _ => BorderRadius.zero,
    };

/// The corners and the outline of [style], as a style for a [KeycapWell]; null
/// if it sets none.
///
/// ```dart
/// KeycapWell(style: keycapWellStyle(layered), child: entry)
/// ```
KeycapStyle? keycapWellStyle(RawStyleOf style) {
  final shape = style.shape;
  final radius = style.borderRadius;
  final corners = style.corners;
  final side = style.side;
  if (shape == null &&
      radius == null &&
      corners == null &&
      side == null &&
      style.sideColor == null) {
    return null;
  }
  return KeycapStyle(
    shape: shape == null ? null : WidgetStatePropertyAll(shape),
    borderRadius: radius == null ? null : WidgetStatePropertyAll(radius),
    corners: corners == null ? null : WidgetStatePropertyAll(corners),
    side: side == null
        ? null
        : WidgetStateProperty.resolveWith((states) => style.at(states).side),
    sideColor: style.sideColor == null
        ? null
        : WidgetStateProperty.resolveWith(
            (states) => style.at(states).sideColor,
          ),
  );
}

/// Tells the rows in a recessed surface which outline it has, so that their
/// corners fit. A row with corners in its own `style` keeps those.
///
/// ```dart
/// KeycapNest(outline: keycapInset(well, padding), child: rows)
/// ```
class KeycapNest extends InheritedWidget {
  /// Says that the surface round [child] has this [outline].
  const KeycapNest({super.key, required this.outline, required super.child});

  /// The outline, moved in to the edge of the content.
  final OutlinedBorder outline;

  /// The outline of the surface round [context], or null.
  static OutlinedBorder? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<KeycapNest>()?.outline;

  @override
  bool updateShouldNotify(KeycapNest oldWidget) => oldWidget.outline != outline;
}

/// The colours of a quieter button on [ground]: a little lighter than what it
/// is on.
///
/// ```dart
/// final cap = keycapGroundCap(theme.colors, KeycapGroundScope.of(context));
/// ```
KeycapCapColors keycapGroundCap(KeycapColors colors, KeycapGround ground) {
  final light = colors.brightness == Brightness.light;
  final onCase = ground == KeycapGround.plate || ground == KeycapGround.well;
  final top = Color.lerp(
    switch (ground) {
      KeycapGround.plate || KeycapGround.well => colors.background,
      KeycapGround.card => colors.page,
      KeycapGround.sheet => colors.panel,
    },
    // Toward the page's own light, so that a warm case has warm keys.
    light && onCase ? colors.page : const Color(0xFFFFFFFF),
    light ? (onCase ? 0.5 : 0.25) : 0.09,
  )!;
  // A cap set in a ring keeps its ring.
  return keycapGivenBack(colors.alpha) != null
      ? colors.alpha.copyWith(top: top, legend: colors.text)
      : KeycapCapColors.moulded(
          top,
          legend: colors.text,
          shade: colors.shadow,
          wallShade: light ? 0.12 : 0.18,
          frontShade: light ? 0.26 : 0.38,
        );
}

/// How much shows of the sides of a button that is [height] high. Without a
/// [strength], that of the theme counts.
///
/// ```dart
/// KeycapCap(decoration: face, walls: keycapWalls(theme, 44), child: label)
/// ```
KeycapWalls keycapWalls(
  KeycapThemeData theme,
  double height, [
  KeycapStrength? strength,
]) {
  final own = theme.profile.walls(height);
  return switch (strength ?? theme.strength) {
    KeycapStrength.full => own,
    KeycapStrength.half => (
      side: own.side * theme.halfDepth,
      back: own.back * theme.halfDepth,
      front: own.front * theme.halfDepth,
    ),
    KeycapStrength.low => (
      side: math.min(own.side, 1),
      back: math.min(own.back, 1),
      front: math.min(own.front, (height * 0.06).clamp(1.5, 3)),
    ),
  };
}

/// The height of a control with this [strength].
///
/// ```dart
/// SizedBox(height: keycapHeight(theme, KeycapStrength.low), child: key)
/// ```
double keycapHeight(KeycapThemeData theme, KeycapStrength strength) =>
    strength == KeycapStrength.full
    ? theme.controlHeight
    : math.min(theme.controlHeight, 44);

/// The corner radius of something smaller than a button that is [side] high: at
/// most [share] of its height.
///
/// ```dart
/// BorderRadius.circular(keycapSmallCorner(theme, 10))
/// ```
double keycapSmallCorner(
  KeycapThemeData theme,
  double side, [
  double share = 0.25,
]) => math.min(theme.radius(RawCorner.extraSmall), side * share);

// A quieter key prints its words in the middle, whatever the theme's keys do.
KeycapLegendPlacement _legendOf(
  KeycapThemeData theme,
  KeycapStrength strength,
) => strength == KeycapStrength.full
    ? theme.legend
    : KeycapLegendPlacement.centred;

/// The strength of a component: that of its [style], or else that of the
/// [theme].
///
/// ```dart
/// final strength = keycapStrengthOf(theme, RawStyleOf([style, theme.buttonStyle], states));
/// ```
KeycapStrength keycapStrengthOf(KeycapThemeData theme, RawStyleOf style) =>
    style.slot(keycapStrength) ?? theme.strength;

/// Where a button has its label: in the middle or in a corner, as
/// [KeycapThemeData.legend] says.
///
/// ```dart
/// Align(alignment: keycapLegendAlignment(theme), child: const Text('Save'))
/// ```
AlignmentGeometry keycapLegendAlignment(
  KeycapThemeData theme, [
  KeycapStrength strength = KeycapStrength.full,
]) => switch (_legendOf(theme, strength)) {
  KeycapLegendPlacement.centred => Alignment.center,
  KeycapLegendPlacement.topStart => AlignmentDirectional.topStart,
  KeycapLegendPlacement.bottomStart => AlignmentDirectional.bottomStart,
};

/// [legend] at its place in a button; see [keycapLegendAlignment].
///
/// ```dart
/// KeycapCap(decoration: face, walls: walls, child: keycapLegendPlaced(theme, const Text('Save')))
/// ```
Widget keycapLegendPlaced(
  KeycapThemeData theme,
  Widget legend, [
  KeycapStrength strength = KeycapStrength.full,
]) => _legendOf(theme, strength) == KeycapLegendPlacement.centred
    ? legend
    : Align(
        alignment: keycapLegendAlignment(theme, strength),
        widthFactor: 1,
        heightFactor: 1,
        child: legend,
      );

/// The space round the label of a button. [side] is the space at both ends of a
/// label in the middle.
///
/// ```dart
/// Padding(padding: keycapLegendPadding(theme, 18), child: const Text('Save'))
/// ```
EdgeInsetsGeometry keycapLegendPadding(
  KeycapThemeData theme,
  double side, [
  KeycapStrength strength = KeycapStrength.full,
]) {
  final closer = math.min(8.0, side / 2);
  return switch (_legendOf(theme, strength)) {
    KeycapLegendPlacement.centred => EdgeInsets.symmetric(horizontal: side),
    KeycapLegendPlacement.topStart => EdgeInsetsDirectional.fromSTEB(
      side - closer,
      3,
      side + closer,
      0,
    ),
    KeycapLegendPlacement.bottomStart => EdgeInsetsDirectional.fromSTEB(
      side - closer,
      0,
      side + closer,
      3,
    ),
  };
}

/// The label of a button, with the icon colour and the builders of its [style].
///
/// ```dart
/// keycapLegend(context, RawStyleOf([style], states), const Text('Save'))
/// ```
Widget keycapLegend(BuildContext context, RawStyleOf style, Widget child) {
  var out = child;
  final ink = style.iconColor;
  if (ink != null) {
    out = IconTheme.merge(
      data: IconThemeData(color: ink),
      child: out,
    );
  }
  final front = style.foregroundBuilder;
  if (front != null) out = front(context, style.states, out);
  final back = style.backgroundBuilder;
  if (back != null) out = back(context, style.states, out);
  return out;
}

/// The label of an entry, such as in a menu: [widget] if it is given, or else
/// [label] as a [Text].
///
/// ```dart
/// keycapEntryLabel(entry.label, entry.labelWidget, style: theme.textTheme.label)
/// ```
Widget keycapEntryLabel(
  String label,
  Widget? widget, {
  TextStyle? style,
  int? maxLines,
  TextOverflow? overflow,
}) => widget == null
    ? Text(label, style: style, maxLines: maxLines, overflow: overflow)
    : DefaultTextStyle.merge(
        style: style,
        maxLines: maxLines,
        overflow: overflow,
        child: widget,
      );
