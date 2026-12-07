/// Sketch's hatching: how a patch is filled with strokes (a status tag's
/// band, an on switch's track, a progress bar's value, the keyboard's focus
/// inside a small control, a drawn shadow).
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import 'pen.dart';
import 'pencil.dart';

/// The strokes a [SketchHatch] fills a patch with.
///
/// {@category Theme}
enum SketchHatchPattern {
  /// Parallel strokes: the look's.
  hachure,

  /// Parallel strokes crossed by a second set on the other diagonal.
  crossHatch,

  /// Rows of one zigzag line each, as a hand scribbles a patch in.
  zigzag,

  /// Dots in staggered rows.
  dots,

  /// Parallel strokes, each broken into dashes.
  dashed,

  /// A flat tint of the hatch's colour, no strokes.
  solid,
}

/// How hatching fills a patch: its [pattern], its strokes' [spacing] and
/// [weight] (each a share of the patch's own, 1 as Sketch draws it), and
/// the [angle] its strokes run at. [dense] is the look's; [sparse] and
/// [flat] are the 0.3 choices.
///
/// ```dart
/// SketchThemeData.light().copyWith(effects: SketchEffects.full.copyWith(hatch: const SketchHatch(pattern: SketchHatchPattern.crossHatch, spacing: 1.4)))
/// ```
///
/// {@category Theme}
@immutable
class SketchHatch with Diagnosticable {
  /// A hatch; the look's ([dense]) by default.
  const SketchHatch({
    this.pattern = SketchHatchPattern.hachure,
    this.spacing = 1,
    this.angle = 45,
    this.weight = 1,
  });

  /// Pencil strokes 3.6 apart: the look's.
  static const SketchHatch dense = SketchHatch();

  /// Strokes twice as far apart.
  static const SketchHatch sparse = SketchHatch(spacing: 2);

  /// A flat tint of the hatch's colour, no strokes.
  static const SketchHatch flat = SketchHatch(
    pattern: SketchHatchPattern.solid,
  );

  /// The strokes the patch is filled with.
  final SketchHatchPattern pattern;

  /// How far apart the strokes stand, a share of each patch's own gap (3.6
  /// on a tag's band, 3 on a progress bar's value): 2 twice as far.
  final double spacing;

  /// The angle the strokes rise at, in degrees from the inline axis: 45 the
  /// look's, 90 upright, 0 along the line. The keyboard's focus hatch runs
  /// on the mirror of it.
  final double angle;

  /// The strokes' width, a share of each patch's own (1.1 on a tag's band).
  final double weight;

  /// This hatch with the given values replaced.
  SketchHatch copyWith({
    SketchHatchPattern? pattern,
    double? spacing,
    double? angle,
    double? weight,
  }) => SketchHatch(
    pattern: pattern ?? this.pattern,
    spacing: spacing ?? this.spacing,
    angle: angle ?? this.angle,
    weight: weight ?? this.weight,
  );

  /// Between [a] and [b] at [t]: the numbers run between them; the pattern
  /// is [a]'s to the middle, then [b]'s.
  static SketchHatch lerp(SketchHatch a, SketchHatch b, double t) {
    if (identical(a, b) || t <= 0) return a;
    if (t >= 1) return b;
    return SketchHatch(
      pattern: t < 0.5 ? a.pattern : b.pattern,
      spacing: a.spacing + (b.spacing - a.spacing) * t,
      angle: a.angle + (b.angle - a.angle) * t,
      weight: a.weight + (b.weight - a.weight) * t,
    );
  }

  /// Draws this hatch's strokes over [rect] (clip it to the patch first):
  /// [gap] apart and [width] wide before [spacing] and [weight], in
  /// [color], each stroke wobbling by up to [wobble], from [seed]. With
  /// [falling] they run on the other diagonal. A [SketchHatchPattern.solid]
  /// hatch draws nothing here: each patch lays its own tint.
  void paint(
    Canvas canvas,
    Rect rect, {
    required int seed,
    required double gap,
    required double width,
    required Color color,
    double wobble = 0.45,
    bool falling = false,
  }) {
    if (pattern == SketchHatchPattern.solid || rect.isEmpty) return;
    final g = gap * spacing;
    if (!(g > 0)) return;
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width * weight
      ..strokeCap = StrokeCap.round;
    canvas.save();
    if (falling) {
      canvas
        ..translate(rect.left + rect.right, 0)
        ..scale(-1, 1);
    }
    var area = rect;
    final turn = (45 - angle) * math.pi / 180;
    if (turn != 0 || pattern == SketchHatchPattern.zigzag) {
      // Turned about the patch's middle, over a square its diagonal wide,
      // so the strokes still reach every corner.
      final c = rect.center;
      final side = math.sqrt(
        rect.width * rect.width + rect.height * rect.height,
      );
      canvas
        ..translate(c.dx, c.dy)
        ..rotate(
          turn - (pattern == SketchHatchPattern.zigzag ? math.pi / 4 : 0),
        )
        ..translate(-c.dx, -c.dy);
      area = Rect.fromCenter(center: c, width: side, height: side);
    }
    switch (pattern) {
      case SketchHatchPattern.hachure:
        canvas.drawPath(
          SketchPencil.hatch(seed, area, gap: g, wobble: wobble),
          pen,
        );
      case SketchHatchPattern.crossHatch:
        canvas.drawPath(
          SketchPencil.hatch(seed, area, gap: g, wobble: wobble),
          pen,
        );
        canvas
          ..save()
          ..translate(area.left + area.right, 0)
          ..scale(-1, 1)
          ..drawPath(
            SketchPencil.hatch(seed ^ 0x2c1b3c6d, area, gap: g, wobble: wobble),
            pen,
          )
          ..restore();
      case SketchHatchPattern.zigzag:
        canvas.drawPath(_zigzag(seed, area, g, wobble), pen);
      case SketchHatchPattern.dots:
        canvas.drawPath(
          _dots(seed, area, g, width * weight, wobble),
          Paint()..color = color,
        );
      case SketchHatchPattern.dashed:
        canvas.drawPath(
          SketchPen.dashPath(
            SketchPencil.hatch(seed, area, gap: g, wobble: wobble),
            [g * 1.2, g * 0.9],
          ),
          pen,
        );
      case SketchHatchPattern.solid:
        break;
    }
    canvas.restore();
  }

  // Rows [g] * 1.6 apart, each one zigzag line whose teeth stand [g] apart.
  static Path _zigzag(int seed, Rect rect, double g, double wobble) {
    final r = SketchRandom(seed);
    final p = Path();
    final rise = g * 0.8;
    for (var y = rect.top + rise; y < rect.bottom + rise; y += g * 1.6) {
      var x = rect.left - g;
      var up = true;
      var from = Offset(x, y);
      while (x < rect.right + g) {
        x += g;
        final to = Offset(x, up ? y - rise : y);
        SketchPencil.stroke(p, r, from, to, wobble, 0, hand: false);
        from = to;
        up = !up;
      }
    }
    return p;
  }

  // Dots [g] apart in rows, each row half a step along from the last, each
  // dot moved a little by the hand.
  static Path _dots(
    int seed,
    Rect rect,
    double g,
    double width,
    double wobble,
  ) {
    final r = SketchRandom(seed);
    final p = Path();
    // As much ink as a stroke [width] wide every [g] would lay: a dotted
    // patch keeps a hatched one's tone.
    final radius = math.sqrt(width * g / math.pi);
    var row = 0;
    for (var y = rect.top + g / 2; y < rect.bottom; y += g) {
      final start = rect.left + (row.isOdd ? g : g / 2);
      for (var x = start; x < rect.right; x += g) {
        final at = Offset(
          x + (r.next() - 0.5) * wobble,
          y + (r.next() - 0.5) * wobble,
        );
        p.addOval(Rect.fromCircle(center: at, radius: radius));
      }
      row++;
    }
    return p;
  }

  @override
  bool operator ==(Object other) =>
      other is SketchHatch &&
      other.pattern == pattern &&
      other.spacing == spacing &&
      other.angle == angle &&
      other.weight == weight;

  @override
  int get hashCode => Object.hash(pattern, spacing, angle, weight);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        EnumProperty<SketchHatchPattern>(
          'pattern',
          pattern,
          defaultValue: SketchHatchPattern.hachure,
        ),
      )
      ..add(DoubleProperty('spacing', spacing, defaultValue: 1))
      ..add(DoubleProperty('angle', angle, defaultValue: 45))
      ..add(DoubleProperty('weight', weight, defaultValue: 1));
  }
}
