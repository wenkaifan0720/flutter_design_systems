/// Sketch's paper: the sheet a page is drawn on, plain by default, or
/// ruled, squared, dotted or an image of the app's own.
library;

import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// The kinds of [SketchPaper].
///
/// {@category Theme}
enum SketchPaperKind {
  /// Paper alone.
  plain,

  /// Lines across, a margin line down the inline start.
  ruled,

  /// Squares.
  grid,

  /// A dot at every crossing of a grid.
  dots,

  /// An image of the app's own, tiled.
  image,
}

/// The sheet a page ([SketchScreen]) is drawn on: [plain] (the look's),
/// [SketchPaper.ruled], [SketchPaper.grid], [SketchPaper.dots] or
/// [SketchPaper.image]. A [Decoration]: its [color] is the paper's own, its
/// [lineColor] the printed lines' and its [marginColor] a ruled sheet's
/// margin line; each left null takes the theme's ([SketchColors.paper],
/// [SketchColors.hairline], [SketchColors.danger] at half strength). The
/// printed lines are a machine's, straight; the parts on them are drawn by
/// hand.
///
/// ```dart
/// SketchThemeData.light().copyWith(paper: const SketchPaper.ruled(gap: 28, margin: 64))
/// ```
///
/// {@category Theme}
@immutable
class SketchPaper extends Decoration {
  const SketchPaper._(
    this.kind, {
    this.gap = 24,
    this.margin,
    this.lineWidth = 1,
    this.color,
    this.lineColor,
    this.marginColor,
    this.image,
  });

  /// Paper alone: the look's.
  static const SketchPaper plain = SketchPaper._(SketchPaperKind.plain);

  /// Lines across [gap] apart and, with a [margin], a line down the inline
  /// start that far in.
  const SketchPaper.ruled({
    double gap = 28,
    double? margin = 64,
    double lineWidth = 1,
    Color? color,
    Color? lineColor,
    Color? marginColor,
  }) : this._(
         SketchPaperKind.ruled,
         gap: gap,
         margin: margin,
         lineWidth: lineWidth,
         color: color,
         lineColor: lineColor,
         marginColor: marginColor,
       );

  /// Squares [gap] across.
  const SketchPaper.grid({
    double gap = 20,
    double lineWidth = 1,
    Color? color,
    Color? lineColor,
  }) : this._(
         SketchPaperKind.grid,
         gap: gap,
         lineWidth: lineWidth,
         color: color,
         lineColor: lineColor,
       );

  /// A dot every [gap] across and down.
  const SketchPaper.dots({
    double gap = 20,
    double lineWidth = 1,
    Color? color,
    Color? lineColor,
  }) : this._(
         SketchPaperKind.dots,
         gap: gap,
         lineWidth: lineWidth,
         color: color,
         lineColor: lineColor,
       );

  /// [image] over the paper's [color] (kraft, a board, a photo of a page).
  const SketchPaper.image(DecorationImage image, {Color? color})
    : this._(SketchPaperKind.image, image: image, color: color);

  /// Which sheet it is.
  final SketchPaperKind kind;

  /// How far apart the lines or the dots stand.
  final double gap;

  /// How far in from the inline start a ruled sheet's margin line stands;
  /// null draws none. A [SketchScreen]'s body starts a gap past it.
  final double? margin;

  /// The printed lines' width (a dot's is twice it across).
  final double lineWidth;

  /// The paper; null takes [SketchColors.paper].
  final Color? color;

  /// The printed lines and dots; null takes [SketchColors.hairline].
  final Color? lineColor;

  /// A ruled sheet's margin line; null takes [SketchColors.danger] at half
  /// strength.
  final Color? marginColor;

  /// An [SketchPaper.image] sheet's image.
  final DecorationImage? image;

  /// Whether it is paper alone.
  bool get isPlain => kind == SketchPaperKind.plain;

  /// This sheet with each colour left null given: [paper], [line] and
  /// [margin].
  SketchPaper resolve({
    required Color paper,
    required Color line,
    required Color margin,
  }) => SketchPaper._(
    kind,
    gap: gap,
    margin: this.margin,
    lineWidth: lineWidth,
    color: color ?? paper,
    lineColor: lineColor ?? line,
    marginColor: marginColor ?? margin,
    image: image,
  );

  /// Between [a] and [b] at [t]: the gaps, widths and colours run between
  /// sheets of one kind; else [a]'s to the middle, then [b]'s.
  static SketchPaper lerp(SketchPaper a, SketchPaper b, double t) {
    if (identical(a, b) || t <= 0) return a;
    if (t >= 1) return b;
    if (a.kind != b.kind || a.image != b.image) return t < 0.5 ? a : b;
    double n(double x, double y) => x + (y - x) * t;
    final ma = a.margin;
    final mb = b.margin;
    return SketchPaper._(
      a.kind,
      gap: n(a.gap, b.gap),
      margin: ma == null || mb == null ? (t < 0.5 ? ma : mb) : n(ma, mb),
      lineWidth: n(a.lineWidth, b.lineWidth),
      color: Color.lerp(a.color, b.color, t),
      lineColor: Color.lerp(a.lineColor, b.lineColor, t),
      marginColor: Color.lerp(a.marginColor, b.marginColor, t),
      image: a.image,
    );
  }

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) =>
      _PaperPainter(this, onChanged);

  @override
  bool operator ==(Object other) =>
      other is SketchPaper &&
      other.kind == kind &&
      other.gap == gap &&
      other.margin == margin &&
      other.lineWidth == lineWidth &&
      other.color == color &&
      other.lineColor == lineColor &&
      other.marginColor == marginColor &&
      other.image == image;

  @override
  int get hashCode => Object.hash(
    kind,
    gap,
    margin,
    lineWidth,
    color,
    lineColor,
    marginColor,
    image,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<SketchPaperKind>('kind', kind))
      ..add(DoubleProperty('gap', gap))
      ..add(DoubleProperty('margin', margin, defaultValue: null))
      ..add(DoubleProperty('lineWidth', lineWidth, defaultValue: 1))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(ColorProperty('lineColor', lineColor, defaultValue: null))
      ..add(ColorProperty('marginColor', marginColor, defaultValue: null));
  }
}

class _PaperPainter extends BoxPainter {
  _PaperPainter(this.paper, super.onChanged);

  final SketchPaper paper;
  DecorationImagePainter? _image;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final size = configuration.size;
    if (size == null || size.isEmpty) return;
    final rect = offset & size;
    final ground = paper.color;
    if (ground != null) canvas.drawRect(rect, Paint()..color = ground);
    final gap = paper.gap;
    final ink = paper.lineColor;
    switch (paper.kind) {
      case SketchPaperKind.plain:
        return;
      case SketchPaperKind.image:
        final image = paper.image;
        if (image == null) return;
        _image ??= image.createPainter(onChanged ?? () {});
        _image!.paint(canvas, rect, null, configuration);
        return;
      case SketchPaperKind.ruled:
      case SketchPaperKind.grid:
      case SketchPaperKind.dots:
        break;
    }
    if (ink == null || !(gap > 0)) return;
    final line = Paint()
      ..color = ink
      ..strokeWidth = paper.lineWidth;
    canvas
      ..save()
      ..clipRect(rect);
    // Lines on the half pixel, so a 1 px line lands on one row.
    double on(double v) => v.floorToDouble() + 0.5;
    switch (paper.kind) {
      case SketchPaperKind.ruled:
        for (var y = rect.top + gap * 2; y < rect.bottom; y += gap) {
          canvas.drawLine(
            Offset(rect.left, on(y)),
            Offset(rect.right, on(y)),
            line,
          );
        }
        final margin = paper.margin;
        final edge = paper.marginColor;
        if (margin != null && edge != null) {
          final x = configuration.textDirection == TextDirection.rtl
              ? rect.right - margin
              : rect.left + margin;
          canvas.drawLine(
            Offset(on(x), rect.top),
            Offset(on(x), rect.bottom),
            line..color = edge,
          );
        }
      case SketchPaperKind.grid:
        for (var y = rect.top + gap; y < rect.bottom; y += gap) {
          canvas.drawLine(
            Offset(rect.left, on(y)),
            Offset(rect.right, on(y)),
            line,
          );
        }
        for (var x = rect.left + gap; x < rect.right; x += gap) {
          canvas.drawLine(
            Offset(on(x), rect.top),
            Offset(on(x), rect.bottom),
            line,
          );
        }
      case SketchPaperKind.dots:
        final points = <Offset>[
          for (var y = rect.top + gap; y < rect.bottom; y += gap)
            for (var x = rect.left + gap; x < rect.right; x += gap)
              Offset(x, y),
        ];
        canvas.drawPoints(
          ui.PointMode.points,
          points,
          line
            ..strokeWidth = paper.lineWidth * 2
            ..strokeCap = StrokeCap.round,
        );
      case SketchPaperKind.plain:
      case SketchPaperKind.image:
        break;
    }
    canvas.restore();
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }
}
