/// Sketch's pencil: the drawn line every part stands on. A line goes round a
/// regular shape (a box, a rounded box, a circle or a pill): it wobbles by
/// at most 4% of the shape's short side (2.4 px at most) and runs a few
/// pixels past square corners. A second pass of the line marks emphasis;
/// hatching fills small patches. Every line is drawn from a seed, so the
/// same part draws the same line every frame, and its wobble is set by
/// where it is along the shape, not by the shape's size: a part that grows
/// or shrinks keeps its line, which moves with it.
library;

import 'dart:math' as math;
import 'dart:ui' as ui show ImageFilter;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'effects.dart';
import 'theme.dart';

/// The seed a part's lines are drawn from: FNV-1a over [key]'s words, so
/// a key with the same words draws the same line on every platform.
///
/// ```dart
/// final seed = sketchSeed('Save');
/// ```
int sketchSeed(Object? key) {
  var h = 0x811C9DC5;
  for (final unit in '$key'.codeUnits) {
    h ^= unit;
    // h * 16777619, kept to 32 bits without leaving a double's integers.
    h = (h * 403 + ((h & 0xFF) << 24)) & 0xFFFFFFFF;
  }
  return h;
}

/// A seeded stream of numbers in [0, 1) (xorshift): the pencil's hand.
class SketchRandom {
  /// A stream from [seed].
  SketchRandom(int seed)
    : _s = (seed & 0xFFFFFFFF) == 0 ? 7 : seed & 0xFFFFFFFF;

  int _s;

  /// The next number, 0 to 1.
  double next() {
    var s = _s;
    s ^= (s << 13) & 0xFFFFFFFF;
    s ^= s >> 17;
    s ^= (s << 5) & 0xFFFFFFFF;
    _s = s;
    return (s % 1000003) / 1000003;
  }
}

/// The pencil's strokes as paths, each from a seed.
abstract final class SketchPencil {
  /// One stroke from [a] to [b] onto [path]: a cubic bowed across its
  /// length by up to [wobble] (less on a short stroke), run past each end
  /// by up to [overshoot].
  static void stroke(
    Path path,
    SketchRandom r,
    Offset a,
    Offset b,
    double wobble,
    double overshoot, {
    Path? through,
    bool opens = false,
  }) {
    final d = b - a;
    final length = d.distance == 0 ? 1.0 : d.distance;
    final u = d / length;
    final n = Offset(-u.dy, u.dx);
    final amp = math.min(wobble, 0.25 + length * 0.012);
    final o1 = (r.next() * 1.2 - 0.2) * overshoot;
    final o2 = (r.next() * 1.2 - 0.2) * overshoot;
    final s = a - u * o1;
    final e = b + u * o2;
    final a1 = (r.next() - 0.5) * 2 * amp;
    final a2 = (r.next() - 0.5) * 2 * amp;
    final c1 = a + d * 0.33 + n * a1;
    final c2 = a + d * 0.67 + n * a2;
    path
      ..moveTo(s.dx, s.dy)
      ..cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, e.dx, e.dy);
    // The same bow from a to b without the run past them: the edge a fill
    // follows.
    if (through != null) {
      opens ? through.moveTo(a.dx, a.dy) : through.lineTo(a.dx, a.dy);
      through.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, b.dx, b.dy);
    }
  }

  /// A box drawn as four strokes, each running past its corners: the
  /// line round a square-cornered part. A [fill] path given gets the closed
  /// edge the strokes bow along, for the paper inside to follow.
  static Path box(
    int seed,
    Rect rect, {
    required double wobble,
    required double overshoot,
    Path? fill,
  }) {
    final r = SketchRandom(seed);
    double j() => (r.next() - 0.5) * wobble * 0.6;
    final p = Path();
    final l = rect.left;
    final t = rect.top;
    final rt = rect.right;
    final b = rect.bottom;
    stroke(
      p,
      r,
      Offset(l + j(), t + j()),
      Offset(rt + j(), t + j()),
      wobble,
      overshoot,
      through: fill,
      opens: true,
    );
    stroke(
      p,
      r,
      Offset(rt + j(), t + j()),
      Offset(rt + j(), b + j()),
      wobble,
      overshoot,
      through: fill,
    );
    stroke(
      p,
      r,
      Offset(rt + j(), b + j()),
      Offset(l + j(), b + j()),
      wobble,
      overshoot,
      through: fill,
    );
    stroke(
      p,
      r,
      Offset(l + j(), b + j()),
      Offset(l + j(), t + j()),
      wobble,
      overshoot,
      through: fill,
    );
    fill?.close();
    return p;
  }

  /// A loop round [shape] (a rounded box): one smooth line of 28 points,
  /// each moved in or out by at most half of [wobble] on a whole number of
  /// waves (so the line closes without a kink), its end running [over] of
  /// the way round again past its start. A [fill] path given gets the
  /// closed line through the same points, for the paper inside to follow.
  static Path loop(
    int seed,
    RRect shape, {
    required double wobble,
    double over = 0.12,
    Path? fill,
  }) {
    final r = SketchRandom(seed);
    const n = 28;
    final points = _perimeter(shape, n);
    final c = shape.center;
    final phase = r.next() * 2 * math.pi;
    final waves = 2 + (r.next() * 2).floor();
    for (var i = 0; i < n; i++) {
      final d = points[i] - c;
      final length = d.distance == 0 ? 1.0 : d.distance;
      final o =
          math.sin(i / n * 2 * math.pi * waves + phase) * wobble * 0.35 +
          (r.next() - 0.5) * wobble * 0.3;
      points[i] = points[i] + d / length * o;
    }
    if (fill != null) fill.addPath(_smoothClosed(points), Offset.zero);
    final k = (r.next() * n).floor();
    final turned = [...points.sublist(k), ...points.sublist(0, k)];
    final extra = over <= 0
        ? 0
        : math.max(1, (n * over * (wobble < 1.2 ? 0.5 : 1)).round());
    for (var i = 0; i < extra; i++) {
      turned.add(
        turned[i] +
            Offset(
              (r.next() - 0.5) * wobble * 0.7,
              (r.next() - 0.5) * wobble * 0.7,
            ),
      );
    }
    return _smooth(turned);
  }

  /// A round line on [shape] (a circle or a pill) whose middle runs on the
  /// shape itself, so a circle stays a circle and a pill's ends stay
  /// concentric: the pencil shows in its weight, [width] swelling and
  /// thinning by up to [swell] of itself round the turn, never in a kink.
  /// A path to fill.
  static Path ring(
    int seed,
    RRect shape, {
    required double width,
    double swell = 0.3,
  }) {
    final metrics = (Path()..addRRect(shape)).computeMetrics().toList();
    if (metrics.isEmpty) return Path();
    final r = SketchRandom(seed);
    final metric = metrics.first;
    final length = metric.length;
    final n = math.max(48, (length / 0.8).ceil());
    final phase = r.next() * 2 * math.pi;
    final phase2 = r.next() * 2 * math.pi;
    final outer = <Offset>[];
    final inner = <Offset>[];
    for (var i = 0; i < n; i++) {
      final at = metric.getTangentForOffset(length * i / n)!;
      final u = i / n * 2 * math.pi;
      final w =
          width *
          (1 +
              swell *
                  (0.65 * math.sin(u + phase) +
                      0.35 * math.sin(2 * u + phase2)));
      final normal = Offset(-at.vector.dy, at.vector.dx) * (w / 2);
      outer.add(at.position + normal);
      inner.add(at.position - normal);
    }
    return Path()
      ..fillType = PathFillType.evenOdd
      ..addPolygon(outer, true)
      ..addPolygon(inner, true);
  }

  /// Hatching over [rect]: strokes at 45 degrees [gap] apart, each with a
  /// little wobble of its own. Clip it to the patch it fills.
  static Path hatch(
    int seed,
    Rect rect, {
    double gap = 3.6,
    double wobble = 0.5,
  }) {
    final r = SketchRandom(seed);
    final p = Path();
    final h = rect.height;
    for (var t = -h; t < rect.width; t += gap) {
      stroke(
        p,
        r,
        Offset(rect.left + t + (r.next() - 0.5), rect.bottom),
        Offset(rect.left + t + h + (r.next() - 0.5), rect.top),
        wobble,
        0.4,
      );
    }
    return p;
  }

  /// A scribbled zigzag filling [band] from its start in [direction]: the
  /// focus mark under a part's words.
  static Path zigzag(
    int seed,
    Rect band,
    TextDirection direction, {
    double pitch = 7,
  }) {
    final r = SketchRandom(seed);
    final p = Path();
    final count = math.max(2, (band.width / (pitch / 2)).round());
    for (var i = 0; i <= count; i++) {
      final end = i == 0 || i == count;
      final x = band.width * i / count + (end ? 0 : (r.next() - 0.5) * 1.2);
      final y = (i.isEven ? band.bottom : band.top) + (r.next() - 0.5) * 0.8;
      final at = Offset(
        direction == TextDirection.rtl ? band.right - x : band.left + x,
        y,
      );
      i == 0 ? p.moveTo(at.dx, at.dy) : p.lineTo(at.dx, at.dy);
    }
    return p;
  }

  /// The first [t] of [path]'s length, 0 to 1: a stroke being drawn.
  static Path drawn(Path path, double t) {
    if (t >= 1) return path;
    final out = Path();
    if (t <= 0) return out;
    final metrics = path.computeMetrics().toList();
    var left = metrics.fold<double>(0, (sum, m) => sum + m.length) * t;
    for (final m in metrics) {
      if (left <= 0) break;
      final take = math.min(m.length, left);
      out.addPath(m.extractPath(0, take), Offset.zero);
      left -= take;
    }
    return out;
  }

  // n points evenly along [s]'s outline, from the top edge's start.
  static List<Offset> _perimeter(RRect s, int n) {
    final w = s.width;
    final h = s.height;
    double cap(double v) => math.max(0, math.min(v, math.min(w, h) / 2));
    final tl = cap(s.tlRadiusX);
    final tr = cap(s.trRadiusX);
    final br = cap(s.brRadiusX);
    final bl = cap(s.blRadiusX);
    // Each part of the outline: a line (from, to) or a quarter arc
    // (centre, radius, start angle).
    final parts = <(double, Offset Function(double))>[];
    void line(Offset a, Offset b) {
      final l = (b - a).distance;
      parts.add((l, (d) => l == 0 ? a : a + (b - a) * (d / l)));
    }

    void arc(Offset c, double radius, double start) {
      final l = math.pi * radius / 2;
      parts.add((
        l,
        (d) {
          final a = start + (radius == 0 ? 0 : d / radius);
          return c + Offset(math.cos(a), math.sin(a)) * radius;
        },
      ));
    }

    line(Offset(s.left + tl, s.top), Offset(s.right - tr, s.top));
    arc(Offset(s.right - tr, s.top + tr), tr, -math.pi / 2);
    line(Offset(s.right, s.top + tr), Offset(s.right, s.bottom - br));
    arc(Offset(s.right - br, s.bottom - br), br, 0);
    line(Offset(s.right - br, s.bottom), Offset(s.left + bl, s.bottom));
    arc(Offset(s.left + bl, s.bottom - bl), bl, math.pi / 2);
    line(Offset(s.left, s.bottom - bl), Offset(s.left, s.top + tl));
    arc(Offset(s.left + tl, s.top + tl), tl, math.pi);
    final total = parts.fold<double>(0, (sum, p) => sum + p.$1);
    return [
      for (var i = 0; i < n; i++)
        () {
          var d = total * i / n;
          for (final (i, (l, at)) in parts.indexed) {
            if (d <= l || i == parts.length - 1) return at(math.min(d, l));
            d -= l;
          }
          return s.center;
        }(),
    ];
  }

  // A smooth closed line through [p] (Catmull-Rom as cubics).
  static Path _smoothClosed(List<Offset> p) {
    final n = p.length;
    final path = Path()..moveTo(p[0].dx, p[0].dy);
    for (var i = 0; i < n; i++) {
      final p0 = p[(i - 1 + n) % n];
      final p1 = p[i];
      final p2 = p[(i + 1) % n];
      final p3 = p[(i + 2) % n];
      final c1 = p1 + (p2 - p0) / 6;
      final c2 = p2 - (p3 - p1) / 6;
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
    }
    return path..close();
  }

  // A smooth open line through [p] (Catmull-Rom as cubics).
  static Path _smooth(List<Offset> p) {
    final path = Path()..moveTo(p[0].dx, p[0].dy);
    for (var i = 0; i < p.length - 1; i++) {
      final p0 = p[math.max(0, i - 1)];
      final p1 = p[i];
      final p2 = p[i + 1];
      final p3 = p[math.min(p.length - 1, i + 2)];
      final c1 = p1 + (p2 - p0) / 6;
      final c2 = p2 - (p3 - p1) / 6;
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
    }
    return path;
  }
}

/// What the pencil draws for one part: the paper inside ([fill], a regular
/// shape, with a [wash] over it under a pointer or a finger), [hatch]ing
/// (over the whole shape, or a band [hatchBand] wide at its inline start),
/// a lighter [focus] hatch inside the line on the other diagonal (the
/// keyboard's focus on a small control), the line in [edge], and a second
/// pass of it, [emphasis] 0 to 1. A [round] shape's line runs on a true
/// circle or pill, its weight varying instead.
///
/// ```dart
/// const SketchInk(fill: Color(0xFFFCFBF7), edge: Color(0xFF625E56))
/// ```
@immutable
class SketchInk {
  /// A part's ink.
  const SketchInk({
    this.fill,
    this.edge,
    this.stroke = 1.5,
    this.emphasis = 0,
    this.wash,
    this.hatch,
    this.hatchBand,
    this.focus,
    this.round = false,
    this.radii = BorderRadiusDirectional.zero,
    this.wobbleScale = 1,
  });

  /// The paper inside the line.
  final Color? fill;

  /// The line's colour; null draws no line.
  final Color? edge;

  /// The line's width.
  final double stroke;

  /// How much of the second pass shows, 0 to 1.
  final double emphasis;

  /// A wash over the fill: a pointer's, a finger's.
  final Color? wash;

  /// The hatching's colour; null hatches nothing.
  final Color? hatch;

  /// The width of the hatched band at the inline start; null hatches the
  /// whole shape.
  final double? hatchBand;

  /// The focus hatch's colour, sparse strokes on the falling diagonal inside
  /// the line, under the part's own mark (a tick, a dot); null draws none.
  final Color? focus;

  /// Whether the shape is a circle or a pill: its line runs on the shape,
  /// varying in weight.
  final bool round;

  /// The corners' radii for a square-cornered part; any above 0 draws the
  /// line as a loop round the rounded box.
  final BorderRadiusGeometry radii;

  /// The wobble's share of the look's most, for a big frame (1.1 for a
  /// card or a dialog); still at most 4% of its short side.
  final double wobbleScale;

  /// Between [a] and [b] at [t].
  static SketchInk lerp(SketchInk a, SketchInk b, double t) {
    if (identical(a, b) || t >= 1) return b;
    if (t <= 0) return a;
    Color? c(Color? x, Color? y) => x == null && y == null
        ? null
        : Color.lerp(
            x ?? y!.withValues(alpha: 0),
            y ?? x!.withValues(alpha: 0),
            t,
          );
    return SketchInk(
      fill: c(a.fill, b.fill),
      edge: c(a.edge, b.edge),
      stroke: a.stroke + (b.stroke - a.stroke) * t,
      emphasis: a.emphasis + (b.emphasis - a.emphasis) * t,
      wash: c(a.wash, b.wash),
      hatch: c(a.hatch, b.hatch),
      hatchBand: t < 0.5 ? a.hatchBand : b.hatchBand,
      focus: c(a.focus, b.focus),
      round: t < 0.5 ? a.round : b.round,
      radii: BorderRadiusGeometry.lerp(a.radii, b.radii, t) ?? b.radii,
      wobbleScale: a.wobbleScale + (b.wobbleScale - a.wobbleScale) * t,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SketchInk &&
      other.fill == fill &&
      other.edge == edge &&
      other.stroke == stroke &&
      other.emphasis == emphasis &&
      other.wash == wash &&
      other.hatch == hatch &&
      other.hatchBand == hatchBand &&
      other.focus == focus &&
      other.round == round &&
      other.radii == radii &&
      other.wobbleScale == wobbleScale;

  @override
  int get hashCode => Object.hash(
    fill,
    edge,
    stroke,
    emphasis,
    wash,
    hatch,
    hatchBand,
    focus,
    round,
    radii,
    wobbleScale,
  );
}

/// Paints a [SketchInk] round its box, from [seed], with [effects].
class SketchInkPainter extends CustomPainter {
  /// A painter for [ink].
  const SketchInkPainter({
    required this.ink,
    required this.seed,
    required this.textDirection,
    this.effects = SketchEffects.full,
  });

  /// What to draw.
  final SketchInk ink;

  /// The seed its lines are drawn from.
  final int seed;

  /// Where the inline start is, for a hatched band and directional radii.
  final TextDirection textDirection;

  /// The layers drawn, and how much.
  final SketchEffects effects;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final roughness = effects.line;
    final past = effects.past;
    final rect = Offset.zero & size;
    final short = size.shortestSide;
    final wobble =
        math.min(
          SketchMetrics.maxWobble * ink.wobbleScale,
          SketchMetrics.wobbleShare * short,
        ) *
        roughness;
    final over = SketchMetrics.overshootFor(size, past);
    final radii = ink.round
        ? BorderRadius.circular(short / 2)
        : ink.radii.resolve(textDirection);
    final rrect = radii.toRRect(rect);
    final looped = ink.round || radii != BorderRadius.zero;
    // A steadier line moves inside its box, up to half its weight, so a
    // straight edge lands on whole pixels as a fine pen's does (a line
    // centred on the box's edge straddles two rows of half-tone); the drawn
    // hand's line straddles the edge.
    final steady = ((1 - roughness) / (1 - SketchEffects.leastWobble)).clamp(
      0.0,
      1.0,
    );
    final inset = ink.stroke / 2 * steady;
    final lineRect = rect.deflate(inset);
    final lineRRect = rrect.deflate(inset);
    final edge = ink.edge;
    final lined = edge != null && edge.a > 0;
    // The line, and the closed edge it bows along: the paper and the wash
    // follow it, so nothing shows between them (a dialog over the dim).
    final outline = lined && !ink.round ? Path() : null;
    final line = !lined || ink.round
        ? null
        : looped
        ? SketchPencil.loop(
            seed,
            lineRRect,
            wobble: wobble,
            over: 0.12 * past,
            fill: outline,
          )
        : SketchPencil.box(
            seed,
            lineRect,
            wobble: wobble,
            overshoot: over,
            fill: outline,
          );
    void paper(Color color) => outline == null
        ? canvas.drawRRect(rrect, Paint()..color = color)
        : canvas.drawPath(outline, Paint()..color = color);
    final fill = ink.fill;
    if (fill != null && fill.a > 0) paper(fill);
    final wash = ink.wash;
    if (wash != null && wash.a > 0) paper(wash);
    final hatch = ink.hatch;
    if (hatch != null && hatch.a > 0) {
      final band = ink.hatchBand;
      canvas.save();
      canvas.clipRRect(rrect);
      if (band != null) {
        final start = textDirection == TextDirection.rtl
            ? Rect.fromLTWH(size.width - band, 0, band, size.height)
            : Rect.fromLTWH(0, 0, band, size.height);
        canvas.clipRect(start);
      }
      if (effects.hatch == SketchHatch.flat) {
        // A band is a tag's mark: flat, it is the ink itself, as a progress
        // bar's value is; a whole shape takes a tint.
        canvas.drawRect(
          rect.inflate(2),
          Paint()
            ..color = band == null
                ? hatch.withValues(alpha: hatch.a * flatShare)
                : hatch,
        );
      } else {
        final gap = band == null ? 3.6 : 3.2;
        canvas.drawPath(
          SketchPencil.hatch(
            seed ^ 0x5bd1e995,
            band == null ? rect : rect.inflate(2),
            gap: effects.hatch == SketchHatch.sparse ? gap * 2 : gap,
            wobble: 0.45,
          ),
          Paint()
            ..color = hatch
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.1
            ..strokeCap = StrokeCap.round,
        );
      }
      canvas.restore();
      if (band != null && ink.edge != null) {
        final x = textDirection == TextDirection.rtl
            ? size.width - band - 0.5
            : band + 0.5;
        final p = Path();
        SketchPencil.stroke(
          p,
          SketchRandom(seed ^ 0x27d4eb2d),
          Offset(x, 1),
          Offset(x, size.height - 1),
          0.6 * roughness,
          0.3 * past,
        );
        canvas.drawPath(
          p,
          Paint()
            ..color = ink.edge!
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1,
        );
      }
    }
    final focus = ink.focus;
    if (focus != null && focus.a > 0) {
      final inside = rrect.deflate(ink.stroke / 2 + 1.4);
      if (!inside.isEmpty) {
        canvas.save();
        canvas.clipRRect(inside);
        if (effects.hatch == SketchHatch.flat) {
          canvas.drawRect(
            rect,
            Paint()..color = focus.withValues(alpha: focus.a * flatFocusShare),
          );
        } else {
          // The falling diagonal: the status hatch's mirror.
          canvas.translate(size.width, 0);
          canvas.scale(-1, 1);
          canvas.drawPath(
            SketchPencil.hatch(
              seed ^ 0x1b873593,
              rect,
              gap: effects.hatch == SketchHatch.sparse ? 9.2 : 4.6,
              wobble: 0.3,
            ),
            Paint()
              ..color = focus
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1
              ..strokeCap = StrokeCap.round,
          );
        }
        canvas.restore();
      }
    }
    if (!lined) return;
    final emphasis = ink.emphasis.clamp(0.0, 1.0);
    final pass = effects.secondPass;
    // With no second pass the one line is drawn heavier for emphasis.
    final weight =
        ink.stroke *
        (pass == SketchSecondPass.off ? 1 + heavierShare * emphasis : 1);
    final apart = pass == SketchSecondPass.close ? 0.5 : 1.1;
    if (ink.round) {
      final swell = 0.3 * roughness;
      canvas.drawPath(
        SketchPencil.ring(seed, rrect, width: weight, swell: swell),
        Paint()..color = edge,
      );
      if (emphasis > 0 && pass != SketchSecondPass.off) {
        canvas.drawPath(
          SketchPencil.ring(
            (seed * 31 + 0x9E3779B9) & 0xFFFFFFFF,
            rrect.inflate(apart),
            width: ink.stroke * 0.8,
            swell: swell,
          ),
          Paint()
            ..color = edge.withValues(
              alpha: edge.a * 0.8 * ink.emphasis.clamp(0.0, 1.0),
            ),
        );
      }
      return;
    }
    final pen = Paint()
      ..color = edge
      ..style = PaintingStyle.stroke
      ..strokeWidth = weight
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(line!, pen);
    if (emphasis > 0 && pass != SketchSecondPass.off) {
      final second = (seed * 31 + 0x9E3779B9) & 0xFFFFFFFF;
      canvas.drawPath(
        looped
            ? SketchPencil.loop(
                second,
                lineRRect.inflate(apart),
                wobble: wobble,
                over: 0.05 * past,
              )
            : SketchPencil.box(
                second,
                lineRect.inflate(pass == SketchSecondPass.close ? 0.6 : 1.2),
                wobble: wobble * 1.2,
                overshoot: over,
              ),
        pen
          ..strokeWidth = ink.stroke * 0.8
          ..color = edge.withValues(
            alpha: edge.a * 0.8 * ink.emphasis.clamp(0.0, 1.0),
          ),
      );
    }
  }

  /// A flat hatch's tint: the hatch's ink at half its strength.
  static const double flatShare = 0.5;

  /// A flat focus hatch's tint inside a small control.
  static const double flatFocusShare = 0.3;

  /// How much heavier the one line runs for full emphasis when there is no
  /// second pass.
  static const double heavierShare = 0.6;

  @override
  bool shouldRepaint(SketchInkPainter old) =>
      old.ink != ink ||
      old.seed != seed ||
      old.textDirection != textDirection ||
      old.effects != effects;
}

int _nextSeed = 0x2453;

/// A part's frame: [child] inside a pencil line drawn as [ink] says. A new
/// [ink] (a press, a hover, a choice) moves on a calm spring; at once under
/// Reduce Motion, and at once when the theme moved with it (a new palette,
/// day to night), so the part keeps the page's timing. Without a [seed]
/// each frame takes its own, kept while it stands.
///
/// ```dart
/// SketchFrame(ink: SketchInk(fill: colors.surface, edge: colors.pencil), child: Padding(padding: const EdgeInsets.all(16), child: content))
/// ```
class SketchFrame extends StatefulWidget {
  /// A frame drawn round [child].
  const SketchFrame({
    super.key,
    required this.ink,
    this.child,
    this.seed,
    this.spring,
  });

  /// What to draw.
  final SketchInk ink;

  /// What stands inside.
  final Widget? child;

  /// The seed its lines are drawn from; its own when null.
  final int? seed;

  /// The spring a change of [ink] runs on; [SketchMotion.state] when null.
  final ({double dampingRatio, double stiffness})? spring;

  @override
  State<SketchFrame> createState() => _SketchFrameState();
}

class _SketchFrameState extends State<SketchFrame>
    with SingleTickerProviderStateMixin {
  late final int _ownSeed = (_nextSeed =
      (_nextSeed * 1103515245 + 12345) & 0x7FFFFFFF);
  late final AnimationController _t = AnimationController(
    vsync: this,
    value: 1,
  );
  late SketchInk _from = widget.ink;
  late SketchInk _to = widget.ink;
  // The theme the ink was last drawn in: a new ink that comes with a new
  // theme follows the theme's own move, frame by frame, with no spring of
  // its own behind it.
  SketchThemeData? _theme;

  @override
  void didUpdateWidget(SketchFrame old) {
    super.didUpdateWidget(old);
    if (widget.ink == _to) return;
    _from = SketchInk.lerp(_from, _to, _t.value);
    _to = widget.ink;
    final theme = SketchTheme.of(context);
    final themed =
        _theme != null && !identical(theme, _theme) && theme != _theme;
    if (themed || rawReduceMotionOf(context)) {
      _t
        ..stop()
        ..value = 1;
      _from = _to;
      return;
    }
    final s = widget.spring ?? SketchMotion.state;
    _t
      ..value = 0
      ..springTo(
        1,
        rawSpring(dampingRatio: s.dampingRatio, stiffness: s.stiffness),
      );
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    _theme = theme;
    final direction = Directionality.of(context);
    final seed = widget.seed ?? _ownSeed;
    return AnimatedBuilder(
      animation: _t,
      child: widget.child,
      builder: (context, child) => CustomPaint(
        painter: SketchInkPainter(
          ink: _t.value >= 1 ? _to : SketchInk.lerp(_from, _to, _t.value),
          seed: seed,
          textDirection: direction,
          effects: theme.effects,
        ),
        child: child,
      ),
    );
  }
}

/// A line drawn along one side of a box: a bar's foot, a side column's
/// end, a section's underline. Its wobble is the look's, at most 4% of the
/// line's length.
///
/// ```dart
/// SketchRule(color: colors.pencil, side: AxisDirection.down)
/// ```
class SketchRule extends StatelessWidget {
  /// A drawn line along [side] of [child]'s box.
  const SketchRule({
    super.key,
    required this.color,
    this.side = AxisDirection.down,
    this.width = 1.2,
    this.seed,
    this.child,
  });

  /// The line's colour.
  final Color color;

  /// Which side it runs along: down is the foot, right the end in LTR
  /// (mirrored in RTL), left the start.
  final AxisDirection side;

  /// Its width.
  final double width;

  /// The seed it is drawn from.
  final int? seed;

  /// What it runs along.
  final Widget? child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: _RulePainter(
      color: color,
      side: side,
      width: width,
      seed: seed ?? sketchSeed(side),
      rtl: Directionality.of(context) == TextDirection.rtl,
      roughness: SketchTheme.of(context).effects.line,
    ),
    child: child,
  );
}

class _RulePainter extends CustomPainter {
  const _RulePainter({
    required this.color,
    required this.side,
    required this.width,
    required this.seed,
    required this.rtl,
    required this.roughness,
  });

  final Color color;
  final AxisDirection side;
  final double width;
  final int seed;
  final bool rtl;
  final double roughness;

  @override
  void paint(Canvas canvas, Size size) {
    final end = rtl ? 0.5 : size.width - 0.5;
    final start = rtl ? size.width - 0.5 : 0.5;
    final (a, b) = switch (side) {
      AxisDirection.down => (
        Offset(0, size.height - 0.5),
        Offset(size.width, size.height - 0.5),
      ),
      AxisDirection.up => (const Offset(0, 0.5), Offset(size.width, 0.5)),
      AxisDirection.right => (Offset(end, 0), Offset(end, size.height)),
      AxisDirection.left => (Offset(start, 0), Offset(start, size.height)),
    };
    final p = Path();
    SketchPencil.stroke(
      p,
      SketchRandom(seed),
      a,
      b,
      SketchMetrics.maxWobble * roughness,
      0,
    );
    canvas.drawPath(
      p,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RulePainter old) =>
      old.color != color ||
      old.side != side ||
      old.width != width ||
      old.seed != seed ||
      old.rtl != rtl ||
      old.roughness != roughness;
}

/// Sketch's focus for a part with words: a zigzag scribbled in [color]
/// under [child] (its words), drawn on from their start in about 150 ms
/// when [shown] (whole at once without [SketchEffects.drawOn]), fading when
/// not. Never a ring; never the chosen tab's
/// smooth double rule.
///
/// ```dart
/// SketchScribble(shown: focused, color: colors.accent, child: Text('Save'))
/// ```
class SketchScribble extends StatefulWidget {
  /// A scribble under [child] while [shown].
  const SketchScribble({
    super.key,
    required this.shown,
    required this.child,
    this.color,
    this.seed,
    this.gap = 1,
    this.band = 3.6,
    this.width,
  });

  /// Whether the part shows its focus.
  final bool shown;

  /// The words it runs under.
  final Widget child;

  /// Its colour; the theme's accent when null.
  final Color? color;

  /// The seed it is drawn from.
  final int? seed;

  /// How far under the words' box it runs.
  final double gap;

  /// How tall its zigzag is.
  final double band;

  /// Its length; the words' width when null.
  final double? width;

  @override
  State<SketchScribble> createState() => _SketchScribbleState();
}

class _SketchScribbleState extends State<SketchScribble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(
    vsync: this,
    value: widget.shown ? 1 : 0,
  );
  // Drawing on (from the start) or fading out.
  late bool _drawing = widget.shown;

  @override
  void didUpdateWidget(SketchScribble old) {
    super.didUpdateWidget(old);
    if (widget.shown == old.shown) return;
    final still = rawReduceMotionOf(context);
    final s = SketchMotion.scribble;
    if (widget.shown) {
      _drawing = true;
      // Without draw-on (SketchEffects.drawOn) it appears whole.
      if (still || !SketchTheme.of(context).effects.drawOn) {
        _t.value = 1;
      } else {
        _t
          ..value = 0
          ..springTo(
            1,
            rawSpring(dampingRatio: s.dampingRatio, stiffness: s.stiffness),
          );
      }
    } else {
      _drawing = false;
      if (still) {
        _t.value = 0;
      } else {
        _t.springTo(
          0,
          rawSpring(dampingRatio: s.dampingRatio, stiffness: s.stiffness * 1.5),
        );
      }
    }
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    return AnimatedBuilder(
      animation: _t,
      child: widget.child,
      builder: (context, child) => _ScribbleInk(
        painter: _t.value <= 0.001
            ? null
            : _ScribblePainter(
                t: _t.value.clamp(0.0, 1.0),
                drawing: _drawing,
                color: widget.color ?? theme.colors.accent,
                seed: widget.seed ?? 0x51ab,
                gap: widget.gap,
                band: widget.band,
                width: widget.width,
                direction: Directionality.of(context),
              ),
        child: child,
      ),
    );
  }
}

// The words, then the zigzag under them, broken wherever the words' ink
// comes within [_RenderScribbleInk.clearance] of it, as a printed underline
// skips a descender: an Arabic letter's dots, the hamza under an alif and a
// y's tail stay whole. Words that composite their own layers keep the
// zigzag whole.
class _ScribbleInk extends SingleChildRenderObjectWidget {
  const _ScribbleInk({required this.painter, super.child});

  final _ScribblePainter? painter;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderScribbleInk(painter);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderScribbleInk renderObject,
  ) {
    renderObject.painter = painter;
  }
}

class _RenderScribbleInk extends RenderProxyBox {
  _RenderScribbleInk(this._painter);

  /// How far round the words' ink the zigzag breaks.
  static const double clearance = 1.6;

  _ScribblePainter? _painter;

  set painter(_ScribblePainter? value) {
    final old = _painter;
    _painter = value;
    if (old == null || value == null
        ? old != value
        : value.shouldRepaint(old)) {
      markNeedsPaint();
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    final painter = _painter;
    if (painter == null) return;
    final canvas = context.canvas;
    final bounds = (offset & size)
        .expandToInclude(painter.lane(size).shift(offset))
        .inflate(4);
    canvas
      ..saveLayer(bounds, Paint())
      ..save()
      ..translate(offset.dx, offset.dy);
    painter.paint(canvas, size);
    canvas.restore();
    final words = child;
    if (words != null && !needsCompositing) {
      // The words once more, grown by the clearance, wipe the zigzag where
      // they reach it.
      canvas.saveLayer(
        bounds,
        Paint()
          ..blendMode = BlendMode.dstOut
          ..imageFilter = ui.ImageFilter.dilate(
            radiusX: clearance,
            radiusY: clearance,
          ),
      );
      context.paintChild(words, offset);
      canvas.restore();
    }
    canvas.restore();
  }
}

class _ScribblePainter extends CustomPainter {
  const _ScribblePainter({
    required this.t,
    required this.drawing,
    required this.color,
    required this.seed,
    required this.gap,
    required this.band,
    required this.width,
    required this.direction,
  });

  final double t;
  final bool drawing;
  final Color color;
  final int seed;
  final double gap;
  final double band;
  final double? width;
  final TextDirection direction;

  /// Where the zigzag runs, under words of [size].
  Rect lane(Size size) {
    final w = math.max(12.0, width ?? size.width);
    final left = direction == TextDirection.rtl ? size.width - w : 0.0;
    return Rect.fromLTWH(left, size.height + gap, w, band);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final path = SketchPencil.zigzag(seed, lane(size), direction);
    canvas.drawPath(
      drawing ? SketchPencil.drawn(path, t) : path,
      Paint()
        ..color = drawing ? color : color.withValues(alpha: color.a * t)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_ScribblePainter old) =>
      old.t != t ||
      old.drawing != drawing ||
      old.color != color ||
      old.seed != seed ||
      old.gap != gap ||
      old.band != band ||
      old.width != width ||
      old.direction != direction;
}

/// A tick drawn in two pencil strokes: the mark a chosen menu row, select
/// option or palette row carries. Paint it for a selection of an app's own (a
/// row whose whole width is the target, in a selection mode).
///
/// ```dart
/// CustomPaint(size: const Size.square(18), painter: SketchTickPainter(SketchTheme.of(context).colors.accent))
/// ```
class SketchTickPainter extends CustomPainter {
  /// A tick in [color].
  const SketchTickPainter(this.color, {this.seed = 0x7469});

  /// The pencil's colour.
  final Color color;

  /// The seed its strokes are drawn from.
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final r = SketchRandom(seed);
    final w = size.width;
    final h = size.height;
    final p = Path();
    SketchPencil.stroke(
      p,
      r,
      Offset(w * 0.12, h * 0.52),
      Offset(w * 0.4, h * 0.8),
      0.6,
      0.6,
    );
    SketchPencil.stroke(
      p,
      r,
      Offset(w * 0.38, h * 0.8),
      Offset(w * 0.9, h * 0.18),
      0.8,
      0.8,
    );
    canvas.drawPath(
      p,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(SketchTickPainter old) =>
      old.color != color || old.seed != seed;
}
