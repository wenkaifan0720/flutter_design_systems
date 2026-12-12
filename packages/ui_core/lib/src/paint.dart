/// Paint design systems share: an edge lit from one side ([RawLitEdge]), and a
/// pattern of lines, a crosshatch or dots over any shape ([RawPattern],
/// [RawPatternDecoration]).
library;

import 'dart:math' as math;
import 'dart:ui' as ui show Gradient;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// A highlight and a shade along the edge of any [ShapeBorder], lit from
/// [light]: the half of the edge toward the light takes [highlight],
/// the other half [shade], the two meeting across the shape's middle. A
/// bevel's lit rim, a pillow's glint, a pressed well's shadowed lip.
///
/// [light] is directional, so the light comes from the start and the edge
/// mirrors in a right-to-left app. The edge is [width] wide, [inside] the
/// outline or outside it, softened by [blur]. The two colours meet in a hard
/// line, or blend over [spread]. It paints along the outline as given,
/// clipped to it: a concave or self-crossing outline lights as its path
/// runs.
///
/// ```dart
/// const RawLitEdge(
///   highlight: Color(0x99FFFFFF),
///   shade: Color(0x33000000),
///   width: 2,
/// )
/// ```
///
/// {@category Shapes & painting}
@immutable
class RawLitEdge with Diagnosticable {
  /// An edge [width] wide, [highlight] towards [light] and [shade] away.
  const RawLitEdge({
    required this.highlight,
    required this.shade,
    this.width = 1,
    this.blur = 0,
    this.light = AlignmentDirectional.topStart,
    this.inside = true,
    this.spread = 0,
  }) : assert(width >= 0),
       assert(blur >= 0),
       assert(spread >= 0 && spread <= 1);

  /// The colour of the edge toward the light.
  final Color highlight;

  /// The colour of the edge away from it.
  final Color shade;

  /// How wide the edge is, in logical pixels.
  final double width;

  /// How far the edge is softened: a blur radius, as a shadow's.
  final double blur;

  /// Where the light comes from, on the shape's box: its top start (the
  /// top left in a left-to-right app) by default.
  final AlignmentGeometry light;

  /// Whether the edge lies inside the outline (a raised or carved surface) or
  /// outside it (a rim round it).
  final bool inside;

  /// How far [highlight] blends into [shade] where they meet, as a share of
  /// the light's way across the shape's box (from the point [light] names
  /// to the one opposite), centred on its middle: 0 (the default), a hard
  /// line across the middle; 1, a blend the whole way across.
  final double spread;

  /// Paints the edge of [shape] laid out in [rect].
  void paint(
    Canvas canvas,
    Rect rect,
    ShapeBorder shape, {
    TextDirection? textDirection,
  }) {
    if (width <= 0 || rect.isEmpty) return;
    final outline = shape.getOuterPath(rect, textDirection: textDirection);
    final towards = light.resolve(textDirection);
    final from = towards.withinRect(rect);
    final to = Alignment(-towards.x, -towards.y).withinRect(rect);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width * 2
      ..isAntiAlias = true;
    if (from == to) {
      // A light straight ahead lights the whole edge.
      stroke.color = highlight;
    } else {
      stroke.shader = ui.Gradient.linear(
        from,
        to,
        [highlight, highlight, shade, shade],
        spread == 0
            ? const [0, .5, .5, 1]
            : [0, .5 - spread / 2, .5 + spread / 2, 1],
      );
    }
    if (blur > 0) {
      stroke.maskFilter = MaskFilter.blur(
        BlurStyle.normal,
        Shadow.convertRadiusToSigma(blur),
      );
    }
    canvas.save();
    if (inside) {
      canvas.clipPath(outline);
    } else {
      final reach = width * 2 + blur * 3 + 1;
      // Everything round the outline as one even-odd path: a Path.combine
      // difference comes back without its hole on the web.
      canvas.clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(rect.inflate(reach))
          ..addPath(outline, Offset.zero),
      );
    }
    canvas.drawPath(outline, stroke);
    canvas.restore();
  }

  /// Between [a] and [b]: colours, width, blur, light and spread blend;
  /// [inside] switches at the middle. A null side is the other with no
  /// colour.
  static RawLitEdge? lerp(RawLitEdge? a, RawLitEdge? b, double t) {
    if (identical(a, b)) return a;
    if (a == null) return b!._faded(t);
    if (b == null) return a._faded(1 - t);
    return RawLitEdge(
      highlight: Color.lerp(a.highlight, b.highlight, t)!,
      shade: Color.lerp(a.shade, b.shade, t)!,
      width: lerpDouble(a.width, b.width, t)!,
      blur: lerpDouble(a.blur, b.blur, t)!,
      light: AlignmentGeometry.lerp(a.light, b.light, t)!,
      inside: t < .5 ? a.inside : b.inside,
      spread: clampDouble(lerpDouble(a.spread, b.spread, t)!, 0, 1),
    );
  }

  RawLitEdge _faded(double share) => RawLitEdge(
    highlight: highlight.withValues(alpha: highlight.a * share),
    shade: shade.withValues(alpha: shade.a * share),
    width: width,
    blur: blur,
    light: light,
    inside: inside,
    spread: spread,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RawLitEdge &&
          other.highlight == highlight &&
          other.shade == shade &&
          other.width == width &&
          other.blur == blur &&
          other.light == light &&
          other.inside == inside &&
          other.spread == spread;

  @override
  int get hashCode =>
      Object.hash(highlight, shade, width, blur, light, inside, spread);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('highlight', highlight))
      ..add(ColorProperty('shade', shade))
      ..add(DoubleProperty('width', width, defaultValue: 1))
      ..add(DoubleProperty('blur', blur, defaultValue: 0))
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'light',
          light,
          defaultValue: AlignmentDirectional.topStart,
        ),
      )
      ..add(
        FlagProperty(
          'inside',
          value: inside,
          ifFalse: 'outside',
          defaultValue: true,
        ),
      )
      ..add(DoubleProperty('spread', spread, defaultValue: 0));
  }
}

/// What a [RawPattern] draws.
///
/// {@category Shapes & painting}
enum RawPatternKind {
  /// Parallel lines, [RawPattern.pitch] apart.
  lines,

  /// Lines both ways, square to each other: a crosshatch.
  crosshatch,

  /// A grid of dots, [RawPattern.pitch] apart, [RawPattern.weight] across:
  /// a print screen.
  dots,
}

/// Lines, a crosshatch or dots over any area, in [color]: a hatched shadow,
/// a comic's screen, a sketch's shading.
///
/// The lines run at [angle] (radians, clockwise from level in a box whose
/// y grows downward), [pitch] apart, each [weight] wide; dots sit on the
/// same grid, [weight] across. The grid starts at the area's top left
/// corner, so the pattern moves with its shape.
///
/// ```dart
/// const RawPattern(
///   kind: RawPatternKind.lines,
///   color: Color(0xFF111111),
///   weight: 2,
/// )
/// ```
///
/// {@category Shapes & painting}
@immutable
class RawPattern with Diagnosticable {
  /// A pattern of [kind] in [color].
  const RawPattern({
    required this.kind,
    required this.color,
    this.pitch = 6,
    this.angle = math.pi / 4,
    this.weight = 1,
  }) : assert(pitch > 0),
       assert(weight >= 0);

  /// Lines, a crosshatch or dots.
  final RawPatternKind kind;

  /// The lines' or dots' colour.
  final Color color;

  /// How far apart the lines or dots are, centre to centre.
  final double pitch;

  /// The lines' angle, in radians clockwise from level: π/4 runs from the
  /// top left down to the bottom right.
  final double angle;

  /// How wide a line is, or how wide across a dot.
  final double weight;

  /// Paints the pattern inside [area].
  void paint(Canvas canvas, Path area) {
    final bounds = area.getBounds();
    if (bounds.isEmpty || weight <= 0 || color.a == 0) return;
    canvas.save();
    canvas.clipPath(area);
    canvas.translate(bounds.left, bounds.top);
    canvas.rotate(angle);
    // The area's box in the turned frame.
    final cos = math.cos(angle), sin = math.sin(angle);
    var minX = double.infinity, minY = double.infinity;
    var maxX = -double.infinity, maxY = -double.infinity;
    for (final p in [
      Offset.zero,
      Offset(bounds.width, 0),
      Offset(0, bounds.height),
      Offset(bounds.width, bounds.height),
    ]) {
      final x = p.dx * cos + p.dy * sin, y = -p.dx * sin + p.dy * cos;
      minX = math.min(minX, x);
      maxX = math.max(maxX, x);
      minY = math.min(minY, y);
      maxY = math.max(maxY, y);
    }
    final reach = weight;
    double first(double min) => ((min - reach) / pitch).floorToDouble() * pitch;
    final paint = Paint()
      ..color = color
      ..isAntiAlias = true;
    switch (kind) {
      case RawPatternKind.lines:
      case RawPatternKind.crosshatch:
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = weight;
        for (var y = first(minY); y <= maxY + reach; y += pitch) {
          canvas.drawLine(
            Offset(minX - reach, y),
            Offset(maxX + reach, y),
            paint,
          );
        }
        if (kind == RawPatternKind.crosshatch) {
          for (var x = first(minX); x <= maxX + reach; x += pitch) {
            canvas.drawLine(
              Offset(x, minY - reach),
              Offset(x, maxY + reach),
              paint,
            );
          }
        }
      case RawPatternKind.dots:
        for (var y = first(minY); y <= maxY + reach; y += pitch) {
          for (var x = first(minX); x <= maxX + reach; x += pitch) {
            canvas.drawCircle(Offset(x, y), weight / 2, paint);
          }
        }
    }
    canvas.restore();
  }

  /// Between [a] and [b]: colour, pitch, angle and weight blend; [kind]
  /// switches at the middle. A null side is the other with no colour.
  static RawPattern? lerp(RawPattern? a, RawPattern? b, double t) {
    if (identical(a, b)) return a;
    if (a == null) return b!._faded(t);
    if (b == null) return a._faded(1 - t);
    return RawPattern(
      kind: t < .5 ? a.kind : b.kind,
      color: Color.lerp(a.color, b.color, t)!,
      pitch: lerpDouble(a.pitch, b.pitch, t)!,
      angle: lerpDouble(a.angle, b.angle, t)!,
      weight: lerpDouble(a.weight, b.weight, t)!,
    );
  }

  RawPattern _faded(double share) => RawPattern(
    kind: kind,
    color: color.withValues(alpha: color.a * share),
    pitch: pitch,
    angle: angle,
    weight: weight,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RawPattern &&
          other.kind == kind &&
          other.color == color &&
          other.pitch == pitch &&
          other.angle == angle &&
          other.weight == weight;

  @override
  int get hashCode => Object.hash(kind, color, pitch, angle, weight);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<RawPatternKind>('kind', kind))
      ..add(ColorProperty('color', color))
      ..add(DoubleProperty('pitch', pitch, defaultValue: 6))
      ..add(DoubleProperty('angle', angle, defaultValue: math.pi / 4))
      ..add(DoubleProperty('weight', weight, defaultValue: 1));
  }
}

/// A [shape] filled with [color] (when given), then [pattern] over it, then
/// the shape's side: a box decoration for a hatched shadow or a screened
/// surface. It lays out as [shape] does ([padding] is its dimensions) and
/// takes taps inside the outline only.
///
/// ```dart
/// const DecoratedBox(
///   decoration: RawPatternDecoration(
///     pattern: RawPattern(
///       kind: RawPatternKind.dots,
///       color: Color(0xFF222222),
///       pitch: 5,
///       weight: 2,
///     ),
///     color: Color(0xFFFFE066),
///   ),
///   child: SizedBox(width: 120, height: 48),
/// )
/// ```
///
/// {@category Shapes & painting}
@immutable
class RawPatternDecoration extends Decoration {
  /// [shape] filled and patterned.
  const RawPatternDecoration({
    required this.pattern,
    this.shape = const RoundedRectangleBorder(),
    this.color,
  });

  /// What is drawn over the fill.
  final RawPattern pattern;

  /// The outline filled and patterned, its side drawn over both.
  final ShapeBorder shape;

  /// The fill under the pattern; null: none.
  final Color? color;

  @override
  EdgeInsetsGeometry get padding => shape.dimensions;

  @override
  bool get isComplex => true;

  @override
  Path getClipPath(Rect rect, TextDirection textDirection) =>
      shape.getOuterPath(rect, textDirection: textDirection);

  @override
  bool hitTest(Size size, Offset position, {TextDirection? textDirection}) =>
      shape
          .getOuterPath(Offset.zero & size, textDirection: textDirection)
          .contains(position);

  @override
  RawPatternDecoration? lerpFrom(Decoration? a, double t) => switch (a) {
    final RawPatternDecoration a => _lerp(a, this, t),
    _ => null,
  };

  @override
  RawPatternDecoration? lerpTo(Decoration? b, double t) => switch (b) {
    final RawPatternDecoration b => _lerp(this, b, t),
    _ => null,
  };

  static RawPatternDecoration _lerp(
    RawPatternDecoration a,
    RawPatternDecoration b,
    double t,
  ) => RawPatternDecoration(
    pattern: RawPattern.lerp(a.pattern, b.pattern, t)!,
    shape: ShapeBorder.lerp(a.shape, b.shape, t)!,
    color: Color.lerp(a.color, b.color, t),
  );

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) =>
      _PatternPainter(this, onChanged);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RawPatternDecoration &&
          other.pattern == pattern &&
          other.shape == shape &&
          other.color == color;

  @override
  int get hashCode => Object.hash(pattern, shape, color);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawPattern>('pattern', pattern))
      ..add(DiagnosticsProperty<ShapeBorder>('shape', shape))
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}

class _PatternPainter extends BoxPainter {
  _PatternPainter(this._decoration, super.onChanged);

  final RawPatternDecoration _decoration;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final size = configuration.size;
    if (size == null || size.isEmpty) return;
    final rect = offset & size;
    final direction = configuration.textDirection;
    final shape = _decoration.shape;
    final area = shape.getOuterPath(rect, textDirection: direction);
    if (_decoration.color case final color?) {
      canvas.drawPath(area, Paint()..color = color);
    }
    _decoration.pattern.paint(canvas, area);
    shape.paint(canvas, rect, textDirection: direction);
  }
}
