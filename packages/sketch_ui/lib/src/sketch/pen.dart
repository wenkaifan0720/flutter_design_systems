/// Sketch's pen: the tool every drawn line is made with, a pencil by
/// default. A pen sets the line's weight, how its ends taper as pressure
/// eases, the paper's grain breaking it, its colour's strength, a ragged
/// second edge and its dashes.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import 'pencil.dart';

/// The tool a part's line is drawn with: a frame's line, its second pass, a
/// rule. Its [weight] scales every width the parts give (the shape
/// scheme's stroke, a style's side), [taper] thins a stroke's ends as a
/// hand eases off, [grain] breaks the line where the paper's tooth shows
/// through, [opacity] is the colour's strength, [jitter] draws a ragged
/// second edge beside the line, [cap] ends each stroke, and [dash] breaks
/// it into dashes. [pencil] (the default) is Sketch's own.
///
/// A soft pen at width 3 and more fills a dense hatch's gaps: give such a
/// pen a sparser [SketchHatch] beside it.
///
/// ```dart
/// SketchThemeData.light().copyWith(pen: SketchPen.marker)
/// ```
///
/// {@category Theme}
@immutable
class SketchPen with Diagnosticable {
  /// A pen; Sketch's pencil by default.
  const SketchPen({
    this.weight = 1,
    this.taper = 0,
    this.grain = 0,
    this.opacity = 1,
    this.jitter = 0,
    this.cap = StrokeCap.round,
    this.dash,
  });

  /// The look's pencil: every line as given.
  static const SketchPen pencil = SketchPen();

  /// A fine technical pen: a lighter, even line, square ends.
  static const SketchPen fineliner = SketchPen(
    weight: 0.75,
    cap: StrokeCap.butt,
  );

  /// A ballpoint: a little lighter, its ends easing off.
  static const SketchPen ballpoint = SketchPen(
    weight: 0.85,
    taper: 0.45,
    opacity: 0.92,
  );

  /// A felt marker: a broad line, the colour a little see-through.
  static const SketchPen marker = SketchPen(weight: 1.9, opacity: 0.86);

  /// Charcoal: a broad, soft line broken by the paper's tooth, a ragged edge
  /// beside it.
  static const SketchPen charcoal = SketchPen(
    weight: 1.6,
    grain: 0.35,
    opacity: 0.85,
    jitter: 0.8,
  );

  /// A wax crayon: a broad line, a little broken, a ragged edge.
  static const SketchPen crayon = SketchPen(
    weight: 1.5,
    grain: 0.22,
    jitter: 0.5,
  );

  /// Chalk on a board: a broad line much broken by the board's grain.
  static const SketchPen chalk = SketchPen(
    weight: 1.4,
    grain: 0.45,
    opacity: 0.92,
  );

  /// The pens by name, for a picker.
  static const Map<String, SketchPen> pens = {
    'pencil': pencil,
    'fineliner': fineliner,
    'ballpoint': ballpoint,
    'marker': marker,
    'charcoal': charcoal,
    'crayon': crayon,
    'chalk': chalk,
  };

  /// Every line's width, a share of what the part gives: 1 as given, 2
  /// twice as wide.
  final double weight;

  /// How much thinner a stroke's ends run than its middle, 0 to 1: 0 an
  /// even line, 0.5 ends at half its width.
  final double taper;

  /// How much of the line the paper's tooth breaks, 0 to 1: 0 an unbroken
  /// line.
  final double grain;

  /// The colour's strength, 0 to 1: 1 solid.
  final double opacity;

  /// How far a ragged second edge runs beside the line, in pixels: 0 none.
  final double jitter;

  /// How each stroke ends.
  final StrokeCap cap;

  /// Dashes and gaps in turn, in pixels: `[6, 4]` a dashed line, `[1, 3]`
  /// a dotted one; null an unbroken line.
  final List<double>? dash;

  /// This pen with the given values replaced.
  SketchPen copyWith({
    double? weight,
    double? taper,
    double? grain,
    double? opacity,
    double? jitter,
    StrokeCap? cap,
    List<double>? dash,
  }) => SketchPen(
    weight: weight ?? this.weight,
    taper: taper ?? this.taper,
    grain: grain ?? this.grain,
    opacity: opacity ?? this.opacity,
    jitter: jitter ?? this.jitter,
    cap: cap ?? this.cap,
    dash: dash ?? this.dash,
  );

  /// Between [a] and [b] at [t]: the numbers run between them; the cap and
  /// the dashes are [a]'s to the middle, then [b]'s.
  static SketchPen lerp(SketchPen a, SketchPen b, double t) {
    if (identical(a, b) || t <= 0) return a;
    if (t >= 1) return b;
    double n(double x, double y) => x + (y - x) * t;
    return SketchPen(
      weight: n(a.weight, b.weight),
      taper: n(a.taper, b.taper),
      grain: n(a.grain, b.grain),
      opacity: n(a.opacity, b.opacity),
      jitter: n(a.jitter, b.jitter),
      cap: t < 0.5 ? a.cap : b.cap,
      dash: t < 0.5 ? a.dash : b.dash,
    );
  }

  /// Draws [path] with this pen: [paint]'s colour and width as the part
  /// gives them, the pen's weight, taper, grain, strength, edge, cap and
  /// dashes over them; [seed] places the grain's breaks. The [pencil] draws
  /// [path] with [paint] as it is.
  void draw(Canvas canvas, Path path, Paint paint, {int seed = 0}) {
    if (this == pencil) {
      canvas.drawPath(path, paint);
      return;
    }
    final w = paint.strokeWidth * weight;
    var line = path;
    final dashes = dash;
    if (dashes != null && dashes.any((d) => d > 0)) {
      line = dashPath(line, dashes);
    }
    if (grain > 0) line = _grained(line, grain, seed);
    final ink = Paint()
      ..color = paint.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * (1 - taper)
      ..strokeCap = cap
      ..strokeJoin = StrokeJoin.round;
    final faded = opacity < 1;
    if (faded) {
      canvas.saveLayer(
        null,
        Paint()..color = const Color(0xFF000000).withValues(alpha: opacity),
      );
    }
    canvas.drawPath(line, ink);
    if (taper > 0) {
      // Pressure: the middle of each stroke drawn again, wider each time,
      // so its ends run thinner than its middle.
      for (var k = 1; k <= 3; k++) {
        final middle = _middles(line, 0.12 * k * taper);
        canvas.drawPath(
          middle,
          ink..strokeWidth = w * (1 - taper * (1 - k / 3)),
        );
      }
    }
    if (jitter > 0) {
      canvas.drawPath(
        line.shift(Offset(jitter * 0.6, jitter * 0.4)),
        ink
          ..strokeWidth = w * 0.5
          ..color = paint.color.withValues(alpha: paint.color.a * 0.45),
      );
    }
    if (faded) canvas.restore();
  }

  /// [source] broken into [pattern]'s dashes and gaps in turn, along each
  /// of its strokes.
  static Path dashPath(Path source, List<double> pattern) {
    final out = Path();
    if (pattern.isEmpty || !pattern.any((d) => d > 0)) return source;
    for (final metric in source.computeMetrics()) {
      var at = 0.0;
      var i = 0;
      while (at < metric.length) {
        final step = math.max(0.0, pattern[i % pattern.length]);
        if (i.isEven && step > 0) {
          out.addPath(metric.extractPath(at, at + step), Offset.zero);
        }
        at += step;
        i++;
        if (step == 0 && i > pattern.length * 2) break;
      }
    }
    return out;
  }

  // Each stroke of [source] without [share] of its length at either end.
  static Path _middles(Path source, double share) {
    final out = Path();
    for (final metric in source.computeMetrics()) {
      final cut = metric.length * share;
      if (metric.length - 2 * cut <= 0) continue;
      out.addPath(metric.extractPath(cut, metric.length - cut), Offset.zero);
    }
    return out;
  }

  // [source] with short breaks where the paper's tooth shows: pieces 2.5 to
  // 7.5 long, each gap up to three times [grain] of the line's own length.
  static Path _grained(Path source, double grain, int seed) {
    final r = SketchRandom(seed ^ 0x67726e);
    final out = Path();
    for (final metric in source.computeMetrics()) {
      var at = 0.0;
      while (at < metric.length) {
        final piece = 2.5 + r.next() * 5;
        out.addPath(metric.extractPath(at, at + piece), Offset.zero);
        at += piece + grain * (0.8 + r.next() * 2.2);
      }
    }
    return out;
  }

  @override
  bool operator ==(Object other) =>
      other is SketchPen &&
      other.weight == weight &&
      other.taper == taper &&
      other.grain == grain &&
      other.opacity == opacity &&
      other.jitter == jitter &&
      other.cap == cap &&
      listEquals(other.dash, dash);

  @override
  int get hashCode => Object.hash(
    weight,
    taper,
    grain,
    opacity,
    jitter,
    cap,
    dash == null ? null : Object.hashAll(dash!),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('weight', weight, defaultValue: 1))
      ..add(DoubleProperty('taper', taper, defaultValue: 0))
      ..add(DoubleProperty('grain', grain, defaultValue: 0))
      ..add(DoubleProperty('opacity', opacity, defaultValue: 1))
      ..add(DoubleProperty('jitter', jitter, defaultValue: 0))
      ..add(EnumProperty<StrokeCap>('cap', cap, defaultValue: StrokeCap.round))
      ..add(IterableProperty<double>('dash', dash, defaultValue: null));
  }
}
