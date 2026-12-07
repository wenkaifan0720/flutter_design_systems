/// Sketch's pencil: the drawn line every part stands on. Every line is a
/// hand stroke: a long one wanders along its length (a slow drift and a
/// faster waver, its ends tilted a little), a short one bows once. A line
/// goes round a regular shape (a box, a rounded box, a pill) and runs a few
/// pixels past square corners; a circle is one stroke carried on a little
/// past where it began, its fill laid a little off it. The wobble stays
/// within 4% of the shape's short side (2.4 px at most), and a long thin
/// shape's long sides wander up to an eighth of that side. A second pass of
/// the line marks emphasis; hatching fills small patches. Every line is
/// drawn from a seed and its size, so the same part draws the same line
/// every frame (on a rebuild, a hover, a press, an animation); paths are
/// kept per seed and size. At wobble 0 (SketchEffects.plain) the pencil is a
/// ruler: straight lines and true circles.
library;

import 'dart:collection';
import 'dart:math' as math;
import 'dart:ui' as ui show ImageFilter;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'effects.dart';

import 'package:flutter/foundation.dart' show listEquals;

import 'pen.dart';
import 'shadow.dart';
import 'theme.dart';

/// The seed a part's lines are drawn from: FNV-1a over [key]'s text, so
/// a key with the same text draws the same line on every platform.
///
/// ```dart
/// final seed = sketchSeed('Save');
/// ```
///
/// {@category Theme}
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
///
/// {@category Theme}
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

// Paths the pencil has drawn, by what they were drawn from: a part that
// paints again (under a pointer, a press, a spring) draws the same lines
// without working them out again. The oldest go first past 1024.
final LinkedHashMap<Object, Object> _drawnPaths = LinkedHashMap();

T _cached<T extends Object>(Object key, T Function() draw) {
  final hit = _drawnPaths.remove(key);
  if (hit != null) return _drawnPaths[key] = hit as T;
  final made = draw();
  _drawnPaths[key] = made;
  if (_drawnPaths.length > 1024) _drawnPaths.remove(_drawnPaths.keys.first);
  return made;
}

/// The pencil's strokes as paths, each from a seed.
///
/// {@category Theme}
abstract final class SketchPencil {
  /// The length from which a stroke is drawn as a hand draws a long line:
  /// drifting a little either side of its course, not one smooth bow.
  static const double handLength = 56;

  /// One stroke from [a] to [b] onto [path]: run past each end by up to
  /// [overshoot], and bowed across its length by up to [wobble] (less on a
  /// short stroke). A stroke [handLength] or longer drifts as a hand's line
  /// does: a slow sway and a finer waver along it, set by the distance from
  /// its start, so a longer line keeps the start it had; with [hand] false
  /// (a hatching's quick strokes) it keeps the one bow. A [wobble] of 0
  /// draws it straight. A [bow] curves the whole stroke that far across its
  /// middle (toward its left hand when above 0), as [SketchEffects.bowing]
  /// asks.
  static void stroke(
    Path path,
    SketchRandom r,
    Offset a,
    Offset b,
    double wobble,
    double overshoot, {
    Path? through,
    bool opens = false,
    bool hand = true,
    bool inside = false,
    bool anchored = false,
    double bow = 0,
  }) {
    final d = b - a;
    final length = d.distance == 0 ? 1.0 : d.distance;
    final u = d / length;
    final n = Offset(-u.dy, u.dx);
    final o1 = (r.next() * 1.2 - 0.2) * overshoot;
    final o2 = (r.next() * 1.2 - 0.2) * overshoot;
    final s = a - u * o1;
    final e = b + u * o2;
    if (!hand || length < handLength || wobble <= 0) {
      // A short line bows and leans a little, enough to read as drawn at
      // its size; inside a box, toward the box's middle.
      final amp = math.min(wobble, 0.4 + length * 0.025);
      var a1 = (r.next() - 0.5) * 2 * amp;
      var a2 = (r.next() - 0.5) * 2 * amp;
      if (inside) {
        // Mostly inward; outward only a little, never past a clip's reach.
        a1 = a1 >= 0 ? a1 : a1 * 0.3;
        a2 = a2 >= 0 ? a2 : a2 * 0.3;
      }
      var c1 = a + d * 0.33 + n * a1;
      var c2 = a + d * 0.67 + n * a2;
      if (bow != 0) {
        // A cubic's handles this far out bow its middle by [bow].
        c1 += n * (bow / 0.75);
        c2 += n * (bow / 0.75);
      }
      path
        ..moveTo(s.dx, s.dy)
        ..cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, e.dx, e.dy);
      // The same bow from a to b without the run past them: the edge a fill
      // follows.
      if (through != null) {
        opens ? through.moveTo(a.dx, a.dy) : through.lineTo(a.dx, a.dy);
        through.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, b.dx, b.dy);
      }
      return;
    }
    // A hand line is worked out once per stream, ends and wobble: a rule
    // painted again (a hover, a scroll, a spring) reuses it, and the stream
    // moves on as if it had been drawn.
    final (line, points, after) = _cached(
      ('stroke', r._s, a, b, wobble, o1, o2, inside, anchored, bow),
      () => _hand(
        r,
        a,
        b,
        wobble,
        s,
        e,
        o1,
        o2,
        length,
        u,
        n,
        inside,
        anchored,
        bow,
      ),
    );
    r._s = after;
    path.addPath(line, Offset.zero);
    if (through != null) {
      opens
          ? through.moveTo(points.first.dx, points.first.dy)
          : through.lineTo(points.first.dx, points.first.dy);
      _smoothOnto(through, points);
    }
  }

  static (Path, List<Offset>, int) _hand(
    SketchRandom r,
    Offset a,
    Offset b,
    double wobble,
    Offset s,
    Offset e,
    double o1,
    double o2,
    double length,
    Offset u,
    Offset n,
    bool inside,
    bool anchored,
    double bow,
  ) {
    // The sway: one or two slow half-waves over the line; the waver: a finer
    // one; both measured from the start.
    final sway = 150 + r.next() * 170;
    final waver = 38 + r.next() * 30;
    final p1 = r.next() * 2 * math.pi;
    final p2 = r.next() * 2 * math.pi;
    final tilt0 = (r.next() - 0.5) * wobble * 0.5;
    final tilt1 = (r.next() - 0.5) * wobble * 0.5;
    double wander(double at) =>
        wobble *
        (0.38 * (math.sin(2 * math.pi * at / sway + p1) - math.sin(p1)) +
            0.12 * (math.sin(2 * math.pi * at / waver + p2) - math.sin(p2)));
    // Anchored (a rule that meets another at its end): both ends on the
    // ruler's line, the wander between them.
    final endWander = anchored ? wander(length) : 0.0;
    double raw(double at) => anchored
        ? wander(at) - endWander * (at / length)
        : tilt0 + (tilt1 - tilt0) * (at / length) + wander(at);
    // The bow over the whole line, its ends left where they stand.
    double arch(double at) => bow * math.sin(math.pi * at / length);
    final count = (length / 14).ceil();
    // Inside a box: the line wanders toward the box's middle, never out
    // past its edge, where a clip at the box would cut it flat.
    var lift = 0.0;
    if (inside && !anchored) {
      for (var k = 0; k <= count; k++) {
        lift = math.max(lift, -raw(length * k / count));
      }
    }
    double off(double at) {
      if (!(inside && anchored)) {
        return bow == 0 ? raw(at) + lift : raw(at) + lift + arch(at);
      }
      // Both: folded back inward (a soft fold, no corner), its ends still
      // on the ruler's line.
      final v = bow == 0 ? raw(at) : raw(at) + arch(at);
      return math.sqrt(v * v + 0.09) - 0.3;
    }

    final points = <Offset>[
      for (var k = 0; k <= count; k++)
        () {
          final at = length * k / count;
          return a + u * at + n * off(at);
        }(),
    ];
    final line = <Offset>[
      if (o1 != 0) s + n * off(0),
      ...points,
      if (o2 != 0) e + n * off(length),
    ];
    return (_smooth(line), points, r._s);
  }

  /// A circle drawn by hand round [oval]: one stroke from a point picked by
  /// [seed] all the way round and [overlap] (a share of a turn) on past its
  /// start, its end a little in or out of where it began, so it never quite
  /// closes. Its radius wavers by up to [wobble]. A [wobble] of 0 draws the
  /// true oval. A [start] angle (radians, clockwise from the right) begins
  /// it there, as a ring whose share is drawn from the top needs.
  static Path circle(
    int seed,
    Rect oval, {
    required double wobble,
    double overlap = 0.08,
    double? start,
  }) => _cached((
    'circle',
    seed,
    oval,
    wobble,
    overlap,
    start,
  ), () => _circle(seed, oval, wobble, overlap, start));

  static Path _circle(
    int seed,
    Rect oval,
    double wobble,
    double overlap,
    double? from,
  ) {
    if (wobble <= 0) {
      if (from == null) return Path()..addOval(oval);
      return Path()
        ..addArc(oval, from, math.pi)
        ..arcTo(oval, from + math.pi, math.pi, false);
    }
    final r = SketchRandom(seed);
    final c = oval.center;
    final rx = oval.width / 2;
    final ry = oval.height / 2;
    final pick = r.next() * 2 * math.pi;
    final start = from ?? pick;
    final turns = 1 + overlap * (0.6 + 0.8 * r.next());
    final sweep = 2 * math.pi * turns;
    // How far the end lands from the start, in or out: the stroke runs on
    // over its start and only then drifts off, so the two never part into a
    // doubled arc and its end never hooks.
    final miss = (r.next() < 0.5 ? -1 : 1) * wobble * (0.25 + 0.25 * r.next());
    // The hand's shape (an egg's lean and a three-lobed lump), the one the
    // circle's fill takes too.
    final (squash, phase, lobe, phase3) = _roundShape(seed, wobble);
    final count = math.max(14, (math.pi * (rx + ry) / 4).ceil());
    final steps = (count * sweep / (2 * math.pi)).ceil();
    final points = <Offset>[
      for (var k = 0; k <= steps; k++)
        () {
          final t = k / steps;
          final angle = start + sweep * t;
          final past = turns > 1
              ? math.max(0.0, t * turns - 1) / (turns - 1)
              : 0.0;
          final grow =
              miss * past * past +
              squash * math.sin(2 * angle + phase) +
              lobe * math.sin(3 * angle + phase3);
          return c +
              Offset(
                math.cos(angle) * (rx + grow),
                math.sin(angle) * (ry + grow),
              );
        }(),
    ];
    return _smooth(points);
  }

  // A hand circle's shape from [seed]: how far it leans to an egg and
  // where, and how far it lumps in three and where.
  static (double, double, double, double) _roundShape(int seed, double wobble) {
    final r = SketchRandom(seed ^ 0x726e6473);
    return (
      (r.next() - 0.5) * wobble * 0.9,
      r.next() * 2 * math.pi,
      (r.next() - 0.5) * wobble * 0.5,
      r.next() * 2 * math.pi,
    );
  }

  /// The paper or colour inside a hand-drawn circle round [oval] of the same
  /// [seed]: the circle's own shape, laid a little off its line, as a quick
  /// fill misses it.
  static Path disc(int seed, Rect oval, {required double wobble}) {
    if (wobble <= 0) return Path()..addOval(oval);
    return _cached(('disc', seed, oval, wobble), () {
      final r = SketchRandom(seed ^ 0x2c1b3c6d);
      final shift = Offset(
        (r.next() - 0.5) * wobble * 0.3,
        (r.next() - 0.5) * wobble * 0.3,
      );
      final shrink = wobble * 0.15 * r.next();
      final (squash, phase, lobe, phase3) = _roundShape(seed, wobble);
      final c = oval.center + shift;
      final rx = oval.width / 2 - shrink;
      final ry = oval.height / 2 - shrink;
      final count = math.max(16, (math.pi * (rx + ry) / 4).ceil());
      return _smoothClosed([
        for (var k = 0; k < count; k++)
          () {
            final angle = 2 * math.pi * k / count;
            final grow =
                squash * math.sin(2 * angle + phase) +
                lobe * math.sin(3 * angle + phase3);
            return c +
                Offset(
                  math.cos(angle) * (rx + grow),
                  math.sin(angle) * (ry + grow),
                );
          }(),
      ]);
    });
  }

  /// A box drawn as four strokes, each running past its corners: the
  /// line round a square-cornered part. A [fill] path given gets the closed
  /// edge the strokes bow along, for the paper inside to follow. With
  /// [bowing] ([SketchEffects.bowing]) each side curves along its length,
  /// each its own way.
  static Path box(
    int seed,
    Rect rect, {
    required double wobble,
    required double overshoot,
    Path? fill,
    int? corners,
    double bowing = 0,
  }) {
    final (line, edge) = _cached((
      'box',
      seed,
      rect,
      wobble,
      overshoot,
      corners,
      bowing,
    ), () => _box(seed, rect, wobble, overshoot, corners ?? seed, bowing));
    fill?.addPath(edge, Offset.zero);
    return line;
  }

  static (Path, Path) _box(
    int seed,
    Rect rect,
    double wobble,
    double overshoot,
    int corners,
    double bowing,
  ) {
    final fill = Path();
    final r = SketchRandom(seed);
    // The corners' jitter from a stream of their own: a second pass of the
    // same seed follows the first line's drift with corners of its own.
    final rc = SketchRandom(corners ^ 0x63726e72);
    double j() => (rc.next() - 0.5) * wobble * 0.6;
    // A long edge wanders more than its part's short side alone allows (a
    // thin bar's long sides would otherwise come out ruled), up to an eighth
    // of that side so the part keeps its shape.
    final short = rect.shortestSide;
    final full = SketchMetrics.wobbleShare * short;
    final rough = full > 0 ? math.min(1.0, wobble / full) : 0.0;
    double drift(double length) => math.max(
      wobble,
      math.min(
            math.min(SketchMetrics.maxWobble, 0.008 * length),
            0.12 * short,
          ) *
          rough,
    );
    final across = drift(rect.width);
    final down = drift(rect.height);
    // Each side's bow, its way picked by the seed: a hundredth of its length
    // at bowing 1.
    double bow(double length, int side) => bowing == 0
        ? 0
        : bowing * length * 0.01 * ((seed >> side) & 1 == 0 ? 1 : -1);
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
      across,
      overshoot,
      through: fill,
      inside: true,
      bow: bow(rect.width, 0),
      opens: true,
    );
    stroke(
      p,
      r,
      Offset(rt + j(), t + j()),
      Offset(rt + j(), b + j()),
      down,
      overshoot,
      through: fill,
      inside: true,
      bow: bow(rect.height, 1),
    );
    stroke(
      p,
      r,
      Offset(rt + j(), b + j()),
      Offset(l + j(), b + j()),
      across,
      overshoot,
      through: fill,
      inside: true,
      bow: bow(rect.width, 2),
    );
    stroke(
      p,
      r,
      Offset(l + j(), b + j()),
      Offset(l + j(), t + j()),
      down,
      overshoot,
      through: fill,
      inside: true,
      bow: bow(rect.height, 3),
    );
    fill.close();
    return (p, fill);
  }

  /// A loop round [shape] (a rounded box): one smooth line of 28 points,
  /// each moved in or out by at most half of [wobble] on a whole number of
  /// waves (so the line closes without a kink), its end running [over] of
  /// the way round again past its start. A [fill] path given gets the
  /// closed line through the same points, for the paper inside to follow.
  /// With [bowing] ([SketchEffects.bowing]) the line swells and draws in
  /// twice round the shape.
  static Path loop(
    int seed,
    RRect shape, {
    required double wobble,
    double over = 0.12,
    Path? fill,
    double bowing = 0,
  }) {
    final (line, edge) = _cached((
      'loop',
      seed,
      shape,
      wobble,
      over,
      bowing,
    ), () => _loop(seed, shape, wobble, over, bowing));
    fill?.addPath(edge, Offset.zero);
    return line;
  }

  static (Path, Path) _loop(
    int seed,
    RRect shape,
    double wobble,
    double over,
    double bowing,
  ) {
    final r = SketchRandom(seed);
    final short = math.min(shape.width, shape.height);
    final long = math.max(shape.width, shape.height);
    // Long shapes get more points and a longer wave than their short side
    // alone allows (a pill's sides would otherwise come out ruled), up to a
    // tenth of that side so the shape holds.
    final n = math.max(28, (2 * (shape.width + shape.height) / 12).ceil());
    final full = SketchMetrics.wobbleShare * short;
    final rough = full > 0 ? math.min(1.0, wobble / full) : 0.0;
    final swing = math.max(
      wobble * 0.35,
      math.min(
            math.min(SketchMetrics.maxWobble * 0.6, 0.006 * long),
            0.1 * short,
          ) *
          rough,
    );
    final points = _perimeter(shape, n);
    // Each straight side's bow, its way picked by the seed: a hundredth of
    // its length at bowing 1, none round the corners.
    final bows = bowing == 0 ? null : _sideBows(seed, shape, n, bowing);
    final c = shape.center;
    final phase = r.next() * 2 * math.pi;
    final waves = 2 + (r.next() * 2).floor();
    for (var i = 0; i < n; i++) {
      final d = points[i] - c;
      final length = d.distance == 0 ? 1.0 : d.distance;
      final o =
          math.sin(i / n * 2 * math.pi * waves + phase) * swing +
          (r.next() - 0.5) * wobble * 0.3;
      points[i] = bows == null
          ? points[i] + d / length * o
          : points[i] + d / length * o + bows[i];
    }
    final fill = _smoothClosed(points);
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
    // With no run past its start the line still closes.
    if (extra == 0) turned.add(turned.first);
    return (_smooth(turned), fill);
  }

  /// A round line on [shape] (a circle or a pill) whose middle runs on the
  /// shape itself, so a circle stays a circle and a pill's ends stay
  /// concentric: the pencil shows in its weight, [width] swelling and
  /// thinning by up to [swell] of itself round the turn, never in a kink.
  /// A path to fill.
  @Deprecated(
    'A round part is drawn by hand now: stroke SketchPencil.circle (fill '
    'SketchPencil.disc). Goes in 0.4.0.',
  )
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
  }) => _cached(('hatch', seed, rect, gap, wobble), () {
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
        hand: false,
      );
    }
    return p;
  });

  /// A scribbled zigzag filling [band] from its start in [direction]: the
  /// focus mark under a part's text.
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

  /// A line round any [outline] (the shape a style gives a part: a
  /// stadium, a bevelled box, a star): each contour walked in even steps,
  /// each point moved across the line by at most half of [wobble] on a
  /// whole number of waves, a closed contour's line running [over] of the
  /// way round again past its start. A [fill] path given gets the closed
  /// line through the same points, for the paper inside to follow. Sharp
  /// corners come out as a hand draws them, a little round.
  ///
  /// ```dart
  /// SketchPencil.trace(7, const StadiumBorder().getOuterPath(rect), wobble: 1.2)
  /// ```
  static Path trace(
    int seed,
    Path outline, {
    required double wobble,
    double over = 0.12,
    Path? fill,
    double bowing = 0,
  }) {
    final r = SketchRandom(seed);
    final line = Path();
    for (final metric in outline.computeMetrics()) {
      final length = metric.length;
      if (length <= 0) continue;
      final n = math.max(32, (length / 8).ceil());
      final phase = r.next() * 2 * math.pi;
      final waves = 2 + (r.next() * 2).floor();
      final points = <Offset>[];
      for (var i = 0; i < n; i++) {
        final at = metric.getTangentForOffset(length * i / n);
        if (at == null) continue;
        final across = Offset(-at.vector.dy, at.vector.dx);
        final o =
            math.sin(i / n * 2 * math.pi * waves + phase) * wobble * 0.35 +
            (r.next() - 0.5) * wobble * 0.3;
        points.add(
          at.position +
              across *
                  (bowing == 0
                      ? o
                      : o + _bulge(seed, i / n, bowing * length / 4)),
        );
      }
      if (points.length < 3) continue;
      if (!metric.isClosed) {
        line.addPath(_smooth(points), Offset.zero);
        fill?.addPath(_smooth(points)..close(), Offset.zero);
        continue;
      }
      fill?.addPath(_smoothClosed(points), Offset.zero);
      final k = (r.next() * points.length).floor();
      final turned = [...points.sublist(k), ...points.sublist(0, k)];
      final extra = over <= 0 ? 0 : math.max(1, (points.length * over).round());
      for (var i = 0; i < extra; i++) {
        turned.add(
          turned[i % points.length] +
              Offset(
                (r.next() - 0.5) * wobble * 0.7,
                (r.next() - 0.5) * wobble * 0.7,
              ),
        );
      }
      if (extra == 0) turned.add(turned.first);
      line.addPath(_smooth(turned), Offset.zero);
    }
    return line;
  }

  // How far each of [n] points round [s] (as [_perimeter] places them) moves
  // across its side for [bowing]: along each straight side a half wave a
  // hundredth of the side deep at bowing 1, out or in as [seed] picks;
  // nothing on the corners.
  static List<Offset> _sideBows(int seed, RRect s, int n, double bowing) {
    final w = s.width;
    final h = s.height;
    double cap(double v) => math.max(0, math.min(v, math.min(w, h) / 2));
    final tl = cap(s.tlRadiusX);
    final tr = cap(s.trRadiusX);
    final br = cap(s.brRadiusX);
    final bl = cap(s.blRadiusX);
    // The outline's parts in [_perimeter]'s order: (length, side or -1).
    final parts = <(double, int)>[
      (w - tl - tr, 0),
      (math.pi * tr / 2, -1),
      (h - tr - br, 1),
      (math.pi * br / 2, -1),
      (w - br - bl, 2),
      (math.pi * bl / 2, -1),
      (h - bl - tl, 3),
      (math.pi * tl / 2, -1),
    ];
    // Each side's outward normal: top, right, bottom, left.
    const out = [Offset(0, -1), Offset(1, 0), Offset(0, 1), Offset(-1, 0)];
    final total = parts.fold<double>(0, (sum, p) => sum + p.$1);
    return [
      for (var i = 0; i < n; i++)
        () {
          var d = total * i / n;
          for (final (l, side) in parts) {
            if (d <= l) {
              if (side < 0 || l <= 0) return Offset.zero;
              final way = (seed >> side) & 1 == 0 ? 1.0 : -1.0;
              return out[side] *
                  (bowing * l * 0.01 * way * math.sin(math.pi * d / l));
            }
            d -= l;
          }
          return Offset.zero;
        }(),
    ];
  }

  // A closed line's bow at [share] of the way round: two slow swells and
  // two draws-in, a hundredth of [span] deep, turned by [seed].
  static double _bulge(int seed, double share, double span) =>
      span * 0.01 * math.sin(share * 4 * math.pi + (seed & 0xFF) / 40.0);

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

  // A smooth line through [p] onto [path], from wherever it stands at p[0].
  static void _smoothOnto(Path path, List<Offset> p) {
    for (var i = 0; i < p.length - 1; i++) {
      final p0 = p[math.max(0, i - 1)];
      final p1 = p[i];
      final p2 = p[i + 1];
      final p3 = p[math.min(p.length - 1, i + 2)];
      final c1 = p1 + (p2 - p0) / 6;
      final c2 = p2 - (p3 - p1) / 6;
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
    }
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
/// shape, with an [overlay] over it under a pointer or a finger), [hatch]ing
/// (over the whole shape, or a band [hatchBand] wide at its inline start),
/// a lighter [focus] hatch inside the line on the other diagonal (the
/// keyboard's focus on a small control), the line in [edge], and a second
/// pass of it, [emphasis] 0 to 1. A [round] shape's line runs on a true
/// circle or pill, its weight varying instead. A [shape] (any
/// [ShapeBorder], a style's) is drawn by hand along its outline in place
/// of the box; [shadows] fall under the paper, and a [drawnShadow] (a
/// raised part's, [SketchThemeData.shadow]) is the outline laid again
/// under it.
///
/// ```dart
/// const SketchDecoration(fill: Color(0xFFFCFBF7), edge: Color(0xFF625E56))
/// ```
///
/// {@category Theme}
// ignore: deprecated_member_use_from_same_package
typedef SketchDecoration = SketchInk;

/// The same as [SketchDecoration].
///
/// {@category Theme}
@Deprecated('Use SketchDecoration. This was deprecated in sketch_ui 4.1.0.')
@immutable
class SketchInk {
  /// A part's colour.
  const SketchInk({
    this.fill,
    this.edge,
    this.stroke = 1.5,
    this.emphasis = 0,
    Color? overlay,
    @Deprecated('Use overlay. This was deprecated in sketch_ui 4.1.0.')
    Color? wash,
    this.hatch,
    this.hatchBand,
    this.focus,
    this.round = false,
    this.radii = BorderRadiusDirectional.zero,
    this.wobbleScale = 1,
    this.shape,
    this.shadows,
    this.drawnShadow,
  }) : overlay = overlay ?? wash;

  /// The paper inside the line.
  final Color? fill;

  /// The line's colour; null draws no line.
  final Color? edge;

  /// The line's width.
  final double stroke;

  /// How much of the second pass shows, 0 to 1.
  final double emphasis;

  /// An overlay over the fill: a pointer's, a finger's.
  final Color? overlay;

  /// The same as [overlay].
  @Deprecated('Use overlay. This was deprecated in sketch_ui 4.1.0.')
  Color? get wash => overlay;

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

  /// The outline the line follows in place of the box (a style's shape):
  /// drawn by hand along its path, the paper inside it. Null: the box,
  /// rounded by [radii] (or [round]).
  final ShapeBorder? shape;

  /// Shadows under the paper, each cast by the outline.
  final List<BoxShadow>? shadows;

  /// The outline drawn again under the paper, offset, filled or hatched: a
  /// raised part's shadow ([SketchThemeData.shadow]); null draws none.
  final SketchShadow? drawnShadow;

  /// This colour with the given values replaced.
  SketchInk copyWith({
    Color? fill,
    Color? edge,
    double? stroke,
    double? emphasis,
    Color? overlay,
    @Deprecated('Use overlay. This was deprecated in sketch_ui 4.1.0.')
    Color? wash,
    Color? hatch,
    double? hatchBand,
    Color? focus,
    bool? round,
    BorderRadiusGeometry? radii,
    double? wobbleScale,
    ShapeBorder? shape,
    List<BoxShadow>? shadows,
    SketchShadow? drawnShadow,
  }) => SketchInk(
    fill: fill ?? this.fill,
    edge: edge ?? this.edge,
    stroke: stroke ?? this.stroke,
    emphasis: emphasis ?? this.emphasis,
    overlay: overlay ?? wash ?? this.overlay,
    hatch: hatch ?? this.hatch,
    hatchBand: hatchBand ?? this.hatchBand,
    focus: focus ?? this.focus,
    round: round ?? this.round,
    radii: radii ?? this.radii,
    wobbleScale: wobbleScale ?? this.wobbleScale,
    shape: shape ?? this.shape,
    shadows: shadows ?? this.shadows,
    drawnShadow: drawnShadow ?? this.drawnShadow,
  );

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
      shape: a.shape == null || b.shape == null
          ? (t < 0.5 ? a.shape : b.shape)
          : ShapeBorder.lerp(a.shape, b.shape, t),
      shadows: BoxShadow.lerpList(a.shadows, b.shadows, t),
      drawnShadow: SketchShadow.lerp(a.drawnShadow, b.drawnShadow, t),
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
      other.wobbleScale == wobbleScale &&
      other.shape == shape &&
      listEquals(other.shadows, shadows) &&
      other.drawnShadow == drawnShadow;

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
    shape,
    shadows == null ? null : Object.hashAll(shadows!),
    drawnShadow,
  );
}

/// Paints a [SketchDecoration] round its box, from [seed], with [effects] and its
/// line in [pen].
///
/// {@category Theme}
class SketchDecorationPainter extends CustomPainter {
  /// A painter for [decoration].
  const SketchDecorationPainter({
    SketchDecoration? decoration,
    @Deprecated('Use decoration. This was deprecated in sketch_ui 4.1.0.')
    SketchInk? ink,
    required this.seed,
    required this.textDirection,
    this.effects = SketchEffects.full,
    this.pen = SketchPen.pencil,
  }) : assert(decoration != null || ink != null, 'decoration is required'),
       decoration = (decoration ?? ink) as SketchDecoration;

  /// What to draw.
  final SketchDecoration decoration;

  /// What to draw.
  @Deprecated('Use decoration. This was deprecated in sketch_ui 4.1.0.')
  SketchInk get ink => decoration;

  /// The seed its lines are drawn from.
  final int seed;

  /// Where the inline start is, for a hatched band and directional radii.
  final TextDirection textDirection;

  /// The layers drawn, and how much.
  final SketchEffects effects;

  /// The tool the line and its second pass are drawn with.
  final SketchPen pen;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final roughness = effects.line;
    final past = effects.past;
    final bowing = effects.bowing;
    final rect = Offset.zero & size;
    final short = size.shortestSide;
    final wobble =
        math.min(
          SketchMetrics.maxWobble * decoration.wobbleScale,
          SketchMetrics.wobble(size),
        ) *
        roughness;
    final over = SketchMetrics.overshootFor(size, past);
    final shape = decoration.shape;
    // A shape a style gives wins over the part's own round.
    final round = decoration.round && shape == null;
    final radii = round
        ? BorderRadius.circular(short / 2)
        : decoration.radii.resolve(textDirection);
    final rrect = radii.toRRect(rect);
    final looped = round || radii != BorderRadius.zero;
    Path outlineOf(Rect r) =>
        shape!.getOuterPath(r, textDirection: textDirection);
    // A steadier line moves inside its box, up to half its weight, so a
    // straight edge lands on whole pixels as a fine pen's does (a line
    // centred on the box's edge straddles two rows of half-tone); the drawn
    // hand's line straddles the edge.
    final steady = (1 - roughness).clamp(0.0, 1.0);
    final inset = decoration.stroke / 2 * steady;
    final lineRect = rect.deflate(inset);
    final lineRRect = rrect.deflate(inset);
    final edge = decoration.edge;
    final lined = edge != null && edge.a > 0;
    // The line, and the closed edge it bows along: the paper and the wash
    // follow it, so nothing shows between them (a dialog over the dim).
    final outline = lined && !round ? Path() : null;
    final line = !lined || round
        ? null
        : shape != null
        ? SketchPencil.trace(
            seed,
            outlineOf(lineRect),
            wobble: wobble,
            over: 0.12 * past,
            fill: outline,
            bowing: bowing,
          )
        : looped
        ? SketchPencil.loop(
            seed,
            lineRRect,
            wobble: wobble,
            over: 0.12 * past,
            fill: outline,
            bowing: bowing,
          )
        : SketchPencil.box(
            seed,
            lineRect,
            wobble: wobble,
            overshoot: over,
            fill: outline,
            bowing: bowing,
          );
    final circle = round && (size.width - size.height).abs() < 0.5;
    final roundWobble = math.min(1.4, 0.045 * short) * roughness;
    // Paper with no line of its own (a fill-only frame, a pill) is laid by
    // hand too, so its edge is never ruled.
    Path? laid;
    Path handPaper() => laid ??= () {
      final f = Path();
      if (shape != null) {
        SketchPencil.trace(
          seed,
          outlineOf(rect),
          wobble: wobble,
          over: 0,
          fill: f,
          bowing: bowing,
        );
      } else if (looped) {
        SketchPencil.loop(
          seed,
          rrect,
          wobble: wobble,
          over: 0,
          fill: f,
          bowing: bowing,
        );
      } else {
        SketchPencil.box(
          seed,
          rect,
          wobble: wobble,
          overshoot: 0,
          fill: f,
          bowing: bowing,
        );
      }
      return f;
    }();
    final shadows = decoration.shadows;
    if (shadows != null) {
      for (final s in shadows) {
        final grown = rect.inflate(s.spreadRadius);
        final cast = shape != null
            ? outlineOf(grown)
            : (Path()..addRRect(
                round
                    ? RRect.fromRectAndRadius(
                        grown,
                        Radius.circular(grown.shortestSide / 2),
                      )
                    : radii.toRRect(grown),
              ));
        canvas.drawPath(cast.shift(s.offset), s.toPaint());
      }
    }
    final drawn = decoration.drawnShadow;
    final drawnInk = drawn?.color ?? edge ?? decoration.fill;
    if (drawn != null && drawnInk != null && drawnInk.a > 0) {
      // The part's own outline again, toward the inline end and down.
      final o = drawn.offset;
      final shift = Offset(
        textDirection == TextDirection.rtl ? -o.dx : o.dx,
        o.dy,
      );
      final cast =
          (outline ??
                  (circle
                      ? SketchPencil.disc(seed, rect, wobble: roundWobble)
                      : handPaper()))
              .shift(shift);
      final h = drawn.hatch;
      if (h == null || h.pattern == SketchHatchPattern.solid) {
        canvas.drawPath(cast, Paint()..color = drawnInk);
      } else {
        canvas
          ..save()
          ..clipPath(cast);
        h.paint(
          canvas,
          rect.shift(shift).inflate(2),
          seed: seed ^ 0x73686477,
          gap: 3.6,
          width: 1.1,
          color: drawnInk,
        );
        canvas.restore();
      }
    }
    final emphasis = decoration.emphasis.clamp(0.0, 1.0);
    final pass = effects.secondPass;
    // With no second pass the one line is drawn heavier for emphasis.
    final weight =
        decoration.stroke *
        (pass == SketchSecondPass.off ? 1 + heavierShare * emphasis : 1);
    // A dot whose fill is its line's ink (a chosen day, a step done) is
    // filled to the line itself: an offset fill would show the paper in a
    // sliver between them.
    void paper(Color color) => outline != null
        ? canvas.drawPath(outline, Paint()..color = color)
        : circle
        ? canvas.drawPath(
            lined && color == edge
                ? SketchPencil.circle(
                    seed,
                    rect.deflate(weight / 2),
                    wobble: roundWobble,
                    overlap: 0.1,
                  )
                : SketchPencil.disc(seed, rect, wobble: roundWobble),
            Paint()..color = color,
          )
        : canvas.drawPath(handPaper(), Paint()..color = color);
    final fill = decoration.fill;
    if (fill != null && fill.a > 0) paper(fill);
    final wash = decoration.overlay;
    if (wash != null && wash.a > 0) paper(wash);
    final hatch = decoration.hatch;
    if (hatch != null && hatch.a > 0) {
      final band = decoration.hatchBand;
      canvas.save();
      if (shape != null) {
        canvas.clipPath(outlineOf(rect));
      } else {
        canvas.clipRRect(rrect);
      }
      if (band != null) {
        final start = textDirection == TextDirection.rtl
            ? Rect.fromLTWH(size.width - band, 0, band, size.height)
            : Rect.fromLTWH(0, 0, band, size.height);
        canvas.clipRect(start);
      }
      final pattern = effects.hatch;
      if (pattern.pattern == SketchHatchPattern.solid) {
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
        pattern.paint(
          canvas,
          band == null ? rect : rect.inflate(2),
          seed: seed ^ 0x5bd1e995,
          gap: band == null ? 3.6 : 3.2,
          width: 1.1,
          color: hatch,
        );
      }
      canvas.restore();
      if (band != null && decoration.edge != null) {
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
            ..color = decoration.edge!
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1,
        );
      }
    }
    final focus = decoration.focus;
    if (focus != null && focus.a > 0) {
      final inside = rrect.deflate(decoration.stroke / 2 + 1.4);
      if (!inside.isEmpty) {
        canvas.save();
        if (shape != null) {
          canvas.clipPath(outlineOf(rect.deflate(decoration.stroke / 2 + 1.4)));
        } else {
          canvas.clipRRect(inside);
        }
        if (effects.hatch.pattern == SketchHatchPattern.solid) {
          canvas.drawRect(
            rect,
            Paint()..color = focus.withValues(alpha: focus.a * flatFocusShare),
          );
        } else {
          // The falling diagonal: the status hatch's mirror.
          effects.hatch.paint(
            canvas,
            rect,
            seed: seed ^ 0x1b873593,
            gap: 4.6,
            width: 1,
            color: focus,
            wobble: 0.3,
            falling: true,
          );
        }
        canvas.restore();
      }
    }
    if (!lined) return;
    final apart = pass == SketchSecondPass.close ? 0.5 : 1.1;
    if (round) {
      final brush = Paint()
        ..color = edge
        ..style = PaintingStyle.stroke
        ..strokeWidth = weight
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      Path round(int seed, double grow, double w) => circle
          ? SketchPencil.circle(
              seed,
              rect.deflate(weight / 2).inflate(grow),
              wobble: roundWobble,
              overlap: 0.1,
            )
          : SketchPencil.loop(
              seed,
              rrect.deflate(weight / 2).inflate(grow),
              wobble: wobble,
              over: 0.08,
            );
      pen.draw(canvas, round(seed, 0, weight), brush, seed: seed);
      if (emphasis > 0 && pass != SketchSecondPass.off) {
        final second = (seed * 31 + 0x9E3779B9) & 0xFFFFFFFF;
        pen.draw(
          canvas,
          round(second, apart, decoration.stroke * 0.8),
          brush
            ..strokeWidth = decoration.stroke * 0.8
            ..color = edge.withValues(
              alpha: edge.a * 0.8 * decoration.emphasis.clamp(0.0, 1.0),
            ),
          seed: second,
        );
      }
      return;
    }
    final brush = Paint()
      ..color = edge
      ..style = PaintingStyle.stroke
      ..strokeWidth = weight
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    pen.draw(canvas, line!, brush, seed: seed);
    if (emphasis > 0 && pass != SketchSecondPass.off) {
      final second = (seed * 31 + 0x9E3779B9) & 0xFFFFFFFF;
      // The second pass follows the first line's drift (its seed) a little
      // outside it, with corners of its own: two passes of one hand, never
      // two lines wandering apart.
      pen.draw(
        canvas,
        shape != null
            ? SketchPencil.trace(
                seed,
                outlineOf(lineRect.inflate(apart)),
                wobble: wobble,
                over: 0.05 * past,
                bowing: bowing,
              )
            : looped
            ? SketchPencil.loop(
                seed,
                lineRRect.inflate(apart),
                wobble: wobble,
                over: 0.05 * past,
                bowing: bowing,
              )
            : SketchPencil.box(
                seed,
                lineRect.inflate(pass == SketchSecondPass.close ? 0.6 : 1.2),
                wobble: wobble,
                overshoot: over,
                corners: second,
                bowing: bowing,
              ),
        brush
          ..strokeWidth = decoration.stroke * 0.8
          ..color = edge.withValues(
            alpha: edge.a * 0.8 * decoration.emphasis.clamp(0.0, 1.0),
          ),
        seed: second,
      );
    }
  }

  /// A flat hatch's tint: the hatch's colour at half its strength.
  static const double flatShare = 0.5;

  /// A flat focus hatch's tint inside a small control.
  static const double flatFocusShare = 0.3;

  /// How much heavier the one line runs for full emphasis when there is no
  /// second pass.
  static const double heavierShare = 0.6;

  @override
  bool shouldRepaint(SketchDecorationPainter old) =>
      old.decoration != decoration ||
      old.seed != seed ||
      old.textDirection != textDirection ||
      old.effects != effects ||
      old.pen != pen;
}

/// The same as [SketchDecorationPainter].
///
/// {@category Theme}
@Deprecated(
  'Use SketchDecorationPainter. This was deprecated in sketch_ui 4.1.0.',
)
class SketchInkPainter extends SketchDecorationPainter {
  /// The same as [SketchDecorationPainter.new].
  const SketchInkPainter({
    super.decoration,
    @Deprecated('Use decoration. This was deprecated in sketch_ui 4.1.0.')
    super.ink,
    required super.seed,
    required super.textDirection,
    super.effects = SketchEffects.full,
    super.pen = SketchPen.pencil,
  });

  /// The same as [SketchDecorationPainter.flatShare].
  static const double flatShare = SketchDecorationPainter.flatShare;

  /// The same as [SketchDecorationPainter.flatFocusShare].
  static const double flatFocusShare = SketchDecorationPainter.flatFocusShare;

  /// The same as [SketchDecorationPainter.heavierShare].
  static const double heavierShare = SketchDecorationPainter.heavierShare;
}

int _nextSeed = 0x2453;

/// A part's frame: [child] inside a pencil line drawn as [decoration] says. A new
/// [decoration] (a press, a hover, a choice) moves on a calm spring; at once under
/// Reduce Motion, and at once when the theme moved with it (a new palette,
/// light to dark), so the part keeps the page's timing. Without a [seed]
/// each frame takes its own, kept while it stands.
///
/// ```dart
/// SketchFrame(decoration: SketchDecoration(fill: colors.surface, edge: colors.pencil), child: Padding(padding: const EdgeInsets.all(16), child: content))
/// ```
///
/// {@category Lists and data}
class SketchFrame extends StatefulWidget {
  /// A frame drawn round [child].
  const SketchFrame({
    super.key,
    SketchDecoration? decoration,
    @Deprecated('Use decoration. This was deprecated in sketch_ui 4.1.0.')
    SketchInk? ink,
    this.child,
    this.seed,
    this.spring,
  }) : assert(decoration != null || ink != null, 'decoration is required'),
       decoration = (decoration ?? ink) as SketchDecoration;

  /// What to draw.
  final SketchDecoration decoration;

  /// What to draw.
  @Deprecated('Use decoration. This was deprecated in sketch_ui 4.1.0.')
  SketchInk get ink => decoration;

  /// What stands inside.
  final Widget? child;

  /// The seed its lines are drawn from; its own when null.
  final int? seed;

  /// The spring a change of [decoration] runs on; [SketchMotion.state] when null.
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
  late SketchDecoration _from = widget.decoration;
  late SketchDecoration _to = widget.decoration;
  // The theme the ink was last drawn in: a new ink that comes with a new
  // theme follows the theme's own move, frame by frame, with no spring of
  // its own behind it.
  SketchThemeData? _theme;

  @override
  void didUpdateWidget(SketchFrame old) {
    super.didUpdateWidget(old);
    if (widget.decoration == _to) return;
    _from = SketchDecoration.lerp(_from, _to, _t.value);
    _to = widget.decoration;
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
    final s = widget.spring ?? SketchMotion.of(context).stateSpring;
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
        painter: SketchDecorationPainter(
          decoration: _t.value >= 1
              ? _to
              : SketchDecoration.lerp(_from, _to, _t.value),
          seed: seed,
          textDirection: direction,
          effects: theme.effects,
          pen: theme.pen,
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
///
/// {@category Lists and data}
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
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    return CustomPaint(
      foregroundPainter: _RulePainter(
        color: color,
        side: side,
        width: width,
        seed: seed ?? sketchSeed(side),
        rtl: Directionality.of(context) == TextDirection.rtl,
        roughness: theme.effects.line,
        bowing: theme.effects.bowing,
        pen: theme.pen,
      ),
      child: child,
    );
  }
}

class _RulePainter extends CustomPainter {
  const _RulePainter({
    required this.color,
    required this.side,
    required this.width,
    required this.seed,
    required this.rtl,
    required this.roughness,
    required this.bowing,
    required this.pen,
  });

  final Color color;
  final AxisDirection side;
  final double width;
  final int seed;
  final bool rtl;
  final double roughness;
  final double bowing;
  final SketchPen pen;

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
    // Drawn so its wander leans into the box (the stroke's left hand), its
    // ends on the ruler's line, where a rule beside it (the next pane's
    // header) meets it.
    final middle = size.center(Offset.zero);
    final d = b - a;
    final lean = Offset(-d.dy, d.dx);
    final (from, to) = lean.dx * (middle - a).dx + lean.dy * (middle - a).dy < 0
        ? (b, a)
        : (a, b);
    // Two rules of one seed and different lengths are different lines.
    SketchPencil.stroke(
      p,
      SketchRandom(seed * 31 + (b - a).distance.round()),
      from,
      to,
      // A long rule (a side column's end) sways a little more, so it never
      // reads ruled over a window's height.
      math.max(
            SketchMetrics.maxWobble,
            math.min(2.4, (b - a).distance * 0.004),
          ) *
          roughness,
      0,
      inside: true,
      anchored: true,
      bow: bowing == 0
          ? 0
          : bowing * (b - a).distance * 0.01 * (seed & 1 == 0 ? 1 : -1),
    );
    // The line wanders inside its box, never past where a ruler's would
    // stand: a clip at the box (a list's next row, a scroll's edge) never
    // cuts it flat.
    final across = side == AxisDirection.up || side == AxisDirection.down;
    final at = across ? a.dy : a.dx;
    final outer = at > (across ? size.height : size.width) / 2;
    final bounds = p.getBounds();
    final low = across ? bounds.top : bounds.left;
    final high = across ? bounds.bottom : bounds.right;
    final shift = outer ? math.min(0.0, at - high) : math.max(0.0, at - low);
    pen.draw(
      canvas,
      shift == 0 ? p : p.shift(across ? Offset(0, shift) : Offset(shift, 0)),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
      seed: seed,
    );
  }

  @override
  bool shouldRepaint(_RulePainter old) =>
      old.color != color ||
      old.side != side ||
      old.width != width ||
      old.seed != seed ||
      old.rtl != rtl ||
      old.roughness != roughness ||
      old.bowing != bowing ||
      old.pen != pen;
}

/// Sketch's focus for a part with text: a zigzag scribbled in [color]
/// under [child] (its text), drawn on from their start in about 150 ms
/// when [shown] (whole at once without [SketchEffects.drawOn]), fading when
/// not. Never a ring; never the chosen tab's
/// smooth double rule.
///
/// ```dart
/// SketchScribble(shown: focused, color: colors.accent, child: Text('Save'))
/// ```
///
/// {@category Theme}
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

  /// The text it runs under.
  final Widget child;

  /// Its colour; the theme's accent when null.
  final Color? color;

  /// The seed it is drawn from.
  final int? seed;

  /// How far under the text's box it runs.
  final double gap;

  /// How tall its zigzag is.
  final double band;

  /// Its length; the text's width when null.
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
    final s = SketchMotion.of(context).scribbleSpring;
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

  /// How far round the text colour the zigzag breaks.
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

  /// Where the zigzag runs, under text of [size].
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
///
/// {@category Theme}
class SketchTickPainter extends CustomPainter {
  /// A tick in [color].
  const SketchTickPainter(this.color, {this.seed = 0x7469, this.roughness = 1});

  /// The pencil's colour.
  final Color color;

  /// The seed its strokes are drawn from.
  final int seed;

  /// How much the strokes wobble, 0 to 1: the theme's
  /// [SketchEffects.line].
  final double roughness;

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
      1.2 * roughness,
      0.6 * roughness,
    );
    SketchPencil.stroke(
      p,
      r,
      Offset(w * 0.38, h * 0.8),
      Offset(w * 0.9, h * 0.18),
      1.5 * roughness,
      1.2 * roughness,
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
      old.color != color || old.seed != seed || old.roughness != roughness;
}
