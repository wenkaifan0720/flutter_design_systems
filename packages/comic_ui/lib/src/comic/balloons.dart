// What people say and what numbers shout: balloons, thought clouds, bursts and stamps. Each shape is drawn from the words it
// holds, one path for body and tail, so a tail can't come away from a balloon whatever the words do.

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawCorner, upperCaseFor;

import 'parts/geometry.dart';
import 'parts/lettering.dart' show comicRightToLeftScript;
import 'layout.dart';
import 'theme.dart';
import 'component_themes.dart';
import 'styled.dart';
import 'parts/style_guard.dart';
import 'knobs.dart' show ComicSpace;
import 'parts/content.dart';
import 'ink.dart' show ComicPen, ComicPenKind;
import 'parts/corners.dart';

/// A balloon's border, which its text stands clear of before their grid inset.
const double _balloonRim = 2.5;

/// A sound word's plate border at its full size, the same.
const double _soundRim = 2.5;

/// Where a balloon's tail leaves it. `bottomStart` and `bottomEnd` hang under it, `side` points back at a speaker standing at
/// its start, `top` rises from it, `none` is a caption in a balloon's shape.
enum ComicTail {
  /// Points below the body toward the reading-order start.
  bottomStart,

  /// Points below the body toward the reading-order end.
  bottomEnd,

  /// Points from the reading-order start edge.
  side,

  /// Points above the body.
  top,

  /// Draws the body without a tail.
  none,
}

/// How far past the body a tail reaches, when a tail takes space.
const double _tailBelow = 19, _tailSide = 19;

/// The body a balloon is drawn in: what kind of speaking it is.
enum ComicBalloonForm {
  /// A rounded box: Comic's own speech.
  rounded,

  /// An oval: speech as most comics letter it.
  oval,

  /// A cloud of puffs: a thought.
  cloud,

  /// A jagged edge: a shout.
  jagged,
}

/// Space inside [form]'s body that words keep clear of, past a rounded box's: an oval's and a cloud's curve, a shout's
/// points.
EdgeInsets comicBalloonFormPadding(ComicBalloonForm form) => switch (form) {
  ComicBalloonForm.rounded => EdgeInsets.zero,
  ComicBalloonForm.oval => const EdgeInsets.symmetric(
    horizontal: 14,
    vertical: 6,
  ),
  ComicBalloonForm.cloud => const EdgeInsets.symmetric(
    horizontal: 14,
    vertical: 10,
  ),
  ComicBalloonForm.jagged => const EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 12,
  ),
};

Path _balloonBody(
  double w,
  double h,
  double r,
  ComicBalloonForm form,
  int seed,
) {
  final box = Rect.fromLTWH(0, 0, w, h).deflate(1.25);
  switch (form) {
    case ComicBalloonForm.rounded:
      return Path()..addRRect(
        RRect.fromRectAndRadius(box, Radius.circular(math.max(0, r - 1.25))),
      );
    case ComicBalloonForm.oval:
      return Path()..addOval(box);
    case ComicBalloonForm.cloud:
      final puff = (math.min(w, h) * .18).clamp(5.0, 16.0);
      final rx = math.max(1.0, box.width / 2 - puff),
          ry = math.max(1.0, box.height / 2 - puff);
      final c = box.center;
      var cloud = Path()
        ..addOval(Rect.fromCenter(center: c, width: 2 * rx, height: 2 * ry));
      final around =
          math.pi * (3 * (rx + ry) - math.sqrt((3 * rx + ry) * (rx + 3 * ry)));
      final n = math.max(8, (around / (puff * 1.5)).round());
      final rand = ComicRand(seed);
      for (var i = 0; i < n; i++) {
        final a = 2 * math.pi * (i + rand.range(-.12, .12)) / n;
        final k = puff * rand.range(.9, 1.1);
        cloud = Path.combine(
          PathOperation.union,
          cloud,
          Path()..addOval(
            Rect.fromCircle(
              center: c + Offset(rx * math.cos(a), ry * math.sin(a)),
              radius: math.min(k, puff),
            ),
          ),
        );
      }
      return cloud;
    case ComicBalloonForm.jagged:
      final rx = box.width / 2, ry = box.height / 2, c = box.center;
      final around =
          math.pi * (3 * (rx + ry) - math.sqrt((3 * rx + ry) * (rx + 3 * ry)));
      final n = math.max(10, (around / 26).round());
      final rand = ComicRand(seed);
      final deep = math.min(9.0, math.min(rx, ry) * .3);
      return comicPolyPath([
        for (var i = 0; i < 2 * n; i++)
          () {
            final a = math.pi * (i + rand.range(-.15, .15)) / n;
            final d = i.isEven ? 0.0 : deep * rand.range(.8, 1.2);
            return c + Offset((rx - d) * math.cos(a), (ry - d) * math.sin(a));
          }(),
      ]);
  }
}

/// A balloon's whole outline for a body of [w] by [h]: [form]'s body (a box rounded at [radius], Comic's own) and its
/// tail, one path. [at] places the tail's tip: how far along its edge, 0 to 1, or the usual distance from the start if
/// null. A tail's base stays on the straight of the edge, or deep in a curved body. [seed] moves a cloud's puffs and a
/// shout's points.
Path comicBalloonPath(
  double w,
  double h,
  ComicTail tail,
  double radius, {
  double? at,
  bool rtl = false,
  double scale = 1,
  ComicBalloonForm form = ComicBalloonForm.rounded,
  int seed = 0,
}) {
  final r = math.min(radius, math.min(w, h) / 2);
  final body = _balloonBody(w, h, r, form, seed);
  if (tail == ComicTail.none) return body;
  final boxy = form == ComicBalloonForm.rounded;
  final t = Path();
  double mx(double x) => rtl ? w - x : x;
  if (tail == ComicTail.side) {
    // The concept's left tail, its top a little under the top corner, held inside the body.
    final dy = boxy
        ? math.max(0.0, math.min(14.5, h - 26)) - 14.5
        : h / 2 - 27.5;
    final into = boxy ? 5.0 : math.max(5.0, w * .12);
    double y(double v) => v + dy;
    double sx(double v) => mx(v < 1.25 ? 1.25 + (v - 1.25) * scale : v);
    t
      ..moveTo(sx(into), y(19))
      ..lineTo(sx(1.25), y(19))
      ..cubicTo(sx(-4), y(21.5), sx(-11), y(20.5), sx(-18), y(16))
      ..cubicTo(sx(-14), y(25.5), sx(-6), y(32.5), sx(1.25), y(36))
      ..lineTo(sx(into), y(36))
      ..close();
    return Path.combine(PathOperation.union, body, t);
  }
  final up = tail == ComicTail.top;
  final baseY = up ? 1.25 : h - 1.25;
  final into = boxy ? 4.0 : math.max(4.0, h * .3);
  double ty(double v) => up ? baseY - v * scale : baseY + v * scale;
  final span = 30 * scale;
  final lean = tail == ComicTail.bottomEnd;
  final room = math.max(0.0, w - span);
  final usual = boxy ? 26.5 * scale : w * .22;
  var a = at != null
      ? (at * w - 1.5 * scale).clamp(0.0, room)
      : (lean ? room - usual : usual).clamp(0.0, room);
  // Past the corner's curve a tail's base would stand clear of the body.
  final least = math.min(boxy ? r * .4 : w * .12, room);
  a = a.clamp(least, math.max(room - least, least));
  double tx(double v) {
    final x = lean ? a + (span - v * scale) : a + v * scale;
    return mx(x);
  }

  t
    ..moveTo(tx(5), up ? baseY + into : baseY - into)
    ..lineTo(tx(5), ty(0))
    ..cubicTo(tx(6.6), ty(4.75), tx(6), ty(11.75), tx(1.5), ty(18.75))
    ..cubicTo(tx(11), ty(14.75), tx(18), ty(6.75), tx(21), ty(0))
    ..lineTo(tx(21), up ? baseY + into : baseY - into)
    ..close();
  return Path.combine(PathOperation.union, body, t);
}

/// A speech balloon's outline as a shape, for a style's `shape` or any [ShapeDecoration]: [form]'s body with [tail]'s
/// pointer, one path, drawn along [side]. The tail takes its space inside the box, as [dimensions] says, so a child
/// padded by them stands in the body.
///
/// ```dart
/// const ComicBalloon(
///   Text('Back in five.'),
///   style: ComicStyle(
///     shape: WidgetStatePropertyAll(ComicBalloonBorder(form: ComicBalloonForm.cloud, side: BorderSide(width: 2.5))),
///   ),
/// )
/// ```
class ComicBalloonBorder extends OutlinedBorder {
  /// A [form] balloon with its [tail].
  const ComicBalloonBorder({
    super.side,
    this.form = ComicBalloonForm.rounded,
    this.tail = ComicTail.bottomStart,
    this.tailAt,
    this.radius = 24,
    this.seed = 0,
  });

  /// The body's form.
  final ComicBalloonForm form;

  /// Where the tail leaves the body.
  final ComicTail tail;

  /// How far along its edge the tail points, 0 to 1; null: the usual place.
  final double? tailAt;

  /// A rounded body's corner radius.
  final double radius;

  /// Moves a cloud's puffs and a shout's points.
  final int seed;

  EdgeInsetsDirectional get _tailRoom => switch (tail) {
    ComicTail.side => const EdgeInsetsDirectional.only(start: _tailSide),
    ComicTail.top => const EdgeInsetsDirectional.only(top: _tailBelow),
    ComicTail.none => EdgeInsetsDirectional.zero,
    _ => const EdgeInsetsDirectional.only(bottom: _tailBelow),
  };

  @override
  EdgeInsetsGeometry get dimensions => _tailRoom
      .add(comicBalloonFormPadding(form))
      .add(EdgeInsets.all(side.strokeInset));

  @override
  ComicBalloonBorder copyWith({
    BorderSide? side,
    ComicBalloonForm? form,
    ComicTail? tail,
    double? tailAt,
    double? radius,
    int? seed,
  }) => ComicBalloonBorder(
    side: side ?? this.side,
    form: form ?? this.form,
    tail: tail ?? this.tail,
    tailAt: tailAt ?? this.tailAt,
    radius: radius ?? this.radius,
    seed: seed ?? this.seed,
  );

  @override
  ShapeBorder scale(double t) =>
      copyWith(side: side.scale(t), radius: radius * t);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final direction = textDirection ?? TextDirection.ltr;
    final body = _tailRoom.resolve(direction).deflateRect(rect);
    return comicBalloonPath(
      math.max(0, body.width),
      math.max(0, body.height),
      tail,
      radius,
      at: tailAt,
      rtl: direction == TextDirection.rtl,
      form: form,
      seed: seed,
    ).shift(body.topLeft);
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width <= 0) return;
    canvas.drawPath(
      getOuterPath(rect, textDirection: textDirection),
      side.toPaint()..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) => a is ComicBalloonBorder
      ? ComicBalloonBorder(
          side: BorderSide.lerp(a.side, side, t),
          form: t < .5 ? a.form : form,
          tail: t < .5 ? a.tail : tail,
          tailAt: t < .5 ? a.tailAt : tailAt,
          radius: a.radius + (radius - a.radius) * t,
          seed: t < .5 ? a.seed : seed,
        )
      : super.lerpFrom(a, t);

  @override
  bool operator ==(Object other) =>
      other is ComicBalloonBorder &&
      other.side == side &&
      other.form == form &&
      other.tail == tail &&
      other.tailAt == tailAt &&
      other.radius == radius &&
      other.seed == seed;

  @override
  int get hashCode => Object.hash(side, form, tail, tailAt, radius, seed);

  @override
  String toString() => 'ComicBalloonBorder(${form.name}, ${tail.name})';
}

class _BalloonPainter extends CustomPainter {
  _BalloonPainter(
    this.fill,
    this.line,
    this.tail,
    this.radius,
    this.at,
    this.rtl,
    this.room,
    this.width,
    this.tailScale, {
    this.shape,
    this.form = ComicBalloonForm.rounded,
    this.pen = ComicPen.technical,
  });
  final OutlinedBorder? shape;
  final ComicBalloonForm form;
  final ComicPen pen;

  void _ink(Canvas canvas, Path p, Paint stroke) =>
      pen.kind == ComicPenKind.technical
      ? canvas.drawPath(p, stroke)
      : pen.paintPath(canvas, p, line, width);
  final Color fill, line;
  final ComicTail tail;
  final double radius, width, tailScale;
  final double? at;
  final bool rtl, room;
  @override
  void paint(Canvas canvas, Size s) {
    final outline = shape;
    if (outline != null) {
      final p = outline.getOuterPath(
        Offset.zero & s,
        textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      );
      canvas.drawPath(p, comicFillPaint(fill));
      _ink(canvas, p, comicStrokePaint(line, width));
      return;
    }
    final side = room && tail == ComicTail.side ? _tailSide : 0.0;
    final below = room && tail == ComicTail.bottomStart
        ? _tailBelow * tailScale
        : room && tail == ComicTail.bottomEnd
        ? _tailBelow * tailScale
        : 0.0;
    final above = room && tail == ComicTail.top ? _tailBelow * tailScale : 0.0;
    final w = s.width - side, h = s.height - below - above;
    final p = comicBalloonPath(
      w,
      h,
      tail,
      radius,
      at: at,
      rtl: rtl,
      scale: tailScale,
      form: form,
    );
    canvas.save();
    canvas.translate(rtl ? 0 : side, above);
    canvas.drawPath(p, comicFillPaint(fill));
    _ink(
      canvas,
      p,
      comicStrokePaint(line, width)..strokeJoin = StrokeJoin.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BalloonPainter o) =>
      o.fill != fill ||
      o.line != line ||
      o.tail != tail ||
      o.radius != radius ||
      o.at != at ||
      o.rtl != rtl ||
      o.room != room ||
      o.tailScale != tailScale ||
      o.width != width ||
      o.shape != shape ||
      o.form != form ||
      o.pen != pen;
}

/// A speech balloon: paper at any hour, its text in caps, a by-line under them. It sizes itself to its text at any width,
/// and the tail is part of its outline, so no words can part them. It hugs its text at its column's start; [fill] takes the
/// column instead. [reserveTailSpace] counts the tail in its size (take it off where a speaker stands in the gap). [tailAt] points the
/// tail, 0 to 1 along its edge.
///
/// ```dart
/// ComicBalloon(Text('Bringing the first-aid kit.'), by: Text('Pat, 09:20'))
/// ```
class ComicBalloon extends StatelessWidget {
  /// Creates a [ComicBalloon].
  const ComicBalloon(
    this.words, {
    super.key,
    this.style,
    this.by,
    this.tail = ComicTail.bottomStart,
    this.tailAt,
    bool? reserveTailSpace,
    this.fill = false,
    this.small = false,
    this.form,
    this.child,
  }) : reserveTailSpace = reserveTailSpace ?? true;

  /// The body's form: a rounded box (Comic's own), an oval, a thought's cloud or a shout's points. Null takes the form
  /// of a [ComicBalloonBorder] the balloon's style or [ComicComponentThemes.balloonStyle] gives as its shape, else the
  /// rounded box.
  final ComicBalloonForm? form;

  /// The balloon's style over [ComicComponentThemes.balloonStyle]: fill, foreground, side, shape (a
  /// [ComicBalloonBorder] sets the form), padding and text style.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `padding` and
  /// `textStyle`.
  final ComicStyle? style;

  /// The text displayed in this composition.
  final Widget? words;

  /// The attribution printed with the text.
  final Widget? by;

  /// The edge and direction of the speech tail.
  final ComicTail tail;

  /// The fractional position of the tail along its edge.
  final double? tailAt;

  /// Reserves layout space for the balloon's tail.
  final bool reserveTailSpace;

  /// Whether or how the component fills its available space.
  final bool fill;

  /// Uses the smaller visual treatment.
  final bool small;

  /// Other things to say than words: stars over a line, say. Words go in caps on their own.
  final Widget? child;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final c = t.colors;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final look = comicStyleOf([style, t.components.balloonStyle], const {}),
        rim = comicBorderSide(t, look, c.outline);
    final themed = look.shape;
    final form =
        this.form ??
        (themed is ComicBalloonBorder ? themed.form : ComicBalloonForm.rounded);
    final textStyle = t.type.balloon
        .merge(look.textStyle)
        .copyWith(
          fontSize: small ? 13 : null,
          color: look.foregroundColor ?? c.onPaper,
        );
    // The words stand clear of the rim by a grid step, a point lower than the step alone sets them: lettering's optical
    // centre is above its box's.
    final own = small
        ? const EdgeInsetsDirectional.fromSTEB(
            _balloonRim + ComicSpace.near,
            _balloonRim + ComicSpace.close + ComicSpace.hair,
            _balloonRim + ComicSpace.near,
            _balloonRim + ComicSpace.close + ComicSpace.fine,
          )
        : const EdgeInsetsDirectional.fromSTEB(
            _balloonRim + ComicSpace.gap,
            _balloonRim + ComicSpace.near - ComicSpace.hair,
            _balloonRim + ComicSpace.gap,
            _balloonRim + ComicSpace.near,
          );
    final inset = form == ComicBalloonForm.rounded
        ? own
        : own.add(comicBalloonFormPadding(form));
    final byStyle = t.type.text(
      12,
      1.25,
      weight: FontWeight.w800,
      color: c.onPaperSecondary,
      tracking: .05,
    );
    // A plain column: a balloon hugs its words, and a stretching column would blow it out to the room it stands in.
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (words != null)
          comicText(words!, textStyle.leading(1.35), capitals: true),
        ?child,
        if (by != null)
          Padding(
            padding: const EdgeInsets.only(top: ComicSpace.close),
            child: comicText(by!, byStyle, capitals: true),
          ),
      ],
    );
    final extra = !reserveTailSpace
        ? EdgeInsetsDirectional.zero
        : switch (tail) {
            ComicTail.side => const EdgeInsetsDirectional.only(
              start: _tailSide,
            ),
            ComicTail.top => const EdgeInsetsDirectional.only(top: _tailBelow),
            ComicTail.none => EdgeInsetsDirectional.zero,
            _ => const EdgeInsetsDirectional.only(bottom: _tailBelow),
          };
    final shape = AnimatedComicShape(
      shape: themed is ComicBalloonBorder ? null : themed,
      builder: (context, outline) => CustomPaint(
        painter: _BalloonPainter(
          look.backgroundColor ?? c.paper,
          rim.color,
          tail,
          small ? 20 : 24,
          tailAt,
          rtl,
          reserveTailSpace,
          rim.width,
          1,
          shape: outline,
          form: form,
          pen: t.pen,
        ),
        child: Padding(
          padding: (look.padding(Directionality.of(context)) ?? inset).add(
            outline?.dimensions ?? extra,
          ),
          child: DefaultTextStyle.merge(style: textStyle, child: content),
        ),
      ),
    );
    return fill
        ? shape
        : Align(
            alignment: AlignmentDirectional.topStart,
            widthFactor: 1,
            heightFactor: 1,
            child: shape,
          );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('words', words, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('by', by, defaultValue: null))
      ..add(EnumProperty<ComicBalloonForm>('form', form, defaultValue: null))
      ..add(
        EnumProperty<ComicTail>(
          'tail',
          tail,
          defaultValue: ComicTail.bottomStart,
        ),
      )
      ..add(DoubleProperty('tailAt', tailAt, defaultValue: null))
      ..add(
        FlagProperty(
          'reserveTailSpace',
          value: reserveTailSpace,
          ifFalse: 'reserveTailSpace: false',
          defaultValue: true,
        ),
      )
      ..add(
        FlagProperty('fill', value: fill, ifTrue: 'fill', defaultValue: false),
      )
      ..add(
        FlagProperty(
          'small',
          value: small,
          ifTrue: 'small',
          defaultValue: false,
        ),
      );
  }
}

class _CloudPainter extends CustomPainter {
  _CloudPainter(
    this.fill,
    this.line,
    this.rx,
    this.ry,
    this.trail,
    this.rtl,
    this.pen,
    this.stroke,
  );
  final Color fill, line;

  /// The theme's pen, and how heavy it draws.
  final ComicPen pen;
  final double stroke;
  final double rx, ry;
  final int trail; // -1 start, 1 end, 0 none
  final bool rtl;

  static const double _bump = 8.6;
  @override
  void paint(Canvas canvas, Size s) {
    final cx = s.width / 2;
    final cy = rx > 0 ? ry + _bump + stroke + 1 : s.height / 2;
    // Ramanujan's perimeter: enough bumps to scallop it evenly, at any size.
    final h = math.pow(rx - ry, 2) / math.pow(rx + ry, 2);
    final perimeter =
        math.pi * (rx + ry) * (1 + 3 * h / (10 + math.sqrt(4 - 3 * h)));
    final k = math.max(9, (perimeter / 15).round());
    final bumps = Path()
      ..addOval(
        Rect.fromCenter(center: Offset(cx, cy), width: 2 * rx, height: 2 * ry),
      );
    for (var i = 0; i < k; i++) {
      final a = 2 * math.pi * i / k;
      bumps.addOval(
        Rect.fromCircle(
          center: Offset(cx + rx * math.cos(a), cy + ry * math.sin(a)),
          radius: _bump,
        ),
      );
    }
    // A technical pen's line shows its outer half round the fill. Any other pen draws the cloud's one outline.
    final technical = pen.kind == ComicPenKind.technical;
    final ink = comicStrokePaint(line, 2 * stroke);
    if (technical) canvas.drawPath(bumps, ink);
    if (trail != 0) {
      final dir = (trail > 0) != rtl ? 1.0 : -1.0;
      final x0 = cx + dir * rx * .48, y0 = cy + ry + _bump + 2;
      for (final (dx, dy, r) in const [
        (0.0, 3.0, 5.2),
        (7.0, 13.0, 3.6),
        (11.0, 21.0, 2.4),
      ]) {
        final o = Offset(x0 + dir * dx, y0 + dy);
        if (technical) canvas.drawCircle(o, r, ink..strokeWidth = stroke);
        canvas.drawCircle(o, r, comicFillPaint(fill));
        if (!technical) {
          pen.paintPath(
            canvas,
            Path()..addOval(Rect.fromCircle(center: o, radius: r)),
            line,
            stroke,
          );
        }
      }
    }
    canvas.drawPath(bumps, comicFillPaint(fill));
    if (!technical) {
      pen.paintPath(
        canvas,
        Path.combine(PathOperation.union, bumps, Path()),
        line,
        stroke,
      );
    }
  }

  @override
  bool shouldRepaint(_CloudPainter o) =>
      o.fill != fill ||
      o.line != line ||
      o.rx != rx ||
      o.ry != ry ||
      o.trail != trail ||
      o.rtl != rtl ||
      o.pen != pen ||
      o.stroke != stroke;
}

/// A thought: a scalloped cloud grown from its text, three bubbles trailing to a side. It keeps to its column, wrapping its
/// words to stay on the page, and stands at the column's start.
///
/// ```dart
/// ComicThought(Text('Who has the tent?'))
/// ```
class ComicThought extends StatelessWidget {
  /// Creates a [ComicThought].
  const ComicThought(
    this.words, {
    super.key,
    this.trailEnd = false,
    this.trail = true,
    this.style,
  });

  /// The text displayed in this composition.
  final Widget words;

  /// The bubbles go to the end, not the start.
  final bool trailEnd;

  /// Whether the thought cloud includes its trailing circles.
  final bool trail;

  /// This thought's style, over [ComicComponentThemes.balloonStyle]: fill (the cloud), side or edge (its outline), text
  /// style and foreground (its text: three dots in the lettering typeface, say).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `textStyle`.
  final ComicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final c = t.colors;
    final look = comicStyleOf([style, t.components.balloonStyle], const {});
    final said = comicTextOf(words);
    final text = comicTextStyle(
      t.type.text(
        14,
        1.2,
        weight: FontWeight.w800,
        color: c.onPaper,
        tracking: .03,
      ),
      look,
    );
    return comicSized(
      look,
      LayoutBuilder(
        builder: (context, box) {
          final bump = 8.6 + t.stroke + 1;
          final most = box.hasBoundedWidth ? box.maxWidth : 320.0;
          final room = math.max(
            40.0,
            math.min((most - 2 * bump - 28) / 1.35, 260.0),
          );
          // Any widget but a Text is laid out as given, the cloud round it.
          if (said == null || words is! Text) {
            return _ThoughtFit(
              room: room,
              paper: look.backgroundColor ?? c.paper,
              outline: look.sideColor ?? look.side?.color ?? c.outline,
              trail: trail ? (trailEnd ? 1 : -1) : 0,
              rtl: Directionality.of(context) == TextDirection.rtl,
              pen: t.pen,
              stroke: t.stroke,
              child: DefaultTextStyle.merge(
                style: text,
                textAlign: TextAlign.center,
                child: words,
              ),
            );
          }
          final words0 = style == null
              ? upperCaseFor(said, Localizations.maybeLocaleOf(context))
              : said;
          final tp = TextPainter(
            text: TextSpan(text: words0, style: text),
            textDirection: Directionality.of(context),
            textAlign: TextAlign.center,
            textScaler: MediaQuery.textScalerOf(context),
          )..layout(maxWidth: room);
          final w = tp.width, h = tp.height;
          tp.dispose();
          // An app's padding is the cloud's room round its words; Comic's is 14 across and 12 down.
          final pad = look
              .padding(Directionality.of(context))
              ?.resolve(Directionality.of(context));
          final rx = w / 2 * 1.35 + (pad == null ? 14 : pad.horizontal / 2),
              ry = h / 2 * 1.35 + (pad == null ? 12 : pad.vertical / 2);
          final tall = 2 * ry + 2 * bump + (trail ? 26 : 0);
          return comicOwnSize(
            width: 2 * (rx + bump),
            height: tall,
            child: CustomPaint(
              painter: _CloudPainter(
                look.backgroundColor ?? c.paper,
                look.sideColor ?? look.side?.color ?? c.outline,
                rx,

                ry,
                trail ? (trailEnd ? 1 : -1) : 0,
                Directionality.of(context) == TextDirection.rtl,
                t.pen,
                t.stroke,
              ),
              child: Padding(
                padding: EdgeInsets.only(bottom: trail ? ComicSpace.room : 0),
                child: Center(
                  child: SizedBox(
                    width: w + 1,
                    child: comicText(
                      words,
                      text,
                      capitals: style == null,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('words', words))
      ..add(
        FlagProperty(
          'trailEnd',
          value: trailEnd,
          ifTrue: 'trailEnd',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'trail',
          value: trail,
          ifFalse: 'trail: false',
          defaultValue: true,
        ),
      )
      ..add(
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}

/// A line laid out for a burst, with its place in the block.
class _Line {
  _Line(this.painter, this.y);
  final TextPainter painter;
  final double y;
}

/// The lines of a burst fitted into its star: laid out once, scaled down whole until no point along any line's edges
/// stands within [clear] of the star's edge. So a number of any length fits, and never clips.
class ComicBurstFit {
  ComicBurstFit._(this._lines, this.height, this.scale, this.clear);
  final List<_Line> _lines;

  /// The allocated height in logical pixels.
  final double height;

  /// The scale applied to the fitted drawing.
  final double scale;

  /// How far inside the star's edge the text keeps: the outline's inner half and a hair of the fill.
  final double clear;

  /// Creates a [ComicBurstFit].
  factory ComicBurstFit(
    Path star,
    Offset centre,
    List<(String, TextStyle, double)> rows,
    TextDirection dir, {
    double clear = 0,
  }) {
    final lines = <_Line>[];
    var y = 0.0;
    for (final (text, style, after) in rows) {
      final tp = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: dir,
        textAlign: TextAlign.center,
      )..layout();
      lines.add(_Line(tp, y));
      y += tp.height + after;
    }
    final fit = ComicBurstFit._(lines, y, 1, clear);
    return ComicBurstFit._(lines, y, fit._fit(star, centre), clear);
  }

  /// Whether every line's colour, at [k], stands inside [star], [clear] in from its edge.
  bool holds(Path star, Offset centre, double k) {
    bool inside(double x, double y) {
      final at = Offset(x, y) * k;
      final d = at.distance;
      return star.contains(centre + (d == 0 ? at : at + at / d * clear));
    }

    for (final l in _lines) {
      final size = l.painter.text!.style!.fontSize!;
      // The glyphs' box inside the line's: a line box leaves room over and under the caps.
      final insetY = size * .12, insetX = size * .02;
      final w = l.painter.width / 2 - insetX;
      final top = l.y - height / 2 + insetY;
      final bottom = l.y + l.painter.height - height / 2 - insetY;
      // Along its edges, not only at its corners: a star's valleys cut in between them ("DAYS!" ran into two).
      for (var i = 0; i <= 8; i++) {
        final x = -w + 2 * w * i / 8;
        if (!inside(x, top) || !inside(x, bottom)) return false;
      }
      for (final x in [-w, w]) {
        if (!inside(x, (top + bottom) / 2)) return false;
      }
    }
    return true;
  }

  double _fit(Path star, Offset centre) {
    var k = 1.0;
    for (var i = 0; i < 80 && !holds(star, centre, k); i++) {
      k *= .96;
    }
    return k;
  }

  /// Paints the fitted lines around [centre] on [canvas].
  void paint(Canvas canvas, Offset centre) {
    canvas.save();
    canvas.translate(centre.dx, centre.dy);
    canvas.scale(scale);
    for (final l in _lines) {
      l.painter.paint(canvas, Offset(-l.painter.width / 2, l.y - height / 2));
    }
    canvas.restore();
  }

  /// Releases the laid-out text painters.
  void dispose() {
    for (final l in _lines) {
      l.painter.dispose();
    }
  }
}

class _BurstPainter extends CustomPainter {
  _BurstPainter({
    required this.front,
    required this.back,
    required this.line,
    required this.rows,
    required this.tilt,
    required this.seed,
    required this.plate,
    required this.spikes,
    required this.stroke,
    required this.dir,
    this.inner = .72,
    this.pen = ComicPen.technical,
  });
  final ComicPen pen;
  final Color front, line;
  final Color? back;
  final List<(String, TextStyle, double)> rows;
  final double tilt, plate, stroke, inner;
  final int seed, spikes;
  final TextDirection dir;
  @override
  void paint(Canvas canvas, Size s) {
    final pts = comicBurstPoints(
      s.width - plate,
      s.height - plate,
      spikes: spikes,
      seed: seed,
      inner: inner,
    );
    final star = comicPolyPath(pts);
    final c = Offset((s.width - plate) / 2, (s.height - plate) / 2);
    canvas.save();
    canvas.translate(s.width / 2, s.height / 2);
    canvas.rotate(tilt * math.pi / 180);
    canvas.translate(-s.width / 2, -s.height / 2);
    final edge = comicStrokePaint(line, stroke)..strokeJoin = StrokeJoin.miter;
    if (back != null) {
      final behind = star.shift(Offset(plate, plate));
      canvas.drawPath(behind, comicFillPaint(back!));
      _ink(canvas, behind, edge);
    }
    canvas.drawPath(star, comicFillPaint(front));
    _ink(canvas, star, edge);
    final fit = ComicBurstFit(star, c, rows, dir, clear: stroke / 2 + 1.5);
    fit.paint(canvas, c);
    fit.dispose();
    canvas.restore();
  }

  void _ink(Canvas canvas, Path p, Paint edge) =>
      pen.kind == ComicPenKind.technical
      ? canvas.drawPath(p, edge)
      : pen.paintPath(canvas, p, line, stroke);

  @override
  bool shouldRepaint(_BurstPainter o) =>
      o.pen != pen ||
      o.front != front ||
      o.back != back ||
      o.line != line ||
      o.tilt != tilt ||
      o.seed != seed ||
      o.plate != plate ||
      o.stroke != stroke ||
      o.inner != inner ||
      o.spikes != spikes ||
      o.dir != dir ||
      !_sameRows(o.rows, rows);
  static bool _sameRows(
    List<(String, TextStyle, double)> a,
    List<(String, TextStyle, double)> b,
  ) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// A screen's one burst. `ComicScaffold` holds this: the first `ComicBurst` under it takes the place, and any other draws itself
/// as a flat stamp and says so in the log.
///
/// ```dart
/// ComicBurstLedger(child: ComicBurst(number: '12'))
/// ```
class ComicBurstLedger extends StatefulWidget {
  /// Creates a [ComicBurstLedger].
  const ComicBurstLedger({super.key, required this.child});

  /// Content placed inside this widget.
  final Widget child;
  @override
  State<ComicBurstLedger> createState() => _ComicBurstLedgerState();
}

class _ComicBurstLedgerState extends State<ComicBurstLedger> {
  final _Ledger _ledger = _Ledger();
  @override
  Widget build(BuildContext context) =>
      _LedgerScope(_ledger, child: widget.child);
}

class _LedgerScope extends InheritedWidget {
  const _LedgerScope(this.ledger, {required super.child});
  final _Ledger ledger;
  @override
  bool updateShouldNotify(_LedgerScope old) => old.ledger != ledger;
}

class _Ledger {
  Object? holder;
}

/// The one number a screen shouts: a jagged star with a hard back plate, a number in it, a word over and under. It fits any
/// number, scaling its text down whole, and it can't clip. One per screen: a second under the same `ComicScaffold` comes out as
/// a flat `ComicStamp`, with a line in the log. For small repeatable counts use `ComicPop`, and for a status `ComicStamp`.
///
/// ```dart
/// ComicBurst(number: '23', over: 'In', under: 'days!')
/// ```
class ComicBurst extends StatefulWidget {
  /// Creates a [ComicBurst].
  const ComicBurst({
    super.key,
    this.style,
    required this.number,
    this.over,
    this.under,
    this.large = false,
    this.width,
    this.height,
    this.wordSize,
    this.numberSize,
    this.tilt = -8,
    this.seed = 3,
    this.points = 14,
    this.spikiness = .28,
  });

  /// This burst's style, over [ComicComponentThemes.burstStyle]: fill (the burst), foreground (its text), side or edge (its contour).
  ///
  /// Reads only `fill`, `foreground`, `edge` and `side`.
  final ComicStyle? style;

  /// How many points the star has.
  final int points;

  /// How deep its jags cut, as a share of its radius: 0 a round stamp, .28 Comic's own, .6 a spiky shout.
  final double spikiness;

  /// The number printed in the figure.
  final String number;

  /// The text above the main figure.
  final String? over;

  /// The text below the main figure.
  final String? under;

  /// A splash's size: 142 by 122 on a phone, 262 by 216 on a desktop. Otherwise 146 by 124 and 214 by 184.
  final bool large;

  /// The allocated width in logical pixels.
  final double? width;

  /// The allocated height in logical pixels.
  final double? height;

  /// The supporting word size in logical pixels.
  final double? wordSize;

  /// The main numeral size in logical pixels.
  final double? numberSize;

  /// The drawing's rotation in degrees.
  final double tilt;

  /// Moves the jags. Same seed, same star.
  final int seed;
  @override
  State<ComicBurst> createState() => _ComicBurstState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(StringProperty('number', number))
      ..add(StringProperty('over', over, defaultValue: null))
      ..add(StringProperty('under', under, defaultValue: null))
      ..add(
        FlagProperty(
          'large',
          value: large,
          ifTrue: 'large',
          defaultValue: false,
        ),
      )
      ..add(DoubleProperty('width', width, defaultValue: null))
      ..add(DoubleProperty('height', height, defaultValue: null))
      ..add(DoubleProperty('wordSize', wordSize, defaultValue: null))
      ..add(DoubleProperty('numberSize', numberSize, defaultValue: null))
      ..add(IntProperty('points', points, defaultValue: 14))
      ..add(DoubleProperty('spikiness', spikiness, defaultValue: .28))
      ..add(DoubleProperty('tilt', tilt, defaultValue: -8))
      ..add(IntProperty('seed', seed, defaultValue: 3));
  }
}

class _ComicBurstState extends State<ComicBurst> {
  _Ledger? _ledger;

  void _claim() {
    final ledger = context
        .getInheritedWidgetOfExactType<_LedgerScope>()
        ?.ledger;
    if (!identical(ledger, _ledger) && _ledger?.holder == this) {
      _ledger!.holder = null;
    }
    _ledger = ledger;
    ledger?.holder ??= this;
  }

  bool get _flat => _ledger != null && _ledger!.holder != this;

  @override
  void dispose() {
    if (_ledger?.holder == this) _ledger!.holder = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _claim();
    final w = widget;
    final t = ComicTheme.of(context);
    final look = comicStyleOf([
      widget.style,
      t.components.burstStyle,
    ], const {});
    final c = t.colors;
    final words = [w.over, w.number, w.under].whereType<String>().join(' ');
    // One burst a screen: a second draws as a stamp.
    if (_flat) return ComicStamp(words);
    final bw =
        w.width ??
        (w.large ? (t.desk ? 262.0 : 142.0) : (t.desk ? 214.0 : 146.0));
    final bh =
        w.height ??
        (w.large ? (t.desk ? 216.0 : 122.0) : (t.desk ? 184.0 : 124.0));
    final ws =
        w.wordSize ??
        (w.large ? (t.desk ? 32.0 : 20.0) : (t.desk ? 20.0 : 16.0));
    final ns =
        w.numberSize ??
        (w.large ? (t.desk ? 110.0 : 58.0) : (t.desk ? 56.0 : 36.0));
    final word = t.type.letter(
      ws,
      lineHeight: .9,
      color: look.foregroundColor ?? c.onCaption,
      tracking: .04,
    );
    final figure = t.type.letter(
      ns,
      lineHeight: w.large ? .82 : .86,
      color: look.foregroundColor ?? c.onCaption,
      tracking: .04,
    );
    // A word in a right-to-left script stands in the text face: the lettering face's "!" sat over its last letter.
    TextStyle wordIn(String words) => comicRightToLeftScript(words)
        ? t.type.text(
            ws,
            1,
            weight: FontWeight.w800,
            color: look.foregroundColor ?? c.onCaption,
          )
        : word;
    final rows = <(String, TextStyle, double)>[
      if (w.over != null)
        (
          upperCaseFor(w.over!, Localizations.maybeLocaleOf(context)),
          wordIn(w.over!),
          1,
        ),
      (upperCaseFor(w.number, Localizations.maybeLocaleOf(context)), figure, 2),
      if (w.under != null)
        (
          upperCaseFor(w.under!, Localizations.maybeLocaleOf(context)),
          wordIn(w.under!),
          0,
        ),
    ];
    return comicOwnSize(
      width: bw,
      height: bh,
      child: Semantics(
        label: words,
        child: CustomPaint(
          painter: _BurstPainter(
            front: look.backgroundColor ?? c.caption,
            back: c.drama,
            line: look.side?.color ?? look.sideColor ?? c.outline,
            rows: rows,
            tilt: w.tilt,
            seed: w.seed,
            plate: 5,
            spikes: w.points,
            inner: 1 - w.spikiness,
            stroke: 3.4,
            dir: Directionality.of(context),
            pen: t.pen,
          ),
        ),
      ),
    );
  }
}

/// A small count that pops off its row: the leader of a poll, a score. Any number of them, since each is only a count. Any
/// number fits.
///
/// ```dart
/// ComicPop('4', width: 40, height: 34)
/// ```
class ComicPop extends StatelessWidget {
  /// Creates a [ComicPop].
  const ComicPop(
    this.number, {
    super.key,
    this.style,
    this.width = 48,
    this.height = 42,
    this.size = 24,
    this.seed = 7,
    this.tilt = 0,
    this.isCurrentUser = false,
    this.plate = false,
  });

  /// This pop's style, over [ComicComponentThemes.burstStyle]: fill (the burst), foreground (its text), side or edge (its contour).
  ///
  /// Reads only `fill`, `foreground`, `edge` and `side`.
  final ComicStyle? style;

  /// The number printed in the figure.
  final String number;

  /// The allocated width in logical pixels.
  final double width;

  /// The allocated height in logical pixels.
  final double height;

  /// The visual size in logical pixels.
  final double size;

  /// The drawing's rotation in degrees.
  final double tilt;

  /// The seed that keeps the drawing repeatable.
  final int seed;

  /// A hard drama plate behind it, for a figure that sums up a panel.
  final bool plate;

  /// It's yours: the act's fill.
  final bool isCurrentUser;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final look = comicStyleOf([style, t.components.burstStyle], const {});
    final c = t.colors;
    final letters =
        look.foregroundColor ?? (isCurrentUser ? c.onPrimary : c.onCaption);
    return comicOwnSize(
      width: width,
      height: height,
      child: Semantics(
        label: number,
        child: CustomPaint(
          painter: _BurstPainter(
            front:
                look.backgroundColor ?? (isCurrentUser ? c.primary : c.caption),
            back: plate ? c.drama : null,
            line: look.side?.color ?? look.sideColor ?? c.outline,
            rows: [
              (
                number,
                t.type.letter(
                  size,
                  lineHeight: 1,
                  color: letters,
                  tracking: .03,
                ),
                0,
              ),
            ],
            tilt: tilt,
            seed: seed,
            plate: plate ? 3 : 0,
            spikes: plate ? 11 : 10,
            stroke: plate ? 2.6 : 2.2,
            inner: .76,
            dir: Directionality.of(context),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(StringProperty('number', number))
      ..add(DoubleProperty('width', width, defaultValue: 48))
      ..add(DoubleProperty('height', height, defaultValue: 42))
      ..add(DoubleProperty('size', size, defaultValue: 24))
      ..add(DoubleProperty('tilt', tilt, defaultValue: 0))
      ..add(IntProperty('seed', seed, defaultValue: 7))
      ..add(
        FlagProperty(
          'plate',
          value: plate,
          ifTrue: 'plate',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'isCurrentUser',
          value: isCurrentUser,
          ifTrue: 'isCurrentUser',
          defaultValue: false,
        ),
      );
  }
}

/// A rubber stamp: a word or two on paper, tilted, in the lettering. For a status, not a count: Paid, Sold out, In the lead.
/// It hugs its word at its column's start.
///
/// ```dart
/// ComicStamp('Paid')
/// ```
class ComicStamp extends StatelessWidget {
  /// Creates a [ComicStamp].
  const ComicStamp(
    this.word, {
    super.key,
    this.style,
    this.tilt = -7,
    this.tight = false,
  });

  /// This stamp's style, over [ComicComponentThemes.burstStyle]: fill, shape, side or edge, foreground (its text).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding` and `textStyle`.
  final ComicStyle? style;

  /// The word printed by this label.
  final String word;

  /// The drawing's rotation in degrees.
  final double tilt;

  /// The size for a bar's end.
  final bool tight;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final look = comicStyleOf([style, t.components.burstStyle], const {});
    final c = t.colors;
    return Align(
      alignment: AlignmentDirectional.topStart,
      widthFactor: 1,
      heightFactor: 1,
      child: _Tilted(
        angle: tilt * math.pi / 180,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: look.backgroundColor ?? c.paper,
            shape: (comicShapeOr(look, t.shapes.small, t, RawCorner.small))
                .copyWith(
                  side:
                      look.side ??
                      BorderSide(
                        color: look.sideColor ?? c.outline,
                        width: tight ? 2 : 2.5,
                      ),
                ),
          ),
          child: Padding(
            padding:
                look.padding(Directionality.of(context)) ??
                (tight
                    ? const EdgeInsets.fromLTRB(
                        ComicSpace.close,
                        ComicSpace.tight,
                        ComicSpace.close,
                        ComicSpace.nib,
                      )
                    : const EdgeInsets.fromLTRB(
                        _soundRim + ComicSpace.close,
                        _soundRim + ComicSpace.nib,
                        _soundRim + ComicSpace.close,
                        _soundRim + ComicSpace.fine,
                      )),
            child: Text(
              upperCaseFor(word, Localizations.maybeLocaleOf(context)),
              semanticsLabel: word,
              style: t.type
                  .letter(
                    16,
                    lineHeight: 1,
                    color: look.foregroundColor ?? c.onPaper,
                    tracking: .08,
                  )
                  .merge(look.textStyle),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(StringProperty('word', word))
      ..add(DoubleProperty('tilt', tilt, defaultValue: -7))
      ..add(
        FlagProperty(
          'tight',
          value: tight,
          ifTrue: 'tight',
          defaultValue: false,
        ),
      );
  }
}

/// [child] laid out as it is, standing as wide and tall as it is once turned by [angle] about its centre: a tilted
/// stamp takes the space its corners reach, so it never pokes into the text around it.
class _Tilted extends SingleChildRenderObjectWidget {
  const _Tilted({required this.angle, required super.child});

  final double angle;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderTilted(angle);

  @override
  void updateRenderObject(BuildContext context, _RenderTilted renderObject) =>
      renderObject.angle = angle;
}

class _RenderTilted extends RenderProxyBox {
  _RenderTilted(this._angle);

  double _angle;
  set angle(double value) {
    if (value == _angle) return;
    _angle = value;
    markNeedsLayout();
  }

  Size _turned(Size s) {
    final cos = math.cos(_angle).abs(), sin = math.sin(_angle).abs();
    return Size(s.width * cos + s.height * sin, s.width * sin + s.height * cos);
  }

  Matrix4 get _transform {
    final c = child!.size;
    return Matrix4.translationValues(size.width / 2, size.height / 2, 0)
      ..multiply(Matrix4.rotationZ(_angle))
      ..multiply(Matrix4.translationValues(-c.width / 2, -c.height / 2, 0));
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final c = child;
    if (c == null) return constraints.smallest;
    return constraints.constrain(_turned(c.getDryLayout(constraints.loosen())));
  }

  @override
  double computeMinIntrinsicWidth(double height) => _intrinsic().width;

  @override
  double computeMaxIntrinsicWidth(double height) => _intrinsic().width;

  @override
  double computeMinIntrinsicHeight(double width) => _intrinsic().height;

  @override
  double computeMaxIntrinsicHeight(double width) => _intrinsic().height;

  Size _intrinsic() {
    final c = child;
    if (c == null) return Size.zero;
    final w = c.getMaxIntrinsicWidth(double.infinity);
    return _turned(Size(w, c.getMaxIntrinsicHeight(w)));
  }

  @override
  void performLayout() {
    final c = child;
    if (c == null) {
      size = constraints.smallest;
      return;
    }
    c.layout(constraints.loosen(), parentUsesSize: true);
    size = constraints.constrain(_turned(c.size));
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final c = child;
    if (c == null) return;
    layer = context.pushTransform(
      needsCompositing,
      offset,
      _transform,
      (context, offset) => context.paintChild(c, offset),
      oldLayer: layer is TransformLayer ? layer! as TransformLayer : null,
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final c = child;
    if (c == null) return false;
    return result.addWithPaintTransform(
      transform: _transform,
      position: position,
      hitTest: (result, position) => c.hitTest(result, position: position),
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) =>
      transform.multiply(_transform);
}

// A thought cloud round any widget: the widget laid out in [room], the cloud's ellipse 1.35 times its box and a margin,
// as the lettered thought takes it, the bubbles under it when [trail] is not 0.
class _ThoughtFit extends SingleChildRenderObjectWidget {
  const _ThoughtFit({
    required this.room,
    required this.paper,
    required this.outline,
    required this.trail,
    required this.rtl,
    required this.pen,
    required this.stroke,
    required super.child,
  });

  final double room;
  final Color paper, outline;
  final int trail;
  final bool rtl;
  final ComicPen pen;
  final double stroke;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderThoughtFit(
    room: room,
    paper: paper,
    outline: outline,
    trail: trail,
    rtl: rtl,
    pen: pen,
    stroke: stroke,
  );

  @override
  void updateRenderObject(BuildContext context, _RenderThoughtFit render) =>
      render
        ..room = room
        ..paper = paper
        ..outline = outline
        ..trail = trail
        ..rtl = rtl
        ..pen = pen
        ..stroke = stroke
        ..markNeedsLayout();
}

class _RenderThoughtFit extends RenderShiftedBox {
  _RenderThoughtFit({
    required this.room,
    required this.paper,
    required this.outline,
    required this.trail,
    required this.rtl,
    required this.pen,
    required this.stroke,
  }) : super(null);

  double room;
  Color paper, outline;
  int trail;
  bool rtl;
  ComicPen pen;
  double stroke;
  double _rx = 0, _ry = 0;

  double get _bump => 8.6 + stroke + 1;

  @override
  void performLayout() {
    final kid = child;
    var w = 0.0, h = 0.0;
    if (kid != null) {
      kid.layout(BoxConstraints(maxWidth: room), parentUsesSize: true);
      w = kid.size.width;
      h = kid.size.height;
    }
    _rx = w / 2 * 1.35 + 14;
    _ry = h / 2 * 1.35 + 12;
    final below = trail == 0 ? 0.0 : ComicSpace.room;
    size = constraints.constrain(
      Size(2 * (_rx + _bump), 2 * _ry + 2 * _bump + (trail == 0 ? 0 : 26)),
    );
    if (kid != null) {
      (kid.parentData! as BoxParentData).offset = Offset(
        (size.width - w) / 2,
        (size.height - below - h) / 2,
      );
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final canvas = context.canvas
      ..save()
      ..translate(offset.dx, offset.dy);
    _CloudPainter(
      paper,
      outline,
      _rx,
      _ry,
      trail,
      rtl,
      pen,
      stroke,
    ).paint(canvas, size);
    canvas.restore();
    super.paint(context, offset);
  }
}
