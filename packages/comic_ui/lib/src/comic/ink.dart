// The print's own options, each a value an app sets on the theme: the pen that inks every rim, the screen that tints a
// ground, the plate a part stands on, and how the keyboard's focus shows. Comic's own are the defaults: a technical pen,
// Ben-Day dots, a plate down and to the end, a part that pops.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'package:ui_core/ui_core.dart' show RawPattern, RawPatternKind;

import 'print.dart' show ComicScreenGrid;

/// The kinds of pen [ComicPen] colours with.
enum ComicPenKind {
  /// An even line, the same weight all round: Comic's own.
  technical,

  /// A brush: the line swells along a side and tapers into the corners, as a letterer's sable does.
  brush,

  /// A felt marker: a fuller, round-ended line with a little bleed along its length.
  marker,

  /// A dip nib: thin where the line runs along the nib's edge, thick across it.
  nib,
}

/// How every border, balloon and burst is drawn: the kind of pen and its weight.
///
/// Comic's own is [ComicPen.technical], an even line at the shape scheme's stroke. [weight] sets the line's weight in
/// logical pixels (null: the theme's `shapeScheme.stroke`, 2.5 unless an app sets it); every border and rule follows it in
/// proportion. A brush, a marker and a nib draw any [OutlinedBorder] in their hand; [seed] moves a brush's swells and a
/// marker's bleed, [angle] turns a nib.
///
/// ```dart
/// final theme = ComicThemeData(pen: const ComicPen(kind: ComicPenKind.brush, weight: 3));
/// ```
@immutable
class ComicPen with Diagnosticable {
  /// A pen of [kind] at [weight].
  const ComicPen({
    this.kind = ComicPenKind.technical,
    this.weight,
    this.angle = -math.pi / 12,
    this.seed = 0,
  });

  /// Comic's own: an even line.
  static const ComicPen technical = ComicPen();

  /// A brush at the theme's weight.
  static const ComicPen brush = ComicPen(kind: ComicPenKind.brush);

  /// A felt marker at the theme's weight.
  static const ComicPen marker = ComicPen(kind: ComicPenKind.marker);

  /// A dip nib at the theme's weight.
  static const ComicPen nib = ComicPen(kind: ComicPenKind.nib);

  /// The pen's kind.
  final ComicPenKind kind;

  /// The line's weight in logical pixels; null: the theme's shape scheme's stroke.
  final double? weight;

  /// A nib's edge, in radians from the horizontal: a line running along it is thinnest.
  final double angle;

  /// Moves a brush's swells and a marker's bleed: the same seed, the same line.
  final int seed;

  /// This pen with the named values changed.
  ComicPen copyWith({
    ComicPenKind? kind,
    double? weight,
    double? angle,
    int? seed,
  }) => ComicPen(
    kind: kind ?? this.kind,
    weight: weight ?? this.weight,
    angle: angle ?? this.angle,
    seed: seed ?? this.seed,
  );

  /// Between [a] and [b]: the weight and the nib's angle blend, the kind and the seed switch at the middle.
  static ComicPen lerp(ComicPen a, ComicPen b, double t) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    return ComicPen(
      kind: t < .5 ? a.kind : b.kind,
      weight: a.weight == null || b.weight == null
          ? (t < .5 ? a.weight : b.weight)
          : ui.lerpDouble(a.weight, b.weight, t),
      angle: ui.lerpDouble(a.angle, b.angle, t)!,
      seed: t < .5 ? a.seed : b.seed,
    );
  }

  /// Colours [path] in [color] at [width] (a border's or a rule's own width), as this pen draws: every contour of it, closed
  /// or open. A technical pen strokes it plainly.
  void paintPath(Canvas canvas, Path path, Color color, double width) {
    if (width <= 0 || color.a == 0) return;
    if (kind == ComicPenKind.technical) {
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = width,
      );
      return;
    }
    final ink = Path();
    for (final metric in path.computeMetrics()) {
      _contour(ink, metric, width);
    }
    final opaque = color.a >= 1;
    final paint = Paint()..color = opaque ? color : color.withValues(alpha: 1);
    if (!opaque) {
      canvas.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, color.a));
    }
    canvas.drawPath(ink, paint);
    if (!opaque) canvas.restore();
  }

  // The pen's share of [width] at [u] (0 to 1 along a contour of [length]) running in [direction].
  double _factor(
    double u,
    double length,
    double direction,
    bool closed,
    double phase,
  ) {
    switch (kind) {
      case ComicPenKind.technical:
        return 1;
      case ComicPenKind.brush:
        final swells = math.max(3, (length / 110).round());
        var f =
            .4 +
            1.05 * (.5 - .5 * math.cos(2 * math.pi * (swells * u + phase)));
        if (!closed) {
          final end = math.min(u, 1 - u) / .15;
          f *= math.max(.25, math.min(1.0, end));
        }
        return f;
      case ComicPenKind.marker:
        return 1.2 + .12 * math.sin(2 * math.pi * (u * length / 23 + phase));
      case ComicPenKind.nib:
        return .25 + 1.25 * math.sin(direction - angle).abs();
    }
  }

  void _contour(Path ink, ui.PathMetric metric, double width) {
    final length = metric.length;
    if (length <= 0) return;
    final closed = metric.isClosed;
    final phase = (seed * 0.618034 + metric.contourIndex * 0.371) % 1;
    final n = math.max(8, (length / 1.0).ceil());
    final points = <Offset>[];
    final normals = <Offset>[];
    final halves = <double>[];
    final angles = <double>[];
    final last = closed ? n - 1 : n;
    for (var i = 0; i <= last; i++) {
      final d = length * i / n;
      final tangent = metric.getTangentForOffset(math.min(d, length));
      if (tangent == null) continue;
      final dir = tangent.vector;
      final angle = math.atan2(dir.dy, dir.dx);
      points.add(tangent.position);
      normals.add(Offset(-dir.dy, dir.dx));
      angles.add(angle);
      halves.add(width * _factor(d / length, length, angle, closed, phase) / 2);
    }
    final count = points.length;
    if (count < 2) return;
    Offset left(int i) => points[i] + normals[i] * halves[i];
    Offset right(int i) => points[i] - normals[i] * halves[i];
    final segments = closed ? count : count - 1;
    for (var s = 0; s < segments; s++) {
      final a = s, b = (s + 1) % count;
      _addPolygon(ink, [left(a), left(b), right(b), right(a)]);
    }
    // Round joins where the line turns (a corner), and round ends for an open line.
    for (var i = 0; i < count; i++) {
      final prev = closed ? (i - 1 + count) % count : i - 1;
      final turn = prev < 0
          ? 0.0
          : ((angles[i] - angles[prev] + 3 * math.pi) % (2 * math.pi) - math.pi)
                .abs();
      final end = !closed && (i == 0 || i == count - 1);
      if (turn > .2 || end || (kind == ComicPenKind.marker && i % 6 == 0)) {
        _addDisc(ink, points[i], halves[i]);
      }
    }
  }

  static void _addPolygon(Path into, List<Offset> p) {
    var area = 0.0;
    for (var i = 0; i < p.length; i++) {
      final a = p[i], b = p[(i + 1) % p.length];
      area += a.dx * b.dy - b.dx * a.dy;
    }
    into.addPolygon(area >= 0 ? p : p.reversed.toList(), true);
  }

  static void _addDisc(Path into, Offset c, double r) {
    if (r <= 0) return;
    _addPolygon(into, [
      for (var k = 0; k < 16; k++)
        c + Offset(math.cos(k * math.pi / 8), math.sin(k * math.pi / 8)) * r,
    ]);
  }

  @override
  bool operator ==(Object other) =>
      other is ComicPen &&
      other.kind == kind &&
      other.weight == weight &&
      other.angle == angle &&
      other.seed == seed;

  @override
  int get hashCode => Object.hash(kind, weight, angle, seed);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        EnumProperty<ComicPenKind>(
          'kind',
          kind,
          defaultValue: ComicPenKind.technical,
        ),
      )
      ..add(DoubleProperty('weight', weight, defaultValue: null))
      ..add(DoubleProperty('angle', angle, defaultValue: -math.pi / 12))
      ..add(IntProperty('seed', seed, defaultValue: 0));
  }
}

/// Any [OutlinedBorder] drawn with a [ComicPen]: [border]'s outline and side, drawn in the pen's hand. An app can put
/// one on any shape (a [ShapeDecoration], a style's `shape`); Comic's parts wear one when the theme's pen is not the
/// technical one.
///
/// ```dart
/// DecoratedBox(
///   decoration: ShapeDecoration(
///     shape: ComicPenBorder(
///       border: RoundedRectangleBorder(side: const BorderSide(width: 3), borderRadius: BorderRadius.circular(12)),
///       pen: ComicPen.brush,
///     ),
///   ),
/// )
/// ```
class ComicPenBorder extends OutlinedBorder {
  /// [border] drawn with [pen].
  const ComicPenBorder({required this.border, this.pen = ComicPen.brush})
    : super(side: BorderSide.none);

  /// The outline and its side.
  final OutlinedBorder border;

  /// The pen its side is drawn with.
  final ComicPen pen;

  @override
  BorderSide get side => border.side;

  @override
  EdgeInsetsGeometry get dimensions => border.dimensions;

  @override
  ShapeBorder scale(double t) =>
      ComicPenBorder(border: border.scale(t) as OutlinedBorder, pen: pen);

  @override
  ComicPenBorder copyWith({BorderSide? side}) => ComicPenBorder(
    border: border.copyWith(side: side),
    pen: pen,
  );

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      border.getInnerPath(rect, textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      border.getOuterPath(rect, textDirection: textDirection);

  @override
  bool get preferPaintInterior => border.preferPaintInterior;

  @override
  void paintInterior(
    Canvas canvas,
    Rect rect,
    Paint paint, {
    TextDirection? textDirection,
  }) => border.paintInterior(canvas, rect, paint, textDirection: textDirection);

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is ComicPenBorder) {
      final shape = ShapeBorder.lerp(a.border, border, t);
      return shape is OutlinedBorder
          ? ComicPenBorder(border: shape, pen: ComicPen.lerp(a.pen, pen, t))
          : shape;
    }
    final shape = ShapeBorder.lerp(a, border, t);
    return shape is OutlinedBorder
        ? ComicPenBorder(border: shape, pen: pen)
        : shape;
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    if (b is ComicPenBorder) {
      final shape = ShapeBorder.lerp(border, b.border, t);
      return shape is OutlinedBorder
          ? ComicPenBorder(border: shape, pen: ComicPen.lerp(pen, b.pen, t))
          : shape;
    }
    final shape = ShapeBorder.lerp(border, b, t);
    return shape is OutlinedBorder
        ? ComicPenBorder(border: shape, pen: pen)
        : shape;
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final side = border.side;
    if (side.style == BorderStyle.none || side.width <= 0) return;
    if (pen.kind == ComicPenKind.technical) {
      border.paint(canvas, rect, textDirection: textDirection);
      return;
    }
    // The line's middle: inside the outline by half its width for an inside stroke, on it for a centred one.
    final middle = rect.deflate(-side.width * side.strokeAlign / 2);
    pen.paintPath(
      canvas,
      border
          .copyWith(side: BorderSide.none)
          .getOuterPath(middle, textDirection: textDirection),
      side.color,
      side.width,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ComicPenBorder && other.border == border && other.pen == pen;

  @override
  int get hashCode => Object.hash(border, pen);

  @override
  String toString() => 'ComicPenBorder($border, $pen)';
}

/// How a background is tinted: the dots, lines or flat tone Comic prints a lighter shade in.
///
/// A part asks for a tone in Comic's own dots (a pitch and a dot's radius: 9 and 2.2 for a panel's tint, finer for a
/// chart's), and the theme's screen prints that tone its own way: [ComicDots] as dots at its scale, [ComicLines] and
/// [ComicCrosshatch] as ruled lines of the same weight of colour, [ComicStipple] as scattered dots, [ComicScreen.flat] as a
/// flat tint. Comic's own is `ComicDots()`.
///
/// ```dart
/// final manga = ComicThemeData(screen: const ComicDots(pitch: 5, radius: 1.2));
/// final noir = ComicThemeData(screen: const ComicCrosshatch());
/// ```
@immutable
sealed class ComicScreen with Diagnosticable {
  const ComicScreen();

  /// No screen: a lighter shade is a flat tint of the colour, as strong as the dots it stands for.
  static const ComicScreen flat = ComicFlatScreen();

  /// Prints the tone a part asks for ([pitch] and [radius] of Comic's own dots, rows [rowFactor] of the pitch apart,
  /// [staggered] half a pitch) in [color] over [rect], on whole device pixels at [dpr].
  void paint(
    Canvas canvas,
    Rect rect,
    Color color, {
    double dpr = 1,
    double pitch = 9,
    double radius = 2.2,
    bool staggered = true,
    double rowFactor = .5,
  });

  /// [paint] inside [area] only.
  void paintPath(
    Canvas canvas,
    Path area,
    Color color, {
    double dpr = 1,
    double pitch = 9,
    double radius = 2.2,
    bool staggered = true,
    double rowFactor = .5,
  }) {
    canvas
      ..save()
      ..clipPath(area);
    paint(
      canvas,
      area.getBounds(),
      color,
      dpr: dpr,
      pitch: pitch,
      radius: radius,
      staggered: staggered,
      rowFactor: rowFactor,
    );
    canvas.restore();
  }

  /// How much of the background the tone a part asks for covers, 0 to 1: a dot's area over its cell's.
  static double coverage(double pitch, double radius, double rowFactor) =>
      math.min(
        .95,
        math.pi * radius * radius / math.max(1e-6, pitch * pitch * rowFactor),
      );

  /// Between [a] and [b]: two screens of one kind blend, two kinds switch at the middle.
  static ComicScreen lerp(ComicScreen a, ComicScreen b, double t) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    return switch ((a, b)) {
      (final ComicDots x, final ComicDots y) => ComicDots(
        pitch: ui.lerpDouble(x.pitch, y.pitch, t)!,
        radius: ui.lerpDouble(x.radius, y.radius, t)!,
        staggered: t < .5 ? x.staggered : y.staggered,
      ),
      (final ComicLines x, final ComicLines y) => ComicLines(
        pitch: ui.lerpDouble(x.pitch, y.pitch, t)!,
        angle: ui.lerpDouble(x.angle, y.angle, t)!,
        weight: x.weight == null || y.weight == null
            ? (t < .5 ? x.weight : y.weight)
            : ui.lerpDouble(x.weight, y.weight, t),
      ),
      (final ComicCrosshatch x, final ComicCrosshatch y) => ComicCrosshatch(
        pitch: ui.lerpDouble(x.pitch, y.pitch, t)!,
        angle: ui.lerpDouble(x.angle, y.angle, t)!,
        weight: x.weight == null || y.weight == null
            ? (t < .5 ? x.weight : y.weight)
            : ui.lerpDouble(x.weight, y.weight, t),
      ),
      _ => t < .5 ? a : b,
    };
  }
}

/// Ben-Day dots: Comic's own screen. [pitch] and [radius] are its scale against Comic's own (9 and 2.2): a finer screen
/// keeps every part's tone with smaller dots closer together.
class ComicDots extends ComicScreen {
  /// Dots at [pitch] apart and [radius] in size, rows [staggered] half a pitch.
  const ComicDots({this.pitch = 9, this.radius = 2.2, this.staggered = true});

  /// The distance between dots, for a panel's tint (9: Comic's own).
  final double pitch;

  /// A dot's radius, for a panel's tint (2.2: Comic's own).
  final double radius;

  /// Whether every other row stands half a pitch along.
  final bool staggered;

  @override
  void paint(
    Canvas canvas,
    Rect rect,
    Color color, {
    double dpr = 1,
    double pitch = 9,
    double radius = 2.2,
    bool staggered = true,
    double rowFactor = .5,
  }) => ComicScreenGrid(
    pitch * (this.pitch / 9),
    radius * (this.radius / 2.2),
    dpr,
    staggered: staggered && this.staggered,
    rowFactor: rowFactor,
  ).paint(canvas, rect, color);

  @override
  bool operator ==(Object other) =>
      other is ComicDots &&
      other.pitch == pitch &&
      other.radius == radius &&
      other.staggered == staggered;

  @override
  int get hashCode => Object.hash(ComicDots, pitch, radius, staggered);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('pitch', pitch, defaultValue: 9))
      ..add(DoubleProperty('radius', radius, defaultValue: 2.2))
      ..add(
        FlagProperty(
          'staggered',
          value: staggered,
          ifFalse: 'staggered: false',
        ),
      );
  }
}

/// A line screen: parallel rules at [pitch] apart and [angle] from the horizontal, each as heavy as the tone a part asks
/// for (or [weight], given).
class ComicLines extends ComicScreen {
  /// Rules [pitch] apart at [angle].
  const ComicLines({this.pitch = 6, this.angle = math.pi / 4, this.weight});

  /// The distance between rules for a panel's tint; a part's finer tone keeps the proportion.
  final double pitch;

  /// The rules' angle from the horizontal, in radians.
  final double angle;

  /// Every rule's weight; null: as heavy as the tone a part asks for.
  final double? weight;

  @override
  void paint(
    Canvas canvas,
    Rect rect,
    Color color, {
    double dpr = 1,
    double pitch = 9,
    double radius = 2.2,
    bool staggered = true,
    double rowFactor = .5,
  }) {
    final step = pitch * this.pitch / 9;
    final w = weight ?? ComicScreen.coverage(pitch, radius, rowFactor) * step;
    RawPattern(
      kind: RawPatternKind.lines,
      color: color,
      pitch: step,
      angle: angle,
      weight: math.min(w, step),
    ).paint(canvas, Path()..addRect(rect));
  }

  @override
  bool operator ==(Object other) =>
      other is ComicLines &&
      other.pitch == pitch &&
      other.angle == angle &&
      other.weight == weight;

  @override
  int get hashCode => Object.hash(ComicLines, pitch, angle, weight);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('pitch', pitch, defaultValue: 6))
      ..add(DoubleProperty('angle', angle, defaultValue: math.pi / 4))
      ..add(DoubleProperty('weight', weight, defaultValue: null));
  }
}

/// Crosshatching: two line screens crossed, [angle] and a right angle from it, together as heavy as the tone a part asks
/// for (or each rule [weight], given).
class ComicCrosshatch extends ComicScreen {
  /// Two sets of rules [pitch] apart, crossed at [angle].
  const ComicCrosshatch({
    this.pitch = 7,
    this.angle = math.pi / 4,
    this.weight,
  });

  /// The distance between rules for a panel's tint.
  final double pitch;

  /// The first set's angle from the horizontal, in radians; the second crosses it.
  final double angle;

  /// Every rule's weight; null: the two sets as heavy together as the tone a part asks for.
  final double? weight;

  @override
  void paint(
    Canvas canvas,
    Rect rect,
    Color color, {
    double dpr = 1,
    double pitch = 9,
    double radius = 2.2,
    bool staggered = true,
    double rowFactor = .5,
  }) {
    final step = pitch * this.pitch / 9;
    final c = ComicScreen.coverage(pitch, radius, rowFactor);
    // Two sets cover 1 - (1 - f)^2 of the ground: each set's share for the tone asked.
    final w = weight ?? (1 - math.sqrt(1 - c)) * step;
    RawPattern(
      kind: RawPatternKind.crosshatch,
      color: color,
      pitch: step,
      angle: angle,
      weight: math.min(w, step),
    ).paint(canvas, Path()..addRect(rect));
  }

  @override
  bool operator ==(Object other) =>
      other is ComicCrosshatch &&
      other.pitch == pitch &&
      other.angle == angle &&
      other.weight == weight;

  @override
  int get hashCode => Object.hash(ComicCrosshatch, pitch, angle, weight);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('pitch', pitch, defaultValue: 7))
      ..add(DoubleProperty('angle', angle, defaultValue: math.pi / 4))
      ..add(DoubleProperty('weight', weight, defaultValue: null));
  }
}

/// Stipple: dots of one size scattered by hand, as many as the tone a part asks for. [seed] moves them.
class ComicStipple extends ComicScreen {
  /// Dots of [radius], scattered by [seed].
  const ComicStipple({this.radius = 1.1, this.seed = 0});

  /// Each dot's radius.
  final double radius;

  /// Moves the dots: the same seed, the same scatter.
  final int seed;

  @override
  void paint(
    Canvas canvas,
    Rect rect,
    Color color, {
    double dpr = 1,
    double pitch = 9,
    double radius = 2.2,
    bool staggered = true,
    double rowFactor = .5,
  }) {
    if (rect.isEmpty || color.a == 0) return;
    final c = ComicScreen.coverage(pitch, radius, rowFactor);
    final count =
        (c * rect.width * rect.height / (math.pi * this.radius * this.radius))
            .round();
    final random = math.Random(seed);
    final points = Float32List(count * 2);
    for (var i = 0; i < count; i++) {
      points[2 * i] = rect.left + random.nextDouble() * rect.width;
      points[2 * i + 1] = rect.top + random.nextDouble() * rect.height;
    }
    canvas
      ..save()
      ..clipRect(rect)
      ..drawRawPoints(
        ui.PointMode.points,
        points,
        Paint()
          ..color = color
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 2 * this.radius,
      )
      ..restore();
  }

  @override
  bool operator ==(Object other) =>
      other is ComicStipple && other.radius == radius && other.seed == seed;

  @override
  int get hashCode => Object.hash(ComicStipple, radius, seed);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('radius', radius, defaultValue: 1.1))
      ..add(IntProperty('seed', seed, defaultValue: 0));
  }
}

/// No screen ([ComicScreen.flat]): a lighter shade is a flat tint of the colour, as strong as the dots it stands for.
class ComicFlatScreen extends ComicScreen {
  /// The flat tint.
  const ComicFlatScreen();

  @override
  void paint(
    Canvas canvas,
    Rect rect,
    Color color, {
    double dpr = 1,
    double pitch = 9,
    double radius = 2.2,
    bool staggered = true,
    double rowFactor = .5,
  }) {
    if (rect.isEmpty || color.a == 0) return;
    canvas.drawRect(
      rect,
      Paint()
        ..color = color.withValues(
          alpha: color.a * ComicScreen.coverage(pitch, radius, rowFactor),
        ),
    );
  }

  @override
  bool operator ==(Object other) => other is ComicFlatScreen;

  @override
  int get hashCode => (ComicFlatScreen).hashCode;
}

/// The plate a part stands on and how it is printed: [toward] where the plate falls from the part (down and to the end:
/// Comic's own, mirrored right to left), [depth] how far (null: the theme's `shapeScheme.depth`; 0, no plate), [plate]
/// its colour (null: the line that reads on any background), [misregister] how far a part's colour plate stands off its line (a
/// cheap press's slip; none by default), and [focusColor] the colour a focused part's print takes where the plate's would not
/// show (null: Comic's pick for the background).
///
/// ```dart
/// final pulp = ComicThemeData(print: const ComicPrint(depth: 1.4, misregister: Offset(1.5, -1)));
/// ```
@immutable
class ComicPrint with Diagnosticable {
  /// The plate as given.
  const ComicPrint({
    this.toward = AlignmentDirectional.bottomEnd,
    this.depth,
    this.plate,
    this.misregister = Offset.zero,
    this.focusColor,
  });

  /// Where the plate falls from the part: x along the line (end positive), y down.
  final AlignmentDirectional toward;

  /// How far the plate stands off, as a share of Comic's own; null: the theme's shape scheme's depth.
  final double? depth;

  /// The plate's colour; null: the line that reads on any background (`colors.nightLine`).
  final Color? plate;

  /// How far a part's colour stands off its line, in logical pixels (x toward the end).
  final Offset misregister;

  /// A focused part's print colour; null: Comic's pick for the background it stands on.
  final Color? focusColor;

  /// The offset [amount] of plate falls at, in [direction].
  Offset step(double amount, TextDirection direction) => Offset(
    toward.start * amount * (direction == TextDirection.rtl ? -1 : 1),
    toward.y * amount,
  );

  /// This print with the named values changed.
  ComicPrint copyWith({
    AlignmentDirectional? toward,
    double? depth,
    Color? plate,
    Offset? misregister,
    Color? focusColor,
  }) => ComicPrint(
    toward: toward ?? this.toward,
    depth: depth ?? this.depth,
    plate: plate ?? this.plate,
    misregister: misregister ?? this.misregister,
    focusColor: focusColor ?? this.focusColor,
  );

  /// Between [a] and [b].
  static ComicPrint lerp(ComicPrint a, ComicPrint b, double t) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    return ComicPrint(
      toward: AlignmentDirectional.lerp(a.toward, b.toward, t)!,
      depth: a.depth == null || b.depth == null
          ? (t < .5 ? a.depth : b.depth)
          : ui.lerpDouble(a.depth, b.depth, t),
      plate: Color.lerp(a.plate, b.plate, t),
      misregister: Offset.lerp(a.misregister, b.misregister, t)!,
      focusColor: Color.lerp(a.focusColor, b.focusColor, t),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ComicPrint &&
      other.toward == toward &&
      other.depth == depth &&
      other.plate == plate &&
      other.misregister == misregister &&
      other.focusColor == focusColor;

  @override
  int get hashCode =>
      Object.hash(toward, depth, plate, misregister, focusColor);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<AlignmentDirectional>(
          'toward',
          toward,
          defaultValue: AlignmentDirectional.bottomEnd,
        ),
      )
      ..add(DoubleProperty('depth', depth, defaultValue: null))
      ..add(ColorProperty('plate', plate, defaultValue: null))
      ..add(
        DiagnosticsProperty<Offset>(
          'misregister',
          misregister,
          defaultValue: Offset.zero,
        ),
      )
      ..add(ColorProperty('focusColor', focusColor, defaultValue: null));
  }
}

/// How a part shows the keyboard's focus.
enum ComicFocusForm {
  /// It pops: lifts toward the start and the head off a hard print of its outline. Comic's own.
  pop,

  /// A ring of the focus colour round it, a gap away, the part where it stands.
  ring,
}

/// [decoration] as the theme colours it: its border in [pen]'s hand and its colour [misregister] off its line. With Comic's
/// own (a technical pen, no slip) it is [decoration] itself.
Decoration comicPenDecoration(
  Decoration decoration,
  ComicPen pen,
  Offset misregister,
  TextDirection direction,
) {
  if (decoration is! ShapeDecoration) return decoration;
  final shape = decoration.shape;
  final penned =
      pen.kind != ComicPenKind.technical &&
      shape is OutlinedBorder &&
      shape is! ComicPenBorder &&
      shape.side.style != BorderStyle.none &&
      shape.side.width > 0;
  if (!penned && misregister == Offset.zero) return decoration;
  final inked = penned
      ? ShapeDecoration(
          color: decoration.color,
          gradient: decoration.gradient,
          image: decoration.image,
          shadows: decoration.shadows,
          shape: ComicPenBorder(border: shape, pen: pen),
        )
      : decoration;
  if (misregister == Offset.zero ||
      (decoration.color == null && decoration.gradient == null)) {
    return inked;
  }
  return _Misregistered(
    inked,
    Offset(
      direction == TextDirection.rtl ? -misregister.dx : misregister.dx,
      misregister.dy,
    ),
  );
}

// A shape decoration whose colour plate stands [slip] off its line: the fill painted shifted, the rim where it was.
class _Misregistered extends Decoration {
  const _Misregistered(this.decoration, this.slip);
  final ShapeDecoration decoration;
  final Offset slip;

  @override
  EdgeInsetsGeometry get padding => decoration.padding;

  @override
  bool hitTest(Size size, Offset position, {TextDirection? textDirection}) =>
      decoration.hitTest(size, position, textDirection: textDirection);

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) =>
      _MisregisteredPainter(this, onChanged);

  @override
  bool operator ==(Object other) =>
      other is _Misregistered &&
      other.decoration == decoration &&
      other.slip == slip;

  @override
  int get hashCode => Object.hash(decoration, slip);
}

class _MisregisteredPainter extends BoxPainter {
  _MisregisteredPainter(this._d, super.onChanged)
    : _fill = ShapeDecoration(
        color: _d.decoration.color,
        gradient: _d.decoration.gradient,
        image: _d.decoration.image,
        shadows: _d.decoration.shadows,
        shape: (_d.decoration.shape is OutlinedBorder)
            ? (_d.decoration.shape as OutlinedBorder).copyWith(
                side: BorderSide.none,
              )
            : _d.decoration.shape,
      ).createBoxPainter(onChanged);
  final _Misregistered _d;
  final BoxPainter _fill;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    _fill.paint(canvas, offset + _d.slip, configuration);
    final size = configuration.size;
    if (size == null) return;
    _d.decoration.shape.paint(
      canvas,
      offset & size,
      textDirection: configuration.textDirection,
    );
  }

  @override
  void dispose() {
    _fill.dispose();
    super.dispose();
  }
}
