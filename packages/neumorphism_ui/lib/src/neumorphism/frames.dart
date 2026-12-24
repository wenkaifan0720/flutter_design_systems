// The material: one small painter, used by name, gives every raised and pressed surface. Flutter has no inset box shadow,
// so a pressed face is an inverted copy of its own shape, blurred and clipped to it.
//
// What a surface stands on decides what it draws, so raised and pressed can't stack up: `NeumorphicSurface.resolve` is the
// whole table. A slab inside a slab is a small part, with no second big shadow. A part on a part is a plain step. A well
// inside a well is a floor, one engraved edge with no second inset. Pages use `NeumorphicSlab` and `NeumorphicWell`, which take
// no radius and no colour.

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPalette;

import 'helpers/geometry.dart';
import 'theme.dart';
import 'component_themes.dart';
import 'styled.dart';
import 'helpers/inner_shade.dart';
import 'helpers/moulded.dart';
import 'helpers/pointer_depth.dart';
import 'helpers/risen_focus.dart';
import 'helpers/corners.dart';
import 'helpers/relief.dart';
import 'merge.dart';
import 'shapes.dart' show NeumorphicShapes;

/// The levels of the material, named for what they are.
enum NeumorphicSurfaceLevel {
  /// Buttons, knobs, chips, tiles: raised a little.
  part,

  /// A card: raised out of the wall.
  slab,

  /// A hero object: raised furthest. Only on the wall.
  casting,

  /// A switch's slot, a slider's track, a latched control: pressed a little.
  groove,

  /// A chart's or a list's bed, a bank of buttons, a tray: pressed in.
  well,
}

/// What a surface really draws, once it knows what it stands on.
enum NeumorphicDraw {
  /// A shallow raised surface.
  part,

  /// A raised card surface.
  slab,

  /// A deeply raised object surface.
  casting,

  /// Raised nothing: a surface with a catch-light. A part on a part.
  step,

  /// A shallow pressed surface.
  groove,

  /// A deeply pressed surface.
  well,

  /// Pressed nothing: a well's floor with one engraved edge. A well in a well.
  floor,
}

/// Paints no cast shadow, catch-light or inset under it, leaving only surfaces and marks: what a tinted-out screen leaves.
/// For checks: a state must still read here.
///
/// ```dart
/// NeumorphicFlatScope(child: NeumorphicButton(onPressed: () {}, child: Text('Save')))
/// ```
class NeumorphicFlatScope extends InheritedWidget {
  /// Creates a [NeumorphicFlatScope].
  const NeumorphicFlatScope({
    super.key,
    this.flat = true,
    this.relief = 1,
    required super.child,
  });

  /// Whether the parts under it are flat. False gives them their relief back, so a part can keep its scope in the tree
  /// while it turns flat and back without being rebuilt from scratch.
  final bool flat;

  /// How much of their relief the parts under it keep, 1 to 0: a part on its way to flat and back eases its light and
  /// shadow instead of losing them at once.
  final double relief;

  /// Whether shadows and catch-lights are disabled by the nearest enclosing scope.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<NeumorphicFlatScope>()?.flat ??
      false;

  /// The share of their relief parts keep under the nearest enclosing scope: 1 outside any.
  static double reliefOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<NeumorphicFlatScope>()
          ?.relief ??
      1;
  @override
  bool updateShouldNotify(NeumorphicFlatScope old) =>
      old.flat != flat || old.relief != relief;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool>('flat', flat, defaultValue: true))
      ..add(DoubleProperty('relief', relief, defaultValue: 1));
  }
}

Paint _blurred(Color color, double blur) => Paint()
  ..color = color
  ..isAntiAlias = true
  ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur / 2);

Paint _facePaint(Color ground, Shader? face) {
  final paint = Paint()..isAntiAlias = true;
  if (face == null) {
    // The material has one face colour. A gradient with two identical stops
    // adds a shader and its GPU program work without changing that colour.
    paint.color = ground;
  } else {
    paint.shader = face;
  }
  return paint;
}

/// [face] as the relief's form gives it: the part's own when [elevation] has no form; else the form in [base]'s tones,
/// or in the background's for a plain surface (no [face] of its own). A surface that carries colours of its own and names no
/// [base] (a switch's lit track, a slider's span, a star) keeps them: a form shades a colour only where the part names
/// it.
Shader? _formed(
  Rect box,
  NeumorphicColors c,
  NeumorphicReliefDepth elevation,
  Shader? face,
  Color? base,
) {
  final form = elevation.form;
  if (form == null || (face != null && base == null)) return face;
  return neumorphicFormSurface(box, c, form, base);
}

/// A surface of [box] in [form], in [base]'s own tones (the background's when null): null where the surface is the background's one
/// tone.
Shader? neumorphicFormSurface(
  Rect box,
  NeumorphicColors c,
  NeumorphicForm form, [
  Color? base,
]) {
  final hi = base == null ? c.surfaceStart : _shade(base, .08);
  final lo = base == null ? c.surfaceEnd : _shade(base, -.1);
  return switch (form) {
    NeumorphicForm.flat =>
      base == null ? null : neumorphicLinearGradient(box, 0, [base, base]),
    NeumorphicForm.convex => neumorphicLinearGradient(box, c.litAngle(145), [
      hi,
      lo,
    ]),
    NeumorphicForm.concave => neumorphicLinearGradient(box, c.litAngle(145), [
      lo,
      hi,
    ]),
    NeumorphicForm.dome => RadialGradient(
      center: Alignment(c.litAcross(.32) * 2 - 1, c.litDown(.32) * 2 - 1),
      radius: .95,
      colors: base == null
          ? [c.domeLight, c.domeMid, c.domeDark]
          : [hi, base, lo],
    ).createShader(box),
  };
}

Color _shade(Color base, double by) {
  final hsl = HSLColor.fromColor(base);
  return hsl
      .withLightness((hsl.lightness + by).clamp(0.0, 1.0))
      .toColor()
      .withValues(alpha: base.a);
}

/// [shape] grown by [spread] on each side of [box] (shrunk when negative), as a box shadow's spread grows its box.
Path _spread(Path shape, Rect box, double spread) {
  if (spread == 0 || box.isEmpty) return shape;
  final sx = (box.width + 2 * spread) / box.width;
  final sy = (box.height + 2 * spread) / box.height;
  final c = box.center;
  return shape.transform(
    Float64List.fromList([
      sx, 0, 0, 0, //
      0, sy, 0, 0, //
      0, 0, 1, 0, //
      c.dx - sx * c.dx, c.dy - sy * c.dy, 0, 1,
    ]),
  );
}

/// A cast shadow's reach: an offset, drawn for the light at the top left and painted toward where the light stands
/// ([NeumorphicLightPlacement.lit]), and a CSS blur.
typedef NeumorphicThrow = (Offset, double);

/// Raises [shape]: a dark shadow, a light shadow, the surface, a catch-light and a crease.
void neumorphicPaintRaised(
  Canvas canvas,
  Path shape,
  NeumorphicColors c, {
  required NeumorphicThrow light,
  required NeumorphicThrow dark,
  Color? lightColor,
  Color? darkColor,
  Shader? surface,
  Color? base,
  double surfaceAngle = 145,
  bool flat = false,
  bool innerHighlight = false,
  NeumorphicReliefDepth elevation = const NeumorphicReliefDepth(),
}) {
  final box = shape.getBounds();
  final given = elevation.shadows;
  if (!flat && given != null) {
    for (final s in given) {
      canvas.drawPath(
        _spread(shape, box, s.spreadRadius).shift(s.offset),
        s.toPaint(),
      );
    }
  } else if (!flat && elevation.depth > 0) {
    Color strength(Color color) =>
        color.withValues(alpha: math.min(1.0, color.a * elevation.strength));
    // By night the light side stays close to the surface, a innerHighlight and not a halo: it never reaches further than the dark
    // side's own offset.
    final lit = c.dark && lightColor == null
        ? (light.$1 * .4, light.$2 * .45)
        : light;
    canvas.drawPath(
      shape.shift(c.lit(dark.$1) * elevation.depth),
      _blurred(
        strength(darkColor ?? c.shadow),
        dark.$2 * elevation.depth * elevation.blur,
      ),
    );
    canvas.drawPath(
      shape.shift(c.lit(lit.$1) * elevation.depth),
      _blurred(
        strength(lightColor ?? c.highlight),
        lit.$2 * elevation.depth * elevation.blur,
      ),
    );
  }
  canvas.drawPath(
    shape,
    _facePaint(c.background, _formed(box, c, elevation, surface, base)),
  );
  if (!flat && innerHighlight) _paintEdges(canvas, shape, box, c);
}

void _paintEdges(
  Canvas canvas,
  Path shape,
  Rect box,
  NeumorphicColors c, [
  double opacity = 1,
]) {
  canvas.save();
  canvas.clipPath(shape);
  canvas.drawPath(
    _outside(shape, box, c.lit(const Offset(1, 1)), 4),
    neumorphicFillPaint(
      c.innerHighlight.withValues(alpha: c.innerHighlight.a * opacity),
    ),
  );
  canvas.drawPath(
    _outside(shape, box, c.lit(const Offset(-1, -1)), 4),
    neumorphicFillPaint(c.crease.withValues(alpha: c.crease.a * opacity)),
  );
  canvas.restore();
}

Path _outside(Path shape, Rect box, Offset by, double pad) => Path()
  ..fillType = PathFillType.evenOdd
  ..addRect(box.inflate(pad))
  ..addPath(shape, by);

/// Paints the pressed surface and its two inset shadows. Each shadow fades across the surface beneath its content.
void neumorphicPaintPressed(
  Canvas canvas,
  Path shape,
  NeumorphicColors c, {
  required NeumorphicThrow light,
  required NeumorphicThrow dark,
  Color? lightColor,
  Color? darkColor,
  Color? tone,
  Shader? surface,
  Color? base,
  double surfaceAngle = 145,
  bool flat = false,
  NeumorphicReliefDepth elevation = const NeumorphicReliefDepth(),
}) {
  final box = shape.getBounds();
  canvas.drawPath(
    shape,
    _facePaint(c.background, _formed(box, c, elevation, surface, base)),
  );
  if (flat) return;
  final given = elevation.shadows;
  if (given != null) {
    // An app's own shadows, inside the pressed surface.
    canvas.save();
    canvas.clipPath(shape);
    for (final s in given) {
      final pad = s.blurRadius + s.offset.distance + s.spreadRadius.abs() + 2;
      canvas.drawPath(
        _outside(_spread(shape, box, -s.spreadRadius), box, s.offset, pad),
        s.toPaint(),
      );
    }
    canvas.restore();
    return;
  }
  if (elevation.depth == 0) return;
  Color strength(Color color) =>
      color.withValues(alpha: math.min(1.0, color.a * elevation.strength));
  // A coloured surface keeps its colour: its light and shade inside are its own lighter and darker tones, never the
  // ground's white wash over it.
  if (tone != null) {
    final (hi, lo) = neumorphicTones(tone, c);
    lightColor = hi;
    darkColor = lo.withValues(alpha: math.max(lo.a, darkColor?.a ?? 0));
  }
  canvas.save();
  canvas.clipPath(shape);
  final pad =
      (light.$2 * elevation.blur +
              dark.$2 * elevation.blur +
              light.$1.distance +
              dark.$1.distance) *
          elevation.depth +
      2;
  neumorphicPaintInside(
    canvas,
    shape,
    c.lit(light.$1) * elevation.depth,
    strength(lightColor ?? c.highlight),
    blur: light.$2 * elevation.depth * elevation.blur / 2,
    pad: pad,
  );
  neumorphicPaintInside(
    canvas,
    shape,
    c.lit(dark.$1) * elevation.depth,
    strength(darkColor ?? c.shadowInset),
    blur: dark.$2 * elevation.depth * elevation.blur / 2,
    pad: pad,
  );
  canvas.restore();
}

/// A coloured surface's own lighter and darker tones, for the light and shade inside it: the pigment's own when the surface
/// is the pigment, else the colour moved toward white and black.
(Color, Color) neumorphicTones(Color surface, NeumorphicColors c) {
  final opaque = surface.withValues(alpha: 1);
  if (opaque == c.pigment.withValues(alpha: 1)) {
    return (
      c.pigmentHi.withValues(alpha: .55),
      c.pigmentDk.withValues(alpha: .75),
    );
  }
  final hsl = HSLColor.fromColor(opaque);
  return (
    hsl
        .withLightness((hsl.lightness + .12).clamp(0.0, 1.0))
        .toColor()
        .withValues(alpha: .55),
    hsl
        .withLightness((hsl.lightness - .2).clamp(0.0, 1.0))
        .toColor()
        .withValues(alpha: .75),
  );
}

/// Whether [fill] is a colour of its own (a pigment surface), not the background or a tint of it.
bool neumorphicIsColourSurface(Color? fill, NeumorphicColors c) {
  if (fill == null || fill.a < .5) return false;
  final g = c.background;
  final d = (fill.r - g.r).abs() + (fill.g - g.g).abs() + (fill.b - g.b).abs();
  return d > .3 && HSLColor.fromColor(fill).saturation > .2;
}

/// The text and glyph on an action's surface of [fill], when the part's style names no foreground: the accent's colour on the
/// accent (and with no fill, whose surface is the accent), the wall's colour on the wall, and on any other colour whichever
/// of the two reads better on it. A translucent fill is read as laid over the wall. A foreground the style gives wins
/// over it, as given.
Color neumorphicForegroundOn(Color? fill, NeumorphicColors c) {
  if (fill == null) return c.onPigment;
  final face = fill.a == 1 ? fill : Color.alphaBlend(fill, c.background);
  if (face == c.pigment) return c.onPigment;
  if (face == c.background) return c.text;
  return RawPalette.mostReadable([c.onPigment, c.text], on: [face]);
}

/// One level on [shape], by name: each [NeumorphicDraw] is its own pair of shadows, the light one thrown up toward the
/// light at the top start and the dark one down away from it; a raised level casts them round the shape, a pressed one
/// inside it.
void neumorphicPaintCast(
  Canvas canvas,
  Path shape,
  NeumorphicDraw draw,
  NeumorphicColors c, {
  bool flat = false,
  Shader? surface,
  Color? base,
  Color? tone,
  NeumorphicReliefDepth elevation = const NeumorphicReliefDepth(),
}) {
  switch (draw) {
    case NeumorphicDraw.part:
      neumorphicPaintRaised(
        canvas,
        shape,
        c,
        light: (const Offset(-4, -4), 10),
        dark: (const Offset(5, 5), 12),
        surface: surface,
        base: base,
        flat: flat,
        elevation: elevation,
      );
    case NeumorphicDraw.slab:
      neumorphicPaintRaised(
        canvas,
        shape,
        c,
        // The brighter dark-mode highlight belongs near the surface. A wide
        // throw can wash over a caption sitting above a card on the wall.
        light: c.dark
            ? (const Offset(-5, -5), 12)
            : (const Offset(-10, -10), 24),
        dark: (const Offset(12, 12), 28),
        surface: surface,
        base: base,
        flat: flat,
        elevation: elevation,
      );
    case NeumorphicDraw.casting:
      neumorphicPaintRaised(
        canvas,
        shape,
        c,
        light: (const Offset(-16, -16), 36),
        dark: (const Offset(20, 20), 44),
        darkColor: c.shadowDeep,
        surface: surface,
        base: base,
        flat: flat,
        elevation: elevation,
      );
    case NeumorphicDraw.step:
      neumorphicPaintRaised(
        canvas,
        shape,
        c,
        light: (const Offset(-1, -1), 3),
        dark: (const Offset(1, 1), 3),
        surface: surface,
        base: base,
        flat: flat,
        elevation: elevation,
      );
    case NeumorphicDraw.groove:
      neumorphicPaintPressed(
        canvas,
        shape,
        c,
        tone: tone,
        light: (const Offset(-3, -3), 7),
        dark: (const Offset(3, 3), 7),
        surface: surface,
        base: base,
        flat: flat,
        elevation: elevation,
      );
    case NeumorphicDraw.well:
      neumorphicPaintPressed(
        canvas,
        shape,
        c,
        tone: tone,
        light: (const Offset(-6, -6), 14),
        dark: (const Offset(6, 6), 14),
        surface: surface,
        base: base,
        flat: flat,
        elevation: elevation,
      );
    case NeumorphicDraw.floor:
      neumorphicPaintPressed(
        canvas,
        shape,
        c,
        tone: tone,
        light: (const Offset(-1, -1), 3),
        dark: (const Offset(1, 1), 3),
        surface: surface,
        base: base,
        flat: flat,
        elevation: elevation,
      );
  }
}

/// Keyboard focus on a moulded part, said in the material: the part rises. Its two shadows go deeper and crisper, a
/// wide pair (the part stands further off the wall) and a near pair close under its edge: the lit side brighter, the
/// shaded side darker, in the wall's own light and shade, never the pigment and never a line. The near pair carries
/// the focus clearly, its shade on a light background and its light in dark mode. Painted round [shape] and never over it, so
/// the surface and its text stays as they are. Never a press: pressed in means on. [amount] eases it in and out; [reach]
/// scales the wide pair to a small part (a cell in its bank, a slider's thumb), the near pair keeping its width.
/// [NeumorphicReliefDepth.focusLift] of [elevation] scales the whole lift, its least throw too; 0 draws none.
void neumorphicPaintFocusLift(
  Canvas canvas,
  Path shape,
  NeumorphicColors c, {
  double amount = 1,
  double reach = 1,
  NeumorphicReliefDepth elevation = const NeumorphicReliefDepth(),
}) {
  final lift = elevation.focusLift;
  if (amount <= 0 || lift <= 0) return;
  // Focus shows on a look with its relief turned low too: by default the lift keeps a least throw of its own (.75 of
  // the depth, a near pair of 5.5), which the relief's focusLift scales as it scales the rest.
  final depth = math.max(elevation.depth, .75) * lift;
  final least = 5.5 * lift;
  final d = depth * reach;
  final box = shape.getBounds();
  canvas.save();
  canvas.clipPath(_outside(shape, box, Offset.zero, 40 * d + 16));
  final shade = c.shadowDeep;
  final white = const Color(0xFFFFFFFF);
  // The lit side: the day's white, and at night the wall lit toward its ink, without the pigment's hue.
  final lit = c.dark ? Color.lerp(c.background, c.text, .7)! : white;
  // A small part (a checkbox's box) rises a little less, so its lit copy never reads as a second box beside it.
  final near = (math.min(box.width, box.height) * .22)
      .clamp(least, math.max(least, 9 * depth * math.sqrt(reach)))
      .toDouble();
  // At night the light round a long part (a stepper's groove, a wide button) stays close to its edge, with only a
  // breath of the wide light: a wide soft light read as a glow beside its keys, and a light thrown further as a second
  // pill above it. It is blurred as every relief light is, so it falls off over several pixels: never a hard copy of
  // the outline, with a notch where that copy ends. A round or small part keeps its longer throw, which a clear focus needs,
  // and so does a slim one (a chip).
  final large =
      c.dark &&
      near * .9 > 6 * lift &&
      box.shortestSide >= 40 &&
      box.longestSide >= 1.5 * box.shortestSide;
  final rim = large ? 5 * lift : near * .9;
  // The wide pair.
  canvas.drawPath(
    shape.shift(c.lit(const Offset(9, 9)) * d),
    _blurred(
      shade.withValues(alpha: math.min(1, shade.a * 1.5) * amount),
      18 * d,
    ),
  );
  canvas.drawPath(
    shape.shift(c.lit(const Offset(-7, -7)) * d),
    _blurred(
      lit.withValues(alpha: (large ? .12 : (c.dark ? .28 : 1)) * amount),
      16 * d,
    ),
  );
  // The near pair, crisp under the edge.
  canvas.drawPath(
    shape.shift(c.lit(Offset(near, near))),
    _blurred(
      shade.withValues(alpha: math.min(1, shade.a * 2.1) * amount),
      near * .55,
    ),
  );
  canvas.drawPath(
    shape.shift(c.lit(Offset(-rim, -rim))),
    _blurred(lit.withValues(alpha: (c.dark ? .95 : 1) * amount), near * .55),
  );
  canvas.restore();
}

/// How far toward the wall's light a socket's lip lifts at rest by night (1 is the light as given): a box or a radio
/// found by its edge reads by night as by day.
const double _nightSocketLip = 2.4;

/// The lit lip of a well that deepens for focus, by [focus]. In light mode the light is already strong and the deeper shade
/// carries the depth. In dark mode that shade is lost on the dark background, so the lip along the bottom and end lifts from
/// the faint edge toward twice its reach: still a edge, never a glow. Null in light mode: the wall's own light.
Color? _deeperLip(NeumorphicColors c, double focus) => c.dark && focus > 0
    ? Color.lerp(c.background, c.highlight, 1 + focus)
    : null;

/// Keyboard focus on a hollow that has no deeper inset of its own (a switch's slot, a slider's groove): it stays a
/// hollow and goes a little deeper, one more long, soft shade inside its edge, as a field's well deepens. No light pair
/// and no line, and nothing outside the edge, so a focused hollow never reads as a slab. [amount] eases it in and out.
void neumorphicPaintHollowFocus(
  Canvas canvas,
  Path shape,
  NeumorphicColors c, {
  double amount = 1,
}) {
  if (amount <= 0) return;
  final box = shape.getBounds();
  final reach = (box.shortestSide * .25).clamp(2.0, 4.0).toDouble();
  final shade = c.shadowInset;
  canvas.save();
  canvas.clipPath(shape);
  neumorphicPaintInside(
    canvas,
    shape,
    c.lit(Offset(reach, reach)),
    shade.withValues(alpha: shade.a * .7 * amount),
    blur: reach * 2.5 / 2,
    pad: reach * 3 + 2,
  );
  canvas.restore();
}

/// Eases a surface's focus, depth and tint together.
class _FaceTween extends Tween<(double, double, double)> {
  _FaceTween({super.end});

  @override
  (double, double, double) lerp(double t) {
    final a = begin ?? end!, b = end!;
    return (
      a.$1 + (b.$1 - a.$1) * t,
      a.$2 + (b.$2 - a.$2) * t,
      a.$3 + (b.$3 - a.$3) * t,
    );
  }
}

class _CastPainter extends CustomPainter {
  _CastPainter(
    this.draw,
    this.radius,
    this.round,
    this.c,
    this.flat,
    this.live,
    this.outlined,
    this.depression,
    this.pressedDraw, {
    this.boundary = false,
    this.border,
    this.fill,
    this.side,
    this.elevation = const NeumorphicReliefDepth(),
    this.focus = 0,
  });
  final NeumorphicDraw draw;
  final double radius;
  final bool round, flat, outlined, boundary;

  /// How much of the pigment's tint lies on the surface: 0 off, 1 on.
  final double live;
  final NeumorphicColors c;
  final double depression;
  final NeumorphicDraw pressedDraw;
  final OutlinedBorder? border;
  final Color? fill;
  final BorderSide? side;
  final NeumorphicReliefDepth elevation;

  /// How far a focused groove or well has deepened, 0 to 1.
  final double focus;
  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final shape =
        border?.getOuterPath(box) ??
        neumorphicRound(
          RRect.fromRectAndRadius(
            box,
            Radius.circular(round ? size.shortestSide / 2 : radius),
          ),
        );
    // A colour face (the pigment on a checked box, a filled key) keeps its colour when it sinks.
    final tone = neumorphicIsColourSurface(fill, c) ? fill : null;
    final face = fill == null
        ? null
        : neumorphicLinearGradient(box, 145, [fill!, fill!]);
    if (depression == 0 && boundary && draw == NeumorphicDraw.groove) {
      // A control found by its edge, with no line to find it by: a tighter, darker inset, so the well's rim reads
      // as an edge at a glance, day and night.
      // Focus deepens it: a longer, softer, darker inset (it stays a hollow, never raised: a raised field read as a
      // slab), and the caret does the rest.
      // By night the wall's light and shade both sit close to the dark wall: the socket's lip lifts further and its
      // shade goes deeper than by day, so its edge (and each state's change of it) reads as the day's does.
      final f = focus;
      neumorphicPaintPressed(
        canvas,
        shape,
        c,
        light: (Offset(-3 - 2 * f, -3 - 2 * f), 5 + 5 * f),
        lightColor: c.dark
            ? Color.lerp(c.background, c.highlight, _nightSocketLip + 2.6 * f)
            : _deeperLip(c, f),
        dark: (Offset(3 + 3 * f, 3 + 3 * f), 5 + 7 * f),
        darkColor: c.shadowInset.withValues(
          alpha: math.min(
            1,
            c.shadowInset.a *
                ((c.dark ? 1.7 : 1.35) + (c.dark ? 1.3 : .75) * f),
          ),
        ),
        surface: face,
        base: fill,
        tone: tone,
        flat: flat,
        elevation: elevation,
      );
    } else if (depression == 0 &&
        focus > 0 &&
        (draw == NeumorphicDraw.groove || draw == NeumorphicDraw.well)) {
      // A focused groove or well goes deeper, by [focus]: a longer, softer, darker inset. It stays a hollow: focus
      // never raises an inset part, which would turn the field into a slab.
      final (o, b) = draw == NeumorphicDraw.groove ? (3.0, 7.0) : (6.0, 14.0);
      final f = focus;
      neumorphicPaintPressed(
        canvas,
        shape,
        c,
        light: (Offset(-o - 2 * f, -o - 2 * f), b + 5 * f),
        lightColor: _deeperLip(c, f),
        dark: (Offset(o + 3 * f, o + 3 * f), b + 7 * f),
        darkColor: c.shadowInset.withValues(
          alpha: math.min(1, c.shadowInset.a * (1 + .7 * f)),
        ),
        surface: face,
        base: fill,
        tone: tone,
        flat: flat,
        elevation: elevation,
      );
    } else if (depression == 0) {
      neumorphicPaintCast(
        canvas,
        shape,
        draw,
        c,
        flat: flat,
        surface: face,
        base: fill,
        tone: tone,
        elevation: elevation,
      );
    } else if (depression == 1) {
      neumorphicPaintCast(
        canvas,
        shape,
        pressedDraw,
        c,
        flat: flat,
        surface: face,
        base: fill,
        tone: tone,
        elevation: elevation,
      );
    } else {
      // One depth from raised through flat to pressed: the raised pair shrinks to nothing by the middle, where the
      // face lies flush with the wall, and the pressed pair grows from nothing after it. A release runs back the same
      // way from wherever it is.
      final up = math.max(0.0, 1 - 2 * depression);
      final down = math.max(0.0, 2 * depression - 1);
      neumorphicPaintRaised(
        canvas,
        shape,
        c,
        light: (const Offset(-4, -4), 10),
        dark: (const Offset(5, 5), 12),
        surface: face,
        base: fill,
        elevation: elevation.copyWith(
          depth: elevation.depth * up,
          strength: elevation.strength * up,
        ),
        flat: flat || draw == NeumorphicDraw.step || up == 0,
        innerHighlight: false,
      );
      neumorphicPaintPressed(
        canvas,
        shape,
        c,
        light: (const Offset(-3, -3), 7),
        dark: (const Offset(3, 3), 7),
        surface: face,
        base: fill,
        tone: tone,
        elevation: elevation.copyWith(
          depth: elevation.depth * down,
          strength: elevation.strength * down,
        ),
        flat: flat || pressedDraw == NeumorphicDraw.floor || down == 0,
      );
    }
    if (live > 0) {
      // Selected or on: one even tint of the pigment over the whole pressed face, never a band.
      canvas.drawPath(
        shape,
        Paint()
          ..isAntiAlias = true
          ..color = c.wash.withValues(alpha: c.wash.a * live),
      );
    }
    if (outlined || side != null) {
      final edge = side ?? BorderSide(color: c.edge, width: 1.5);
      if (border != null) {
        border!.copyWith(side: edge).paint(canvas, box);
      } else if (edge.style != BorderStyle.none) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            box.deflate(edge.width / 2),
            Radius.circular(
              ((round ? size.shortestSide / 2 : radius) - edge.width / 2).clamp(
                0,
                double.infinity,
              ),
            ),
          ),
          neumorphicStrokePaint(edge.color, edge.width),
        );
      }
    } else if (flat && boundary) {
      // A control found by its edge, lying flat, has no relief left to be found by: its outline is printed in the quiet
      // ink, as a flat switch's track and a flat dial's collar are, so a radio or box is still there beside its words.
      canvas.drawPath(shape, neumorphicStrokePaint(c.quiet, 1));
    }
  }

  @override
  bool shouldRepaint(_CastPainter o) =>
      o.draw != draw ||
      o.radius != radius ||
      o.round != round ||
      o.c != c ||
      o.flat != flat ||
      o.live != live ||
      o.outlined != outlined ||
      o.boundary != boundary ||
      o.depression != depression ||
      o.focus != focus ||
      o.pressedDraw != pressedDraw ||
      o.border != border ||
      o.fill != fill ||
      o.side != side ||
      o.elevation != elevation;
}

/// What [child]'s surfaces stand on, with no surface of its own drawn. A carousel's frame seats its slides as on a
/// surface: a card in it casts as a part does, so its whole cast stays inside the frame, where a slab's cast (50 px) would
/// be cut by the frame into a tray under the slide.
class NeumorphicSeat extends StatelessWidget {
  /// Seats [child]'s surfaces on [on].
  const NeumorphicSeat({super.key, required this.on, required this.child});

  /// What the surfaces inside stand on.
  final NeumorphicDraw on;

  /// The content seated.
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      NeumorphicHolder(drawn: on, child: child);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<NeumorphicDraw>('on', on));
  }
}

/// The surface a part stands in, as it makes itself known to the parts inside it: what it draws ([drawn]: raised,
/// sunken or flush, and how deep), its outline ([shape]), how far inside it its content starts ([padding]) and how wide
/// its printed edge is ([rim]). Every Neumorphism surface is one for what it holds: a slab, a well, a button's face, a
/// field's groove. [maybeOf] finds the nearest.
///
/// An app's own container publishes itself with one, so the look's parts inside it stand in it as they do in the
/// look's own: a part on a published part is a step, a well in a published well its floor. What a part does with it is
/// its own choice ([NeumorphicMerge]).
///
/// ```dart
/// Builder(
///   builder: (context) {
///     final holder = NeumorphicHolder.maybeOf(context);
///     return Text(holder?.sunken ?? false ? 'In a well' : 'Not in a well');
///   },
/// )
/// ```
class NeumorphicHolder extends InheritedWidget {
  /// Publishes a surface that draws [drawn] to [child], with its outline [shape], its content [padding] inside it and
  /// its printed edge's width [rim].
  ///
  /// ```dart
  /// NeumorphicHolder(
  ///   drawn: NeumorphicDraw.well,
  ///   shape: NeumorphicTheme.of(context).shapes.corner(18),
  ///   padding: const EdgeInsets.all(14),
  ///   child: NeumorphicWell(child: Text('The floor of a well')),
  /// )
  /// ```
  const NeumorphicHolder({
    super.key,
    required this.drawn,
    this.shape,
    this.padding = EdgeInsets.zero,
    this.rim = 0,
    required super.child,
  }) : assert(rim >= 0);

  /// What the surface draws, once it knows what it stands on: a part, a slab or a casting is raised (each deeper than
  /// the last), a groove or a well is sunken (the well deeper), a step or a floor is flush with what holds it.
  final NeumorphicDraw drawn;

  /// The surface's outline, or null where it has none to line up with (a seat with no face of its own).
  final OutlinedBorder? shape;

  /// How far inside the surface's outline its content starts.
  final EdgeInsets padding;

  /// The width of the surface's printed edge: 0 where it has none.
  final double rim;

  /// Whether the surface stands out of what holds it: a part, a slab or a casting.
  bool get raised => switch (drawn) {
    NeumorphicDraw.part ||
    NeumorphicDraw.slab ||
    NeumorphicDraw.casting => true,
    _ => false,
  };

  /// Whether the surface is pressed into what holds it: a groove or a well.
  bool get sunken =>
      drawn == NeumorphicDraw.groove || drawn == NeumorphicDraw.well;

  /// Whether the surface is flush with what holds it, neither raised nor sunken: a step (a part on a part) or a floor (a
  /// well in a well).
  bool get flush =>
      drawn == NeumorphicDraw.step || drawn == NeumorphicDraw.floor;

  /// The surface [context] stands in, or null on the wall.
  ///
  /// [context] depends on it, so it builds again when the surface changes.
  static NeumorphicHolder? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<NeumorphicHolder>();

  @override
  bool updateShouldNotify(NeumorphicHolder oldWidget) =>
      oldWidget.drawn != drawn ||
      oldWidget.shape != shape ||
      oldWidget.padding != padding ||
      oldWidget.rim != rim;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<NeumorphicDraw>('drawn', drawn))
      ..add(
        DiagnosticsProperty<OutlinedBorder>('shape', shape, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<EdgeInsets>(
          'padding',
          padding,
          defaultValue: EdgeInsets.zero,
        ),
      )
      ..add(DoubleProperty('rim', rim, defaultValue: 0));
  }
}

/// The outline of the surface holding [context], how far inside it its content starts, and how wide its edge is: what
/// a part needs to line its own outline up with its holder's, as a grouped list's rows do. Null outside a surface.
/// Hidden from the barrel: [NeumorphicHolder.maybeOf] is the public reading.
({OutlinedBorder border, EdgeInsets padding, double rim})? neumorphicHolder(
  BuildContext context,
) {
  final holder = NeumorphicHolder.maybeOf(context);
  final border = holder?.shape;
  return border == null
      ? null
      : (border: border, padding: holder!.padding, rim: holder.rim);
}

/// What a surface of [cast] in [context] stands on, as its choice ([merge], else the nearest [NeumorphicMergeScope],
/// else the theme's [NeumorphicThemeData.merges]) has it: the holder's [NeumorphicHolder.drawn] where it merges, null
/// (the wall) where it stands separate. Hidden from the barrel.
NeumorphicDraw? neumorphicStandingOn(
  BuildContext context,
  NeumorphicSurfaceLevel cast, {
  NeumorphicMerge? merge,
}) =>
    NeumorphicMerge.resolve(context, own: merge, level: cast) ==
        NeumorphicMerge.separate
    ? null
    : NeumorphicSurface.on(context);

/// A surface of the material. Hidden from the barrel: pages use `NeumorphicSlab` and `NeumorphicWell`, and a part uses this.
/// [round] is for an object: a dial's body, a knob, a push button. Anything holding text stays on [NeumorphicRadii].
///
/// ```dart
/// NeumorphicSurface(cast: NeumorphicSurfaceLevel.part, padding: EdgeInsets.all(16), child: Text('Raised content'))
/// ```
class NeumorphicSurface extends StatelessWidget {
  /// Creates a [NeumorphicSurface].
  const NeumorphicSurface({
    super.key,
    required this.cast,
    this.radius,
    this.round = false,
    this.padding = EdgeInsets.zero,
    this.live = false,
    this.outlined = false,
    this.boundary = false,
    this.depression = 0,
    this.style,
    this.themeStyle,
    this.shape,
    this.states = const {},
    this.merge,
    this.child,
  }) : assert((radius ?? 0) >= 0),
       assert(depression >= 0 && depression <= 1);

  /// The intended relief level, resolved against the surrounding surface.
  final NeumorphicSurfaceLevel cast;

  /// The fallback corner radius when no shape overrides it.
  final double? radius;

  /// Whether the fallback surface is circular.
  final bool round;

  /// Space between the surface and its content, before any shape inset.
  final EdgeInsetsGeometry padding;

  /// A tint of the pigment: this surface is on.
  final bool live;

  /// Adds a printed boundary when the theme's high-contrast setting is enabled.
  final bool outlined;

  /// A control a person finds by its edge (a checkbox, a radio, a field): with no line drawn round it, its groove sits
  /// deeper, a tighter and darker inset, so the relief alone shows where it is.
  final bool boundary;

  /// A moulded part's progress into a groove, from zero to one.
  final double depression;

  /// The widget override, read before [themeStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final NeumorphicStyle? style;

  /// The owning component's theme.
  final NeumorphicStyle? themeStyle;

  /// The role's shape knob, after style overrides; null keeps the drawn shape.
  final OutlinedBorder? shape;

  /// Additional states such as selection or an editing error.
  final Set<WidgetState> states;

  /// Whether the surface, standing in another ([NeumorphicHolder]), is moulded from it as the look draws it
  /// ([NeumorphicMerge.merge]: a well in a well is its floor) or moulded on its own as on the wall
  /// ([NeumorphicMerge.separate]: a second well); null leaves it to the nearest [NeumorphicMergeScope] and the theme's
  /// [NeumorphicThemeData.merges].
  final NeumorphicMerge? merge;

  /// The content placed inside this component.
  final Widget? child;

  /// What [cast] draws standing on [on]; null is the wall. The whole of the nesting rule.
  static NeumorphicDraw resolve(
    NeumorphicSurfaceLevel cast,
    NeumorphicDraw? on,
  ) {
    switch (cast) {
      case NeumorphicSurfaceLevel.groove:
        return on == NeumorphicDraw.groove || on == NeumorphicDraw.floor
            ? NeumorphicDraw.floor
            : NeumorphicDraw.groove;
      case NeumorphicSurfaceLevel.well:
        return switch (on) {
          NeumorphicDraw.well ||
          NeumorphicDraw.groove ||
          NeumorphicDraw.floor => NeumorphicDraw.floor,
          NeumorphicDraw.part || NeumorphicDraw.step => NeumorphicDraw.groove,
          _ => NeumorphicDraw.well,
        };
      case NeumorphicSurfaceLevel.part:
        return on == NeumorphicDraw.part || on == NeumorphicDraw.step
            ? NeumorphicDraw.step
            : NeumorphicDraw.part;
      case NeumorphicSurfaceLevel.slab:
        return switch (on) {
          null => NeumorphicDraw.slab,
          NeumorphicDraw.part || NeumorphicDraw.step => NeumorphicDraw.step,
          _ => NeumorphicDraw.part,
        };
      case NeumorphicSurfaceLevel.casting:
        return switch (on) {
          null => NeumorphicDraw.casting,
          NeumorphicDraw.part || NeumorphicDraw.step => NeumorphicDraw.step,
          _ => NeumorphicDraw.part,
        };
    }
  }

  static double _defaultRadius(
    NeumorphicShapes s,
    NeumorphicSurfaceLevel cast,
  ) => switch (cast) {
    NeumorphicSurfaceLevel.slab || NeumorphicSurfaceLevel.casting => s.slab,
    NeumorphicSurfaceLevel.well => s.well,
    NeumorphicSurfaceLevel.part || NeumorphicSurfaceLevel.groove => s.control,
  };

  /// What this context's next surface stands on: null on the wall.
  static NeumorphicDraw? on(BuildContext context) =>
      NeumorphicHolder.maybeOf(context)?.drawn;

  @override
  Widget build(BuildContext context) {
    final theme = NeumorphicTheme.of(context);
    final c = theme.colors;
    // What it stands on, as its choice has it: a surface that stands separate draws as on the wall.
    final standing = neumorphicStandingOn(context, cast, merge: merge);
    final draw = resolve(cast, standing);
    // An app's plain outline keeps its width and shape in error, in the look's failure ink.
    final look = neumorphicStateColors(
      neumorphicStyleOf(
        [style, themeStyle],
        {...NeumorphicStatesScope.of(context), ...states},
      ),
      c,
    );
    final ownPadding =
        look.padding(Directionality.of(context)) ??
        padding.resolve(Directionality.of(context));
    final customShape = look.shape ?? shape;
    final familyShape = round
        ? theme.shapes.circle()
        : theme.shapes.corner(radius ?? _defaultRadius(theme.shapes, cast));
    final edge =
        look.side ??
        (outlined && theme.highContrast || look.sideColor != null
            ? BorderSide(
                color: look.sideColor ?? c.edge,
                width: neumorphicEdgeWidth,
              )
            : null);
    return AnimatedNeumorphicShape(
      shape: neumorphicCut(context, look, shape ?? familyShape),
      builder: (context, border) {
        final safePadding =
            ownPadding +
            (customShape?.dimensions.resolve(Directionality.of(context)) ??
                EdgeInsets.zero);
        Widget content = Padding(padding: safePadding, child: child);
        final words = look.textStyle;
        final foreground = look.foregroundColor;
        if (words != null || foreground != null) {
          content = DefaultTextStyle.merge(
            style: (words ?? const TextStyle()).copyWith(color: foreground),
            child: content,
          );
        }
        if (foreground != null || look.iconSize != null) {
          content = IconTheme.merge(
            data: IconThemeData(color: foreground, size: look.iconSize),
            child: content,
          );
        }
        content = neumorphicSized(look, content);
        // A groove or a well with focus (a field being typed in, a code's cell, the wheel) deepens; the caret, or the
        // lens, does the rest. Eased, and always in the tree. Inside a part that rises for focus (a row's icon well, a
        // card's picture window) it keeps its depth: the rise says where focus is.
        final focused =
            (draw == NeumorphicDraw.groove || draw == NeumorphicDraw.well) &&
            (states.contains(WidgetState.focused) ||
                NeumorphicStatesScope.of(context)
                    .contains(WidgetState.focused)) &&
            !NeumorphicRisenFocus.of(context);
        // A socket that is itself the control (a box, a radio, a field's well: found by its edge) answers the pointer
        // in the same depth: part of the way down under it, and all the way while it is held. Inside a part that
        // swells or rises it keeps its depth, as above.
        final socket =
            boundary &&
            draw == NeumorphicDraw.groove &&
            !states.contains(WidgetState.disabled) &&
            !NeumorphicSwellingFace.of(context) &&
            !NeumorphicRisenFocus.of(context);
        final held = socket && states.contains(WidgetState.pressed);
        final under = socket && states.contains(WidgetState.hovered);
        final motion = NeumorphicMotion.of(context);
        // A flat scope's relief share eases the light and shadow rather than dropping them at once.
        final relief = NeumorphicFlatScope.reliefOf(context);
        final own = neumorphicElevation(theme, look);
        final elevation = relief >= 1
            ? own
            : own.copyWith(
                depth: own.depth * relief,
                strength: own.strength * relief,
              );
        // A part chosen or let go (raised to pressed in, and back) moves through one depth, flush at the middle, and
        // its wash comes and goes with it; nothing switches at once.
        final sinks =
            cast == NeumorphicSurfaceLevel.part ||
            cast == NeumorphicSurfaceLevel.groove;
        final pressedDraw = resolve(NeumorphicSurfaceLevel.groove, standing);
        final raisedDraw = resolve(NeumorphicSurfaceLevel.part, standing);
        final face = TweenAnimationBuilder<(double, double, double)>(
          tween: _FaceTween(
            end: (
              focused || held
                  ? 1
                  : under
                  ? neumorphicHoverDepth
                  : 0,
              cast == NeumorphicSurfaceLevel.groove ? 1 : 0,
              live ? 1 : 0,
            ),
          ),
          duration: motion.state,
          curve: motion.standard,
          builder: (context, value, child) {
            final (focus, sink, wash) = value;
            final moving = sinks && sink > 0 && sink < 1;
            return CustomPaint(
              painter: _CastPainter(
                moving ? raisedDraw : draw,
                radius ?? _defaultRadius(theme.shapes, cast),
                round,
                c,
                NeumorphicFlatScope.of(context),
                wash.clamp(0.0, 1.0),
                outlined && theme.highContrast,
                moving ? math.max(depression, sink) : depression,
                pressedDraw,
                boundary: boundary,
                border: border,
                fill: look.backgroundColor,
                side: edge,
                elevation: elevation,
                focus: focus.clamp(0.0, 1.0),
              ),
              child: child,
            );
          },
          child: NeumorphicHolder(
            drawn: draw,
            shape: border,
            padding: safePadding,
            rim: edge == null || edge.style == BorderStyle.none
                ? 0
                : edge.width,
            child: content,
          ),
        );
        // A face of the ground's colour shows only by its shadows, which no reading of pixels can place: a control's,
        // a slot's, a field's or a well's face is marked as one item for ui_core's keyline and label checks. A card
        // and the hero cast hold things judged by their own keylines, so they stay unmarked.
        return switch (cast) {
          NeumorphicSurfaceLevel.slab || NeumorphicSurfaceLevel.casting => face,
          _ => face,
        };
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<NeumorphicSurfaceLevel>('cast', cast))
      ..add(DoubleProperty('radius', radius, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('round', round, defaultValue: false))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: EdgeInsets.zero,
        ),
      )
      ..add(DiagnosticsProperty<bool>('live', live, defaultValue: false))
      ..add(
        DiagnosticsProperty<bool>('outlined', outlined, defaultValue: false),
      )
      ..add(
        DiagnosticsProperty<bool>('boundary', boundary, defaultValue: false),
      )
      ..add(DoubleProperty('depression', depression, defaultValue: 0))
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'themeStyle',
          themeStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<OutlinedBorder>('shape', shape, defaultValue: null),
      )
      ..add(
        IterableProperty<WidgetState>(
          'states',
          states,
          defaultValue: const <WidgetState>{},
        ),
      )
      ..add(EnumProperty<NeumorphicMerge>('merge', merge, defaultValue: null));
  }
}

/// A slab raised out of the wall, holding whatever you give it. For a card with a head use `NeumorphicCard`. It takes no radius
/// and no colour: its shape is the look's. A slab inside a slab comes out a small part, never a second big shadow.
///
/// ```dart
/// NeumorphicSlab(child: NeumorphicKvRow(label: Text('A label'), value: Text('A value'), isFirst: true))
/// ```
class NeumorphicSlab extends StatelessWidget {
  /// Creates a [NeumorphicSlab].
  const NeumorphicSlab({
    super.key,
    required this.child,
    this.padding,
    this.style,
    this.merge,
  });

  /// The content placed inside this component.
  final Widget child;

  /// Surface, outline, padding, minimum size and inherited content styling,
  /// before the card component theme. Explicit child styles keep precedence.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final NeumorphicStyle? style;

  /// The space inside the card: null is [inset], 20 on a phone and 24 on a desktop.
  final EdgeInsetsGeometry? padding;

  /// Whether the slab, standing in another surface, is moulded from it as the look draws it ([NeumorphicMerge.merge]: a
  /// slab in a slab is a part, with no second big shadow) or moulded on its own ([NeumorphicMerge.separate]: a second
  /// slab); null leaves it to the nearest [NeumorphicMergeScope] and the theme's [NeumorphicThemeData.merges].
  final NeumorphicMerge? merge;

  /// The default inset, for a child that bleeds to the edge by hand.
  static EdgeInsets inset(NeumorphicThemeData t) =>
      EdgeInsets.all(t.desk ? 24 : 20);
  @override
  // A slab (a card, a list's section) holds its own keylines: ui_core's keyline check measures every screen built on it.
  Widget build(BuildContext context) => NeumorphicSurface(
    cast: NeumorphicSurfaceLevel.slab,
    style: style,
    themeStyle: NeumorphicTheme.of(context).cardStyle,
    padding: padding ?? inset(NeumorphicTheme.of(context)),
    merge: merge,
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: null,
        ),
      )
      ..add(EnumProperty<NeumorphicMerge>('merge', merge, defaultValue: null));
  }
}

/// A well pressed in: a chart's bed, a list of times, a stat. Words and marks stand in it, on the same text colours as anywhere. It
/// takes no radius and no colour. A well inside a well comes out a plain minimum, never a second inset.
///
/// ```dart
/// NeumorphicWell(padding: const EdgeInsets.all(14), child: NeumorphicStepRow(time: Text('09:00'), title: Text('A step')))
/// ```
class NeumorphicWell extends StatelessWidget {
  /// Creates a [NeumorphicWell].
  const NeumorphicWell({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.small = false,
    this.style,
    this.merge,
  });

  /// The content placed inside this component.
  final Widget child;

  /// Space between the surface and its content, before any shape inset.
  final EdgeInsetsGeometry padding;

  /// Surface, outline, padding, minimum size and inherited content styling.
  /// Explicit child styles keep precedence.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final NeumorphicStyle? style;

  /// A small well: a stat, a note, one line.
  final bool small;

  /// Whether the well, standing in another surface, is moulded from it as the look draws it ([NeumorphicMerge.merge]: a
  /// well in a well is its floor, one engraved edge; a well on a part a groove) or moulded on its own
  /// ([NeumorphicMerge.separate]: a second, full inset); null leaves it to the nearest [NeumorphicMergeScope] and the
  /// theme's [NeumorphicThemeData.merges].
  final NeumorphicMerge? merge;
  @override
  Widget build(BuildContext context) => NeumorphicSurface(
    cast: NeumorphicSurfaceLevel.well,
    style: style,
    themeStyle: NeumorphicTheme.of(context).cardStyle,
    radius: small
        ? NeumorphicTheme.of(context).shapes.control
        : NeumorphicTheme.of(context).shapes.well,
    padding: padding,
    merge: merge,
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: const EdgeInsets.all(14),
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<bool>('small', small, defaultValue: false))
      ..add(EnumProperty<NeumorphicMerge>('merge', merge, defaultValue: null));
  }
}
