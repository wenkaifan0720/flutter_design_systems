import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme.dart';

/// Civic's fixed measures: the edges, the focus bar and the boxes every part
/// is drawn with.
abstract final class CivicMetrics {
  /// A field's and a box's edge.
  static const double edge = 2;

  /// What a well's edge grows by when it holds the focus: the edge doubles.
  static const double focusEdgeGrowth = 2;

  /// The yellow ring a focused well wears outside its edge.
  static const double focusRing = 4;

  /// The text colour bar under a focused surface, and the solid edge under a button.
  static const double bar = 4;

  /// A control's height: a field's, a button's (its edge included), a
  /// select's.
  static const double controlHeight = 48;

  /// A checkbox's and a radio's box.
  static const double box = 40;

  /// The inset rule a hint, a warning or an error group stands on.
  static const double insetRule = 4;

  /// A floating card's hairline edge (an open list, a menu, a dialog).
  static const double hairline = 1;
}

/// A field's edge width in [t]: its [CivicThemeData.fieldSide]'s, else
/// Civic's [CivicMetrics.edge].
double civicFieldEdge(CivicThemeData t) =>
    t.fieldSide?.width ?? CivicMetrics.edge;

/// A field's edge colour at rest in [t]: its [CivicThemeData.fieldSide]'s,
/// else the border's.
Color civicFieldEdgeColor(CivicThemeData t) => t.fieldSide?.color ?? t.border;

/// Tints a control with its own text colour on hover and while the pointer is held.
Color civicPointerFill(Color fill, Color ink, Set<WidgetState> states) {
  if (states.contains(WidgetState.disabled)) return fill;
  final double opacity;
  if (states.contains(WidgetState.pressed)) {
    opacity = 0.12;
  } else if (states.contains(WidgetState.hovered)) {
    opacity = 0.08;
  } else {
    return fill;
  }
  return Color.alphaBlend(ink.withValues(alpha: ink.a * opacity), fill);
}

/// A surface that floats over the page (an open list, a menu, a popover, a
/// dialog): the card's [color] in its [shape], a [hairline]
/// round it and a soft shadow under it; never a text-coloured edge, which Civic keeps
/// for a field's well. The theme's `floatingEdge` is the hairline Civic's
/// parts pass: in dark mode it is lighter than the rows' rule,
/// so the edge carries the surface where the shadow is lost on the dark
/// background.
ShapeDecoration civicFloating({
  Color? color,
  @Deprecated('Use color. This was deprecated in civic_ui 4.1.0.') Color? face,
  required Color hairline,
  required bool dark,
  required OutlinedBorder shape,
  List<BoxShadow>? shadows,
  BorderSide? side,
}) {
  assert(color != null || face != null);
  color ??= face!;
  return ShapeDecoration(
    color: color,
    shape: shape.copyWith(
      side: side ?? BorderSide(color: hairline, width: CivicMetrics.hairline),
    ),
    shadows:
        shadows ??
        [
          BoxShadow(
            color: Color(dark ? 0x99000000 : 0x2E0C1116),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
  );
}

/// [child] over the [shadows] a part's style casts, in [shape]'s outline;
/// [child] alone when there are none.
Widget civicCast(List<BoxShadow>? shadows, ShapeBorder shape, Widget child) =>
    shadows == null || shadows.isEmpty
    ? child
    : DecoratedBox(
        decoration: ShapeDecoration(
          shape: shape is OutlinedBorder
              ? shape.copyWith(side: BorderSide.none)
              : shape,
          shadows: shadows,
        ),
        child: child,
      );

/// Paints a surface: its fill and, under it, a solid edge [edgeHeight] tall
/// that a press sinks onto ([press] 0 to 1); with [focus] (0 to 1) the fill
/// floods to [focusColor] and the edge turns to the focus bar in [barColor],
/// at least [CivicMetrics.bar] tall.
typedef CivicSurfacePainter = CivicFacePainter;

/// The same as [CivicSurfacePainter], under its old name.
@Deprecated('Use CivicSurfacePainter. This was deprecated in civic_ui 4.1.0.')
class CivicFacePainter extends CustomPainter {
  /// A surface.
  CivicFacePainter({
    required this.fill,
    required this.edgeColor,
    required this.edgeHeight,
    required this.press,
    required this.focus,
    required this.focusColor,
    required this.barColor,
    this.side,
    this.outset = 0,
    this.shape,
    this.textDirection,
  });

  /// The surface's fill at rest.
  final Color fill;

  /// The solid edge's colour at rest.
  final Color edgeColor;

  /// The solid edge's height at rest; 0 for a surface with none.
  final double edgeHeight;

  /// How far a press has sunk, 0 to 1.
  final double press;

  /// How far the focus has arrived, 0 to 1.
  final double focus;

  /// The focus plate.
  final Color focusColor;

  /// The focus bar.
  final Color barColor;

  /// An edge drawn round the surface, inside its box.
  final BorderSide? side;

  /// How far the surface and its bar reach past the box at each side: space
  /// round words that stand flush with the text beside them (a link).
  final double outset;

  /// The outline the surface and the edge under it share, as one piece (a
  /// button's small corners); null, square.
  final OutlinedBorder? shape;

  /// The direction [shape]'s start and end corners follow.
  final TextDirection? textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final sink = edgeHeight * press;
    final faceHeight = size.height - edgeHeight;
    final face = Rect.fromLTWH(
      -outset,
      sink,
      size.width + 2 * outset,
      faceHeight,
    );
    final outline = shape;
    if (outline != null) {
      canvas
        ..save()
        ..clipPath(
          outline.getOuterPath(
            Rect.fromLTRB(face.left, sink, face.right, size.height),
            textDirection: textDirection,
          ),
        );
    }
    _paint(canvas, size, face);
    if (outline != null) canvas.restore();
  }

  void _paint(Canvas canvas, Size size, Rect face) {
    final sink = edgeHeight * press;
    final f = focus.clamp(0.0, 1.0);
    final fillColor = Color.lerp(fill, focusColor, f)!;
    if (fillColor.a > 0) canvas.drawRect(face, Paint()..color = fillColor);
    final s = side;
    if (s != null && s.width > 0 && f < 1) {
      final faded = s.copyWith(
        color: s.color.withValues(alpha: s.color.a * (1 - f)),
      );
      final outline = shape;
      if (outline != null) {
        // The edge runs round the face's own corners.
        outline
            .copyWith(side: faded)
            .paint(canvas, face, textDirection: textDirection);
      } else {
        canvas.drawRect(
          face.deflate(s.width / 2),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = s.width
            ..color = faded.color,
        );
      }
    }
    // The solid edge, what is left of it under a press.
    final edgeLeft = edgeHeight - sink;
    if (edgeLeft > 0) {
      canvas.drawRect(
        Rect.fromLTWH(face.left, face.bottom, face.width, edgeLeft),
        Paint()..color = Color.lerp(edgeColor, barColor, f)!,
      );
    }
    // A face with no edge of its own takes the bar on focus, inside its box.
    if (f > 0 && edgeHeight == 0) {
      canvas.drawRect(
        Rect.fromLTWH(
          face.left,
          size.height - CivicMetrics.bar,
          face.width,
          CivicMetrics.bar,
        ),
        Paint()..color = barColor.withValues(alpha: barColor.a * f),
      );
    }
  }

  @override
  bool shouldRepaint(CivicSurfacePainter old) =>
      old.fill != fill ||
      old.edgeColor != edgeColor ||
      old.edgeHeight != edgeHeight ||
      old.press != press ||
      old.focus != focus ||
      old.focusColor != focusColor ||
      old.barColor != barColor ||
      old.outset != outset ||
      old.shape != shape ||
      old.textDirection != textDirection ||
      old.side != side;
}

/// Paints a well (a field, a box, a radio): its fill and its edge, and, with
/// [focus] (0 to 1), the edge doubled and a yellow ring outside it, around
/// the same square corners (or the same centre, for a [circle]).
class CivicWellPainter extends CustomPainter {
  /// A well.
  CivicWellPainter({
    required this.fill,
    required this.edgeColor,
    required this.focus,
    required this.focusColor,
    required this.focusEdgeColor,
    this.edge = CivicMetrics.edge,
    this.stateSide,
    this.circle = false,
    this.shape,
    this.textDirection,
  });

  /// The well's fill.
  final Color fill;

  /// The resolved error or disabled outline, retained while the focus ring animates.
  final BorderSide? stateSide;

  /// Its edge at rest.
  final Color edgeColor;

  /// Its edge's width at rest.
  final double edge;

  /// How far the focus has arrived, 0 to 1.
  final double focus;

  /// The ring.
  final Color focusColor;

  /// The doubled edge's colour.
  final Color focusEdgeColor;

  /// Whether the well is round.
  final bool circle;

  /// The well's outline in place of its square corners (a field style's
  /// shape); its fill, its edge and the focus ring follow it.
  final ShapeBorder? shape;

  /// The reading direction [shape] is laid out in.
  final TextDirection? textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final outer = Offset.zero & size;
    final f = focus.clamp(0.0, 1.0);
    final fillPaint = Paint()..color = fill;
    final grow = CivicMetrics.focusEdgeGrowth * f;
    final width = stateSide?.width ?? (edge + grow);
    final showEdge = stateSide?.style != BorderStyle.none;
    final edgePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = stateSide?.color ?? Color.lerp(edgeColor, focusEdgeColor, f)!;
    final ringWidth = CivicMetrics.focusRing * f;
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = ringWidth
      ..color = focusColor.withValues(alpha: focusColor.a * math.min(1, f * 2));
    if (circle) {
      final c = outer.center;
      final r = outer.shortestSide / 2;
      canvas.drawCircle(c, r, fillPaint);
      if (showEdge) canvas.drawCircle(c, r - width / 2, edgePaint);
      if (ringWidth > 0) canvas.drawCircle(c, r + ringWidth / 2, ringPaint);
    } else if (shape case final outline?) {
      final bare = outline is OutlinedBorder
          ? outline.copyWith(side: BorderSide.none)
          : outline;
      Path at(Rect r) => bare.getOuterPath(r, textDirection: textDirection);
      canvas.drawPath(at(outer), fillPaint);
      if (showEdge) canvas.drawPath(at(outer.deflate(width / 2)), edgePaint);
      if (ringWidth > 0) {
        canvas.drawPath(at(outer.inflate(ringWidth / 2)), ringPaint);
      }
    } else {
      canvas.drawRect(outer, fillPaint);
      if (showEdge) canvas.drawRect(outer.deflate(width / 2), edgePaint);
      if (ringWidth > 0) {
        canvas.drawRect(outer.inflate(ringWidth / 2), ringPaint);
      }
    }
  }

  @override
  bool shouldRepaint(CivicWellPainter old) =>
      old.fill != fill ||
      old.edgeColor != edgeColor ||
      old.edge != edge ||
      old.stateSide != stateSide ||
      old.focus != focus ||
      old.focusColor != focusColor ||
      old.focusEdgeColor != focusEdgeColor ||
      old.circle != circle ||
      old.shape != shape ||
      old.textDirection != textDirection;
}
