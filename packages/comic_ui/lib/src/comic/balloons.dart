// What people say and what numbers shout: balloons, thought clouds, bursts and stamps. Each shape is drawn from the words it
// holds, one path for body and tail, so a tail can't come away from a balloon whatever the words do.

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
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

/// The width of a balloon's outline.
const double _balloonRim = 2.5;

/// The width of the outline of a [ComicStamp].
const double _soundRim = 2.5;

/// Where the tail of a balloon is.
enum ComicTail {
  /// Below, near the start.
  bottomStart,

  /// Below, near the end.
  bottomEnd,

  /// At the start, toward somebody beside the balloon.
  side,

  /// Above.
  top,

  /// No tail.
  none,
}

/// How far a tail reaches out of its balloon.
const double _tailBelow = 19, _tailSide = 19;

/// The form of a balloon.
enum ComicBalloonForm {
  /// A rounded box, for speech.
  rounded,

  /// An oval, for speech as in most comics.
  oval,

  /// A cloud, for a thought.
  cloud,

  /// A jagged star, for a shout.
  jagged,
}

/// The space that [form] needs around the text, in addition to that of a
/// rounded box.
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
  Size? words,
) {
  final box = Rect.fromLTWH(0, 0, w, h).deflate(1.25);
  switch (form) {
    case ComicBalloonForm.rounded:
      return Path()..addRRect(
        RRect.fromRectAndRadius(box, Radius.circular(math.max(0, r - 1.25))),
      );
    case ComicBalloonForm.oval:
      final squareness = _squareness(words, box.width / 2, box.height / 2);
      if (squareness == 2) return Path()..addOval(box);
      return Path()..addPolygon([
        for (var i = 0; i < 120; i++)
          box.center +
              _onRound(
                box.width / 2,
                box.height / 2,
                math.pi * i / 60,
                squareness,
              ),
      ], true);
    case ComicBalloonForm.cloud:
      final puff = (math.min(w, h) * .18).clamp(5.0, 16.0);
      final rx = math.max(1.0, box.width / 2 - puff),
          ry = math.max(1.0, box.height / 2 - puff);
      final c = box.center;
      final squareness = _squareness(words, rx, ry);
      var cloud = Path();
      if (squareness == 2) {
        cloud.addOval(
          Rect.fromCenter(center: c, width: 2 * rx, height: 2 * ry),
        );
      } else {
        cloud.addPolygon([
          for (var i = 0; i < 120; i++)
            c + _onRound(rx, ry, math.pi * i / 60, squareness),
        ], true);
      }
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
              center: c + _onRound(rx, ry, a, squareness),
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
      final squareness = _squareness(words, rx - 1.2 * deep, ry - 1.2 * deep);
      return comicPolyPath([
        for (var i = 0; i < 2 * n; i++)
          () {
            final a = math.pi * (i + rand.range(-.15, .15)) / n;
            final d = i.isEven ? 0.0 : deep * rand.range(.8, 1.2);
            return c + _onRound(rx - d, ry - d, a, squareness);
          }(),
      ]);
  }
}

/// How square a round balloon must be so that a text of the size [words] fits
/// into it; 2 is an ellipse.
double _squareness(Size? words, double rx, double ry) {
  if (words == null) return 2;
  // Lettering stands clear of its lines' own top and foot.
  final x = words.width / 2 / rx, y = (words.height / 2 - 3) / ry;
  if (y <= 0) return 2;
  var n = 2.0;
  while (n < 12 && math.pow(x, n) + math.pow(y, n) > .94) {
    n += .1;
  }
  return n;
}

/// The point at [angle] on the outline of a round balloon.
Offset _onRound(double rx, double ry, double angle, double squareness) {
  final x = math.cos(angle), y = math.sin(angle);
  if (squareness == 2) return Offset(rx * x, ry * y);
  // Out along the angle until the edge: the points stay evenly set, where a power of each would crowd them in the
  // corners.
  final out = math
      .pow(
        math.pow(x.abs(), squareness) + math.pow(y.abs(), squareness),
        -1 / squareness,
      )
      .toDouble();
  return Offset(rx * x * out, ry * y * out);
}

/// The outline of a balloon with its tail.
///
/// [w] and [h] are the size without the tail. [at] is the tail's place along
/// its edge, from 0 to 1. [seed] changes the random edge of a cloud and a
/// shout. With the size of the text in [words], a round balloon gets squarer to
/// hold it.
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
  Size? words,
}) {
  final r = math.min(radius, math.min(w, h) / 2);
  final body = _balloonBody(w, h, r, form, seed, words);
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

/// The outline of a speech balloon, for the `shape` of a style or of a
/// [ShapeDecoration].
///
/// The tail is inside the box, so [dimensions] includes the space for it.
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
  /// A balloon with [form] and [tail].
  const ComicBalloonBorder({
    super.side,
    this.form = ComicBalloonForm.rounded,
    this.tail = ComicTail.bottomStart,
    this.tailAt,
    this.radius = 24,
    this.seed = 0,
  });

  /// The form.
  final ComicBalloonForm form;

  /// Where the tail is.
  final ComicTail tail;

  /// The tail's place along its edge, from 0 to 1; the usual one when null.
  final double? tailAt;

  /// The corner radius of [ComicBalloonForm.rounded].
  final double radius;

  /// Changes the random edge of a cloud and a shout.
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
    this.inset = EdgeInsets.zero,
  });
  final OutlinedBorder? shape;

  /// The space around the text.
  final EdgeInsets inset;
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
      // Round the middle, so the nearer of the two edges counts.
      words: Size(
        w - 2 * math.min(inset.left, inset.right),
        h - 2 * math.min(inset.top, inset.bottom),
      ),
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
      o.pen != pen ||
      o.inset != inset;
}

/// A speech balloon with a text in capital letters, and an optional name below
/// it.
///
/// It is as wide as its text, or as its column with [fill].
///
/// ```dart
/// ComicBalloon(Text('Bringing the first-aid kit.'), by: Text('Pat, 09:20'))
/// ```
class ComicBalloon extends StatelessWidget {
  /// A balloon with [words].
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

  /// The form. When null, that of a [ComicBalloonBorder] in its style, or else
  /// [ComicBalloonForm.rounded].
  final ComicBalloonForm? form;

  /// Its style, over [ComicComponentThemes.balloonStyle].
  ///
  /// Doesn't use `borderRadius`, `corners`, `minimumSize`, `maximumSize` and
  /// `fixedSize`.
  final ComicStyle? style;

  /// The text.
  final Widget? words;

  /// Who says it, in a small text below.
  final Widget? by;

  /// Where the tail is.
  final ComicTail tail;

  /// The tail's place along its edge, from 0 to 1; the usual one when null.
  final double? tailAt;

  /// Whether the tail counts in the balloon's size. Without it, the tail
  /// reaches over what is beside the balloon.
  final bool reserveTailSpace;

  /// Whether it is as wide as its column.
  final bool fill;

  /// Whether it is smaller.
  final bool small;

  /// Something below the text, such as stars.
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
    final room = (look.padding(Directionality.of(context)) ?? inset).resolve(
      Directionality.of(context),
    );
    final shape = AnimatedComicShape(
      shape: themed is ComicBalloonBorder ? null : themed,
      builder: (context, outline) => CustomPaint(
        painter: _BalloonPainter(
          look.backgroundColor ?? c.paper,
          rim.color,
          tail,
          // As round as the theme's scale lets a full corner be.
          math.min(
            small ? 20 : 24,
            t.shapeScheme.corners.fullMaxRadius ?? double.infinity,
          ),
          tailAt,
          rtl,
          reserveTailSpace,
          rim.width,
          1,
          shape: outline,
          form: form,
          pen: t.pen,
          inset: room,
        ),
        child: Padding(
          padding: room.add(outline?.dimensions ?? extra),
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

  /// The theme's pen, and the width of its lines.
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
        if (technical) {
          canvas
            ..drawCircle(o, r, ink..strokeWidth = stroke)
            ..drawCircle(o, r, comicFillPaint(fill));
          continue;
        }
        // The pen's swells are made for long lines: round so small a circle
        // they are blots. Its ring is heavier on one side instead, by less the
        // smaller it is.
        final swell = pen.kind == ComicPenKind.marker
            ? 0.0
            : .22 * stroke * r / 5.2;
        canvas
          ..drawCircle(o, r + stroke / 2, comicFillPaint(line))
          ..drawCircle(
            o + Offset(rtl ? .6 : -.6, -.8) * swell,
            r,
            comicFillPaint(fill),
          );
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

/// A thought: a cloud around a text, with three small bubbles.
///
/// ```dart
/// ComicThought(Text('Who has the tent?'))
/// ```
class ComicThought extends StatelessWidget {
  /// A thought with [words].
  const ComicThought(
    this.words, {
    super.key,
    this.trailEnd = false,
    this.trail = true,
    this.style,
  });

  /// The text.
  final Widget words;

  /// Whether the small bubbles are at the end, not at the start.
  final bool trailEnd;

  /// Whether it has the small bubbles.
  final bool trail;

  /// Its style, over [ComicComponentThemes.balloonStyle].
  ///
  /// Doesn't use `shape`, `borderRadius` and `corners`.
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
          final words0 = upperCaseFor(
            said,
            Localizations.maybeLocaleOf(context),
          );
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
                      capitals: true,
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

/// A line of a star's text, with its distance from the top.
class _Line {
  _Line(this.painter, this.y);
  final TextPainter painter;
  final double y;
}

/// The text of a star, made small enough to fit into it.
class ComicBurstFit {
  ComicBurstFit._(this._lines, this.height, this.scale, this.clear);
  final List<_Line> _lines;

  /// The height of the text before it is made smaller.
  final double height;

  /// The scale at which the text fits.
  final double scale;

  /// The least distance from the text to the edge of the star.
  final double clear;

  /// Fits [rows] into [star], which has its middle at [centre].
  ///
  /// A row is a text, its style and the space below it.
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

  /// Whether the text fits into [star] at the scale [k].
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

  /// Paints the text around [centre].
  void paint(Canvas canvas, Offset centre) {
    canvas.save();
    canvas.translate(centre.dx, centre.dy);
    canvas.scale(scale);
    for (final l in _lines) {
      l.painter.paint(canvas, Offset(-l.painter.width / 2, l.y - height / 2));
    }
    canvas.restore();
  }

  /// Frees the text's memory. Call it when the text isn't needed any more.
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

/// Lets only one [ComicBurst] below it be a star; the others show as a
/// [ComicStamp].
///
/// A `ComicScaffold` contains one.
///
/// ```dart
/// ComicBurstLedger(child: ComicBurst(number: '12'))
/// ```
class ComicBurstLedger extends StatefulWidget {
  /// Creates a [ComicBurstLedger].
  const ComicBurstLedger({super.key, required this.child});

  /// The content.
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

/// The [ComicBurst] that is a star, and those that wait to be it.
class _Ledger {
  _ComicBurstState? holder;
  final List<_ComicBurstState> _waiting = [];

  void claim(_ComicBurstState burst) {
    holder ??= burst;
    if (holder == burst) {
      _waiting.remove(burst);
    } else if (!_waiting.contains(burst)) {
      _waiting.add(burst);
    }
  }

  void leave(_ComicBurstState burst) {
    _waiting.remove(burst);
    if (holder != burst) return;
    holder = null;
    if (_waiting.isEmpty) return;
    // The tree is being built: a burst that has drawn its stamp already draws itself again in the next frame, unless
    // another has taken the place in this one.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (holder == null) _waiting.firstOrNull?._redraw();
    });
  }
}

/// A large star with a number, for the one thing on a page that should be seen
/// first.
///
/// The text gets smaller until it fits. A `ComicScaffold` shows only one star;
/// a second one is a [ComicStamp]. For small numbers use a [ComicPop].
///
/// ```dart
/// ComicBurst(number: '23', over: 'In', under: 'days!')
/// ```
class ComicBurst extends StatefulWidget {
  /// A star with [number].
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

  /// Its style, over [ComicComponentThemes.burstStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `sideColor` and `side`.
  final ComicStyle? style;

  /// The number of points.
  final int points;

  /// How deep the gaps between the points are, as a share of the radius. 0
  /// makes it round.
  final double spikiness;

  /// The number, or another very short text.
  final String number;

  /// A text above the number.
  final String? over;

  /// A text below the number.
  final String? under;

  /// Whether the text is larger, for the top of a page. The star itself is
  /// larger only on a desktop.
  final bool large;

  /// The width; when null, it depends on [large] and the window.
  final double? width;

  /// The height; when null, it depends on [large] and the window.
  final double? height;

  /// The text size of [over] and [under], in logical pixels.
  final double? wordSize;

  /// The text size of the number, in logical pixels.
  final double? numberSize;

  /// How far it is turned, in degrees.
  final double tilt;

  /// Changes the random shape. The same seed gives the same star.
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
    if (!identical(ledger, _ledger)) _ledger?.leave(this);
    _ledger = ledger?..claim(this);
  }

  void _redraw() => setState(() {});

  bool get _flat => _ledger != null && _ledger!.holder != this;

  // The place is free as soon as this leaves the tree, not when it is disposed at the frame's end: a page that builds
  // another layout for another width builds its new burst in between.
  @override
  void deactivate() {
    _ledger?.leave(this);
    _ledger = null;
    super.deactivate();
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

/// A small star with a number, such as for the first place of a list. A page
/// can have several.
///
/// ```dart
/// ComicPop('4', width: 40, height: 34)
/// ```
class ComicPop extends StatelessWidget {
  /// A star with [number].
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

  /// Its style, over [ComicComponentThemes.burstStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `sideColor` and `side`.
  final ComicStyle? style;

  /// The number.
  final String number;

  /// The width, in logical pixels.
  final double width;

  /// The height, in logical pixels.
  final double height;

  /// The text size, in logical pixels.
  final double size;

  /// How far it is turned, in degrees.
  final double tilt;

  /// Changes the random shape. The same seed gives the same star.
  final int seed;

  /// Whether it has a solid shadow, for the most important number of a panel.
  final bool plate;

  /// Whether it belongs to the current user, which gives it the accent colour.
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

/// One or two words in a box that is slightly turned, for a status such as
/// "Paid" or "Sold out".
///
/// ```dart
/// ComicStamp('Paid')
/// ```
class ComicStamp extends StatelessWidget {
  /// A stamp with [word].
  const ComicStamp(
    this.word, {
    super.key,
    this.style,
    this.tilt = -7,
    this.tight = false,
  });

  /// Its style, over [ComicComponentThemes.burstStyle].
  ///
  /// Doesn't use `minimumSize`, `maximumSize` and `fixedSize`.
  final ComicStyle? style;

  /// The text.
  final String word;

  /// How far it is turned, in degrees.
  final double tilt;

  /// Whether it is smaller, for the end of a bar.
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

/// Turns [child] by [angle], and takes the space that it then needs.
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
