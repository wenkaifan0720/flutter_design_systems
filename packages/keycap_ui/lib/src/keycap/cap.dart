/// Keycap's materials, as public primitives a page can build with: the
/// sculpted cap ([KeycapCap], [AnimatedKeycapCap], drawn from a
/// [KeycapCapDecoration]), the well cut into the case ([KeycapWell]) and the panel of
/// keycap plastic laid over the keyboard ([KeycapPanel]).
library;

import 'dart:math' as math;
import 'dart:ui' show PointMode, lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'foot_light.dart';
import 'parts/backlight.dart';
import 'theme.dart';

/// A cap at one moment: its plastic, its legend, how far it has travelled
/// down onto its switch, and the light round its foot. Parts compute one per
/// state; [AnimatedKeycapCap] springs between them.
@immutable
class KeycapCapDecoration with Diagnosticable {
  /// A cap's every quality given.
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

  /// A key moulded in [colors], at rest: its plastic, its legend, its edge,
  /// its shadow on the case.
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
          alpha: colors.brightness == Brightness.light ? 0.22 : 0.55,
        ),
      );

  /// The dished top face.
  final Color top;

  /// The side and back walls.
  final Color wall;

  /// The front wall.
  final Color front;

  /// The back wall when it is not the top's plastic catching the light (a
  /// key set in a metal ring); null takes [top] a third of the way to
  /// [wall].
  final Color? back;

  // The back wall as drawn.
  Color get _backWall => back ?? Color.lerp(top, wall, 0.35)!;

  /// The legend: the text and glyphs printed on the top face.
  final Color legend;

  /// The fine edge round the cap's foot.
  final Color edge;

  /// The shadow the cap casts on the case (clear: none).
  final Color shadow;

  /// The light under a backlit cap, showing round its foot.
  final Color backlight;

  /// How [backlight] shows: a soft spill on the case round the foot, or a
  /// thin line in the seam round it, brightest at the front.
  final KeycapGlow glow;

  /// The focus band round the cap's foot (clear when not focused).
  final Color focus;

  /// The corner of the cap's foot.
  final double radius;

  /// The cap's outline when it is not a rounded rectangle of [radius] (a
  /// bevelled or a notched cap, a theme's [KeycapThemeData.shapeScheme] or a
  /// part's `style.shape`), or null.
  final OutlinedBorder? shape;

  /// The width of [edge].
  final double edgeWidth;

  /// How the top face is dished.
  final KeycapDish dish;

  /// The plastic's finish on the top face.
  final KeycapFinish finish;

  /// How far down the cap has gone: 0 at rest, 1 bottomed out, 0.55 latched.
  final double travel;

  /// How much of the cap's moulding shows: 1 sculpted, its dish shaded and
  /// its border drawn; 0 a level, matte plate, as a key out of use stands.
  final double sculpt;

  /// How tall the cap's walls stand and how far it travels, as a share of
  /// its profile's: 1 the profile's own, 0 a flat key that does not move,
  /// over 1 a taller one (a part's `style.depth`).
  final double depth;

  /// The shadows the cap casts on the case in place of its own [shadow]
  /// (a part's `style.shadows`), each drawn round its foot as a
  /// `BoxDecoration` draws one; null: its own.
  final List<BoxShadow>? shadows;

  /// A copy with the given qualities replaced.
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

  /// This cap off: a level, matte plate of its top's plastic faded toward
  /// [background], with no moulding, no shadow and no travel, its legend [text].
  /// It keeps its shape and its size, and is never brighter than a cap in
  /// use.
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

  /// Between [a] and [b] by [t].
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

/// [face] as a key whose value is wrong: its plastic takes a little of the
/// danger colour, top and walls alike. Nothing is drawn round it; the
/// message beside it and its lamp say what is wrong.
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

/// The app's outline at the part's current state.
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

/// Lays a part's `style:` over a surface it computed: [RawStyle.backgroundColor]
/// recolours the cap's plastic (its walls shaded from it),
/// [RawStyle.overlayColor] tints its top face, [RawStyle.foregroundColor] its legend,
/// [RawStyle.sideColor] and [RawStyle.side] its edge, [RawStyle.shape] its
/// outline, else [RawStyle.borderRadius] (each corner's radius, in [scale]'s
/// corner style), else [RawStyle.corners] its corners, each a step of
/// [scale] (the theme's, [KeycapThemeData.shapeScheme]) over the part's own
/// [step]. [RawStyle.depth] sets how tall its walls stand and how far it
/// travels ([KeycapCapDecoration.depth]), [RawStyle.shadows] what it casts on the
/// case ([KeycapCapDecoration.shadows]).
extension KeycapStyleFace on RawStyleOf {
  /// [decoration] with this style's slots laid over it.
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

/// A sculpted keycap drawn as [decoration] says, its legend ([child]) on the
/// dished top face. The cap fills its box; its walls take [walls] of it on
/// every side, the front the most; as it travels down the cap sinks into the
/// case, its top face and the legend with it: the front wall shortens and
/// the side walls narrow.
///
/// ```dart
/// KeycapCap(decoration: KeycapCapDecoration.of(colors.alpha, colors), walls: theme.profile.walls(48), child: const Text('Save'))
/// ```
class KeycapCap extends StatelessWidget {
  /// A cap at [decoration], [child] on its top face.
  const KeycapCap({
    super.key,
    required this.decoration,
    required this.walls,
    this.seated = true,
    this.child,
  });

  /// The cap's look at this moment.
  final KeycapCapDecoration decoration;

  /// How much of each wall shows at rest.
  final KeycapWalls walls;

  /// Whether the cap sits in a socket cut into a card or a sheet it stands
  /// on ([KeycapGroundScope]). False for a cap that rides a track of its own
  /// (a switch's, a slider's) or floats over the page.
  final bool seated;

  /// The legend.
  final Widget? child;

  /// How far a bottomed-out cap's top face sinks, for [walls]: half its
  /// front wall.
  static double depth(KeycapWalls walls) => walls.front * 0.5;

  @override
  Widget build(BuildContext context) {
    final walls = _deep(this.walls, decoration.depth);
    final dy = decoration.travel * depth(walls);
    // A cap that stands on a card or a sheet sits in a socket cut into it;
    // on the plate (no host given) it stands as it is, at no cost.
    final ground = KeycapGroundScope.of(context);
    final stands =
        seated &&
        decoration.top.a == 1 &&
        (decoration.shadows != null || decoration.shadow.a > 0);
    final seat =
        stands && (ground == KeycapGround.card || ground == KeycapGround.sheet)
        ? _Seat.of(KeycapTheme.of(context))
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

/// [KeycapCap] springing to each new [decoration]: down onto its switch crisply
/// ([KeycapMotion.press]), back up without a bounce ([KeycapMotion.release]),
/// into a latch and out of it calmly ([KeycapMotion.latch]), each the theme's
/// token ([KeycapThemeData.motion]); every colour
/// on the same spring. Reduce Motion damps them all.
///
/// ```dart
/// AnimatedKeycapCap(decoration: pressed ? down : up, walls: walls, child: label)
/// ```
class AnimatedKeycapCap extends StatefulWidget {
  /// A cap moving to [decoration].
  const AnimatedKeycapCap({
    super.key,
    required this.decoration,
    required this.walls,
    this.motion,
    this.seated = true,
    this.child,
  });

  /// Where the cap is going.
  final KeycapCapDecoration decoration;

  /// How much of each wall shows at rest.
  final KeycapWalls walls;

  /// Whether the cap sits in a socket on a card or a sheet
  /// ([KeycapCap.seated]).
  final bool seated;

  /// The part's own motion (its `style.motion`): every move of the cap on
  /// it; null: the theme's press, release, latch and colour tokens.
  final RawMotion? motion;

  /// The legend.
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

// Whether [box] has one round corner all four ways: the only kind whose soft
// edge the engine works out without a picture.
bool _oneCorner(RRect box) {
  final r = box.tlRadius;
  return r.x == r.y &&
      r == box.trRadius &&
      r == box.brRadius &&
      r == box.blRadius;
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

class _CapPainter extends CustomPainter {
  _CapPainter(this.face, this.walls, this.direction, {this.seat});

  final KeycapCapDecoration face;
  final KeycapWalls walls;
  final TextDirection direction;
  final _Seat? seat;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final f = face;
    final travel = f.travel.clamp(0.0, 1.0);
    final dy = f.travel * KeycapCap.depth(walls);
    final lift = 1 - travel;
    final r = math.min(f.radius, math.min(size.width, size.height) / 2);
    // A shaped cap (a bevel, a notch) draws each outline as its shape's path
    // over the rounded rectangle's box; a round one draws the rectangle.
    final shape = f.shape;
    Path outline(RRect rr) =>
        shape!.getOuterPath(rr.outerRect, textDirection: direction);
    void draw(RRect rr, Paint paint) {
      if (shape == null) {
        canvas.drawRRect(rr, paint);
      } else {
        canvas.drawPath(outline(rr), paint);
      }
    }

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
      const g = _Seat.gap;
      final cut = RRect.fromRectAndRadius(
        Rect.fromLTRB(-g, -g, size.width + g, size.height + g + 0.5),
        Radius.circular(r + g),
      );
      draw(cut, Paint()..color = seat.floor);
      canvas.save();
      if (shape == null) {
        canvas.clipRRect(cut);
      } else {
        canvas.clipPath(outline(cut));
      }
      final band = Path()..fillType = PathFillType.evenOdd;
      final lip = Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(cut.outerRect.inflate(12));
      if (shape == null) {
        band
          ..addRRect(cut)
          ..addRRect(cut.shift(Offset(0, seat.depth)));
        lip.addRRect(cut.shift(Offset(0, -_lipOf(seat.depth))));
      } else {
        band
          ..addPath(outline(cut), Offset.zero)
          ..addPath(outline(cut.shift(Offset(0, seat.depth))), Offset.zero);
        lip.addPath(
          outline(cut.shift(Offset(0, -_lipOf(seat.depth)))),
          Offset.zero,
        );
      }
      canvas
        ..drawPath(band, Paint()..color = seat.shade)
        ..drawPath(lip, Paint()..color = seat.lip)
        ..restore();
      draw(
        cut.deflate(0.5),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: _cutEdge(seat.edge, seat.shade, seat.lip, seat.depth),
            stops: const [0, 0.35, 1],
          ).createShader(cut.outerRect),
      );
      canvas.save();
      if (shape == null) {
        canvas.clipRRect(cut.deflate(1));
      } else {
        canvas.clipPath(outline(cut.deflate(1)));
      }
    }
    // The backlight, under a lit cap by night: a soft spill on the case
    // under the cap's shadow.
    if (f.backlight.a > 0 && f.glow == KeycapGlow.halo) {
      draw(
        foot.inflate(1),
        Paint()
          ..color = f.backlight
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
      );
    }
    // Its shadow on the case: wider at rest, tight on the switch; or the
    // shadows a style gave it, each round its foot.
    final cast = f.shadows;
    if (cast != null) {
      for (final s in cast) {
        final at = foot.shift(s.offset).inflate(s.spreadRadius);
        draw(at, s.toPaint());
      }
    } else if (f.shadow.a > 0) {
      draw(
        foot.shift(Offset(0, 0.8 + 1.4 * lift)),
        Paint()
          ..color = f.shadow.withValues(alpha: f.shadow.a * (0.5 + lift * 0.5))
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 1 + lift * 1.8),
      );
    }
    // Or the light in the seam round the foot, over the shadow: a thin line
    // along the sides, deepest along the front where the cap stands off the
    // plate, sinking with the cap.
    if (f.backlight.a > 0 && f.glow == KeycapGlow.seam) {
      final light = Paint()..color = f.backlight;
      draw(
        foot.inflate(1.2).shift(const Offset(0, 1.4)),
        light..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.1),
      );
      draw(
        foot.inflate(0.6).shift(const Offset(0, 0.6)),
        Paint()
          ..color = Color.lerp(f.backlight, const Color(0xFFFFFFFF), 0.35)!
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.5),
      );
    }

    // Keyboard focus: the backlight comes on under the cap, spilling from
    // under its foot, deepest along the front. In a socket it fills the cut.
    if (f.focus.a > 0 && f.top.a == 0 && f.wall.a == 0) {
      // A key with no cap of its own (a place not chosen) has nothing to
      // hide the light under: it comes up through the floor the legend lies
      // on, the most along the front.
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
        canvas.clipRRect(foot);
      } else {
        canvas.clipPath(outline(foot));
      }
      canvas.drawRect(
        floor,
        Paint()..color = f.focus.withValues(alpha: f.focus.a * 0.12),
      );
      canvas.drawRect(
        front,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              f.focus.withValues(alpha: 0),
              f.focus.withValues(alpha: f.focus.a * 0.45),
              f.focus.withValues(alpha: f.focus.a * 0.9),
            ],
            stops: const [0, 0.62, 1],
          ).createShader(front),
      );
      canvas.restore();
    } else if (f.focus.a > 0) {
      if (seat != null) {
        // The cut fills with light from its front: faint along the back and
        // the sides' upper run, full along the front.
        final cut = foot.outerRect.inflate(6);
        canvas.drawRect(
          cut,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                f.focus.withValues(alpha: f.focus.a * 0.06),
                f.focus.withValues(alpha: f.focus.a * 0.3),
                f.focus,
              ],
              stops: const [0, 0.55, 1],
            ).createShader(cut),
        );
      }
      paintKeycapFootLight(canvas, foot, f.focus, draw: draw);
    }
    if (seat != null) canvas.restore();
    // And comes up over the socket's front lip onto the host.
    if (seat != null && f.focus.a > 0) {
      draw(
        foot.inflate(2).shift(const Offset(0, 5)),
        Paint()
          ..color = f.focus.withValues(alpha: f.focus.a * 0.9)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      );
    }

    // The skirt: the side walls, the back catching the light and the deep
    // front, meeting at the corners along the diagonals as moulded walls do.
    canvas.save();
    if (shape == null) {
      canvas.clipRRect(foot);
    } else {
      canvas.clipPath(outline(foot));
    }
    canvas.drawRect(foot.outerRect, Paint()..color = f.wall);
    canvas.drawPath(
      Path()
        ..moveTo(0, dy)
        ..lineTo(size.width, dy)
        ..lineTo(faceRect.right, faceRect.top)
        ..lineTo(faceRect.left, faceRect.top)
        ..close(),
      Paint()..color = f._backWall,
    );
    canvas.drawPath(
      Path()
        ..moveTo(faceRect.left, faceRect.bottom)
        ..lineTo(faceRect.right, faceRect.bottom)
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close(),
      Paint()
        ..shader =
            LinearGradient(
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
          KeycapDish.spherical => RadialGradient(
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
          KeycapDish.flat => LinearGradient(
            colors: [f.top, f.top],
          ).createShader(faceRect),
        },
    );
    if (f.dish != KeycapDish.flat && f.top.a > 0 && f.sculpt > 0) {
      canvas.save();
      if (shape == null) {
        canvas.clipRRect(top);
      } else {
        canvas.clipPath(outline(top));
      }
      final shade = const Color(0xFF000000)
          .withValues(alpha: (dark ? 0.16 : 0.10) * f.top.a * f.sculpt);
      const soft = MaskFilter.blur(BlurStyle.normal, 2.2);
      if (shape == null && _oneCorner(top)) {
        // The shade over the dish, a soft box taken out of it. Blurred as one
        // outline with a hole, the web's engine draws a picture of it for every
        // place a scroll takes the key to, and keeps them all. The shade is laid
        // down opaque and thinned with the whole layer: thinned first, its soft
        // edge would be rounded twice and step.
        canvas
          ..saveLayer(
            faceRect,
            Paint()
              ..color = Color.from(alpha: shade.a, red: 0, green: 0, blue: 0),
          )
          ..drawColor(shade.withValues(alpha: 1), BlendMode.srcOver)
          ..drawRRect(
            top,
            Paint()
              ..blendMode = BlendMode.dstOut
              ..maskFilter = soft,
          )
          ..restore();
      } else {
        final hole = Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(faceRect.inflate(12));
        if (shape == null) {
          hole.addRRect(top);
        } else {
          hole.addPath(outline(top), Offset.zero);
        }
        canvas.drawPath(
          hole,
          Paint()
            ..color = shade
            ..maskFilter = soft,
        );
      }
      canvas.restore();
    }
    // The finish: a gloss across the top of the face, a matte grain.
    final finish = f.finish;
    if ((finish.sheen > 0 || finish.grain > 0) && f.top.a > 0 && f.sculpt > 0) {
      canvas.save();
      if (shape == null) {
        canvas.clipRRect(top);
      } else {
        canvas.clipPath(outline(top));
      }
      if (finish.sheen > 0) {
        final shine = const Color(0xFFFFFFFF);
        canvas.drawRect(
          faceRect,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                shine.withValues(
                  alpha:
                      (dark ? 0.22 : 0.42) * finish.sheen * f.top.a * f.sculpt,
                ),
                shine.withValues(
                  alpha:
                      (dark ? 0.06 : 0.12) * finish.sheen * f.top.a * f.sculpt,
                ),
                shine.withValues(alpha: 0),
              ],
              stops: const [0, 0.4, 0.62],
            ).createShader(faceRect),
        );
      }
      if (finish.grain > 0) {
        _grain(canvas, faceRect, finish.grain * f.top.a * f.sculpt, dark);
      }
      canvas.restore();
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
      LinearGradient(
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

  // A fine matte grain over [rect]: specks a shade darker and a shade
  // lighter, the same specks every frame.
  static void _grain(Canvas canvas, Rect rect, double amount, bool dark) {
    final shade = <Offset>[];
    final light = <Offset>[];
    var seed = 0x2545F491;
    int next() {
      seed ^= (seed << 13) & 0xFFFFFFFF;
      seed ^= seed >> 17;
      seed ^= (seed << 5) & 0xFFFFFFFF;
      return seed;
    }

    for (var y = rect.top; y < rect.bottom; y += 2) {
      for (var x = rect.left; x < rect.right; x += 2) {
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
          ..color = const Color(0xFF000000)
              .withValues(alpha: (dark ? 0.22 : 0.10) * amount),
      )
      ..drawPoints(
        PointMode.points,
        light,
        Paint()
          ..strokeWidth = 1
          ..color = const Color(0xFFFFFFFF)
              .withValues(alpha: (dark ? 0.08 : 0.22) * amount),
      );
  }

  @override
  bool shouldRepaint(_CapPainter old) =>
      old.face != face ||
      old.walls != walls ||
      old.direction != direction ||
      old.seat != seat;
}

/// What a part stands on ([KeycapGroundScope]): Keycap's parts are made from
/// what they stand on. On the plate a key stands on its switch; on a card or a sheet
/// it sits in a socket cut into it; in a well it stands on the well's floor.
enum KeycapGround {
  /// The keyboard's plate: the page itself. The default.
  plate,

  /// A card: a large light well that is read or written in
  /// ([KeycapWell.page]).
  card,

  /// A panel laid over the keyboard: a dialog, a sheet, a menu, a popover
  /// ([KeycapPanel]).
  sheet,

  /// A well cut into the plate: a field, a track, a group of keys
  /// ([KeycapWell]).
  well,
}

/// Says what the parts under it stand on. Keycap's own containers set it:
/// [KeycapWell] a well (a card when it is a page), [KeycapPanel] a sheet.
/// An app that draws a card or a sheet of its own wraps its content in one,
/// so the keys on it sit in sockets as they do on Keycap's own.
///
/// With none above a part, the part is on the plate.
///
/// ```dart
/// KeycapGroundScope(ground: KeycapGround.card, child: KeycapButton(onPressed: save, child: const Text('Save')))
/// ```
class KeycapGroundScope extends InheritedWidget {
  /// Puts [child] on [ground].
  const KeycapGroundScope({
    super.key,
    required this.ground,
    required super.child,
  });

  /// What the parts below stand on.
  final KeycapGround ground;

  /// The ground [context] stands on: [KeycapGround.plate] with no scope above.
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

/// An opening cut into the case: where a group of rows, a card or a field's
/// text sits. A small well's background (a field's, a search's, a track's) is a
/// shade darker than the case, in light and dark mode, so it never reads as a
/// card; a [page] (a large well read or written in) is on
/// [KeycapColors.page], the lightest surface. The plate's thickness shows as a hard
/// band along its top inside edge (no soft shadow: a hole in the plate, not
/// a tray) and its bottom edge catches the light. [backgroundColor] recolours it (a pressed
/// row), [borderColor] draws a band inside its edge (a focused field), both
/// springing as they change.
///
/// ```dart
/// KeycapWell(child: Column(children: rows))
/// ```
class KeycapWell extends StatelessWidget {
  /// A well round [child].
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

  /// What sits in the well.
  final Widget? child;

  /// Whether it is a page: a large well that is read or written in (a
  /// group of rows, a card, a table, a note's text), on
  /// [KeycapColors.page]. The rows in it press and latch in the page's
  /// colours ([isPage]).
  final bool page;

  /// Whether [context] sits in a page ([KeycapWell.page]), for a row to
  /// take the page's pressed and chosen backgrounds.
  static bool isPage(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_PageScope>()?.page ?? false;

  /// The well's corners; the theme's medium step
  /// ([KeycapThemeData.shapeScheme], 12) when null.
  final BorderRadiusGeometry? radius;

  /// The background's colour; the theme's well when null.
  final Color? backgroundColor;

  /// A band inside the well's edge (a focused field's), or none.
  final Color? borderColor;

  /// The enclosing control's style and states for its outline.
  final RawStyleOf? outlineStyle;

  /// The band's width.
  final double borderWidth;

  /// The space between the well's edge and [child].
  final EdgeInsetsGeometry padding;

  /// Overrides for the well: [RawStyle.backgroundColor] its background, [RawStyle.sideColor]
  /// and [RawStyle.side] its edge, [RawStyle.shape] its outline, else
  /// [RawStyle.borderRadius] its corners' radii (over [radius]), else
  /// [RawStyle.corners] its corners (steps of the theme's scale).
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners` and
  /// `padding`.
  final KeycapStyle? style;

  /// Whether [child] is clipped to the well's corners.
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

  /// How deep the well is cut.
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
    Path outline(RRect rr) =>
        shape!.getOuterPath(rr.outerRect, textDirection: direction);
    void draw(RRect rr, Paint paint) {
      if (shape == null) {
        canvas.drawRRect(rr, paint);
      } else {
        canvas.drawPath(outline(rr), paint);
      }
    }

    void add(Path path, RRect rr) {
      if (shape == null) {
        path.addRRect(rr);
      } else {
        path.addPath(outline(rr), Offset.zero);
      }
    }

    if (under) {
      // Keyboard focus: the backlight shows through the cut round the well,
      // deepest along its front, with no line round it.
      paintKeycapFootLight(canvas, well, look.light, draw: draw);
      draw(well, Paint()..color = look.floor);
      return;
    }
    canvas.save();
    if (shape == null) {
      canvas.clipRRect(well);
    } else {
      canvas.clipPath(outline(well));
    }
    // The plate's thickness, seen along the top inside edge of the cut: a
    // hard band, no soft shadow, so the opening reads as a hole cut in the
    // plate and never as a tray or a card.
    final band = Path()..fillType = PathFillType.evenOdd;
    add(band, well);
    add(band, well.shift(Offset(0, look.depth)));
    canvas.drawPath(band, Paint()..color = look.shade);
    // The light caught along the bottom inside edge.
    final lip = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(rect.inflate(12));
    add(lip, well.shift(Offset(0, -_lipOf(look.depth))));
    canvas.save();
    canvas.clipRect(Rect.fromLTRB(0, size.height / 2, size.width, size.height));
    canvas.drawPath(lip, Paint()..color = look.lip);
    canvas.restore();
    canvas.restore();
    // The cut's edge, a hard pixel: darker along the top, lit along the
    // bottom.
    draw(
      well.deflate(edgeWidth / 2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = edgeWidth
        ..shader = LinearGradient(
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

/// A panel of keycap plastic laid over the keyboard: a dialog's, a sheet's,
/// a menu's. Flat, a fine edge, a soft shadow on the keys below.
///
/// ```dart
/// KeycapPanel(child: Padding(padding: const EdgeInsets.all(24), child: body))
/// ```
class KeycapPanel extends StatelessWidget {
  /// A panel under [child].
  const KeycapPanel({
    super.key,
    required this.child,
    this.radius,
    this.shape,
    this.color,
    this.elevated = true,
  });

  /// What the panel holds.
  final Widget child;

  /// Its corners; the theme's large step ([KeycapThemeData.shapeScheme], 16)
  /// on every corner when null.
  final BorderRadiusGeometry? radius;

  /// Its outline, over [radius]: a bevelled or a notched panel. The theme's
  /// large step when [radius] is null and the theme's corners are not round.
  final OutlinedBorder? shape;

  /// Its plastic; the theme's panel when null.
  final Color? color;

  /// Whether it casts its shadow (a sheet at the foot of the screen still
  /// does; a panel inside another does not).
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final corners =
        radius ?? BorderRadius.circular(theme.radius(RawCorner.large));
    final outline =
        shape ??
        (radius == null
            ? theme.shapeOf(RawCorner.large)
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
        decoration: ShapeDecoration(
          color: color ?? c.panel,
          shape: outline.copyWith(side: BorderSide(color: c.edge, width: 0.5)),
          shadows: shadows,
        ),
        child: ClipPath(
          clipper: ShapeBorderClipper(shape: outline, textDirection: direction),
          child: KeycapGroundScope(ground: KeycapGround.sheet, child: child),
        ),
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? c.panel,
        borderRadius: corners,
        border: Border.all(color: c.edge, width: 0.5),
        boxShadow: shadows,
      ),
      child: ClipRRect(
        borderRadius: corners.resolve(direction),
        child: KeycapGroundScope(ground: KeycapGround.sheet, child: child),
      ),
    );
  }
}

/// The text of [slot] when it is a [Text]: its string, or its span's plain
/// text. Parts read it for a screen reader's label when a slot's text is
/// a [Text]; any other widget speaks for itself.
///
/// ```dart
/// final text = keycapTextOf(const Text('Save')); // 'Save'
/// ```
String? keycapTextOf(Widget? slot) => slot is Text
    ? (slot.data ?? slot.textSpan?.toPlainText(includeSemanticsLabels: false))
    : null;

/// [child] in capitals when it is a [Text] of a string, in the capitals of
/// its own locale or else [locale] ([upperCaseFor]); any other widget as
/// given. A screen reader hears the text as written.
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

/// [child], a slot's text, set in [style] over the text's style around it,
/// with [maxLines], [overflow], [textAlign] and [softWrap] as its defaults:
/// a [Text] reads in them, and any other widget lays out as given with them
/// as the default for the [Text]s inside it.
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

/// The kinds of key in Keycap's colourway; each is moulded in its own
/// plastic, and a key's kind never changes with its state.
enum KeycapKind {
  /// A light key: a neutral control.
  alpha,

  /// A darker key: a secondary control.
  modifier,

  /// The one coloured key: a screen's main action.
  accent,

  /// A key that destroys something, in a dialog that confirms it.
  danger,
}

/// How far down a latched key sits: below its neighbours, above a pressed
/// one.
const double keycapLatchTravel = 0.55;

/// The surface of a [kind] key in [theme] at [states]: pressed, it travels down
/// onto its switch; [latched], it sits part way down and is moulded in the
/// modifier plastic (an alpha's latch reads as a modifier's); off, it fades
/// toward the case and casts no shadow (a coloured key goes neutral first:
/// its colour says what it does, and a key that does nothing says nothing,
/// while its legend still reads); focused, its foot is ringed in the
/// focus backlight. [backlit] lets the theme's backlight
/// ([KeycapThemeData.backlight]) show. The cap takes the theme's profile,
/// finish and corners: [corner]'s step of its shape scheme, or [radius].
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
}) {
  final c = theme.colors;
  final off = states.contains(WidgetState.disabled);
  final cap = switch (kind) {
    KeycapKind.accent || KeycapKind.danger when off => c.alpha,
    KeycapKind.alpha => latched ? c.modifier : c.alpha,
    KeycapKind.modifier => c.modifier,
    KeycapKind.accent => c.accent,
    KeycapKind.danger => c.danger,
  };
  final light = theme.backlight;
  final under =
      backlit &&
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
    dish: theme.profile.dish,
    finish: theme.finish,
    focus: states.contains(WidgetState.focused)
        ? keycapFocusLight(c)
        : keycapFocusLight(c).withValues(alpha: 0),
    backlight: under ? lit : c.backlight.withValues(alpha: 0),
    glow: light.glow,
    // A lit legend glows in the light's hue near white, by its strength,
    // wherever the light shows: by day the colourway's own light shows not.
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

/// A part's cursor from its style's layers ([RawStyle.mouseCursor]), per
/// state: null when no layer gives one, so the part keeps its own.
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

/// [child] sized by [style]: its [RawStyle.fixedSize] in each direction it
/// gives, else at least its [RawStyle.minimumSize] and no more than its
/// [RawStyle.maximumSize]; untouched by [style], [child] itself.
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

/// A part's box as [style] sizes it, as Material's `ButtonStyle` does: its
/// `fixedSize` in each direction it gives (a side it leaves infinite keeps
/// the part's), else at least its `minimumSize` (else [minWidth] and
/// [minHeight], the part's own, which yield to a `maximumSize` under them)
/// and at most its `maximumSize` (else [maxWidth] and [maxHeight]).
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

/// A drawn surface's size ([own]: a checkbox's key, a switch's slot, a row
/// key's height) as [style] gives it: its `fixedSize` in each direction it
/// gives, else [own] grown to its `minimumSize`, at most its
/// `maximumSize`.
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

/// Whether [style] shapes its part: a shape, a radius or corners of its own.
///
/// ```dart
/// keycapShaped(RawStyleOf([style, theme.cardStyle], const {}))
/// ```
bool keycapShaped(RawStyleOf style) =>
    style.shape != null || style.borderRadius != null || style.corners != null;

/// [border] [by] further in, for a fill nested in it: concentric (each
/// radius less the inset, never below 0) for a corner border and the
/// Flutter borders one stands in for, the same shape on the smaller box for
/// any other.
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

/// The outline [by] round [border], for the slot a key sits in: concentric
/// (each radius plus [by]) for a corner border and the Flutter borders one
/// stands in for, so the key inside runs at the slot's radius less the
/// inset; null for any other shape (the slot keeps its own).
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

/// The outline [style] gives a part, or null when it gives none: its
/// [RawStyle.shape], else its [RawStyle.corners] (steps of [theme]'s scale
/// over [step]), else its [RawStyle.borderRadius] in the theme's corner
/// style.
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

/// [border]'s corner radii, resolved in [direction]: a corner border's or
/// a rounded border's own (before any inset it carries, which it keeps
/// through copyWith), a stadium's as round as a box allows, none for a
/// shape with no radii to read.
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

/// A [KeycapWell]'s style from a part's resolved [style]: its
/// [RawStyle.shape], [RawStyle.borderRadius], [RawStyle.corners] and
/// [RawStyle.side], for the well the part draws; null when it gives none.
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

/// The outline a well an app shapes gives the parts it holds: a fill nested
/// in it (a chosen row's background) runs concentric to it, the well's radius
/// less the fill's inset, never below 0. Only a shape on the nested part's
/// own style overrides it.
///
/// ```dart
/// KeycapNest(outline: keycapInset(well, padding), child: rows)
/// ```
class KeycapNest extends InheritedWidget {
  /// [child] held in [outline].
  const KeycapNest({super.key, required this.outline, required super.child});

  /// The well's outline, brought in to its content's edge.
  final OutlinedBorder outline;

  /// The outline of the well an app shapes round [context], or null.
  static OutlinedBorder? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<KeycapNest>()?.outline;

  @override
  bool updateShouldNotify(KeycapNest oldWidget) => oldWidget.outline != outline;
}

/// A cap's legend as [style] dresses it: its glyphs in [RawStyle.iconColor]
/// when given, its [RawStyle.foregroundBuilder] round it and its
/// [RawStyle.backgroundBuilder] under it, on the cap's top face.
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

/// An entry's text (a menu entry, a command, a split or swipe action, a
/// table column): its [widget] (the entry's `labelWidget`) set in [style]
/// when given, else [label] as a [Text] in it.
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
