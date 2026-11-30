// The lacquer plate every pressable part stands on: an edge, a fill (plain
// lacquer or brass), the hover and press layers, the inlaid line and the
// focus lines, painted in the part's own outline.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';
import 'border.dart';
import 'paint.dart';

/// How a plate paints at one moment.
@immutable
class LacquerPlate {
  /// Every layer given.
  const LacquerPlate({
    required this.shape,
    required this.colors,
    this.fill,
    this.brass = 0,
    this.edge = const Color(0x00000000),
    this.stroke = 1,
    this.inlay = const Color(0x00000000),
    this.overlay = const Color(0x00000000),
    this.lines = const Color(0x00000000),
    this.linesT = 0,
    this.linesInset = 8,
    this.trim,
    this.trimColor = const Color(0x00000000),
    this.trimShape = LacquerTrimShape.filet,
  });

  /// The outline.
  final ShapeBorder shape;

  /// The lacquer, for the brass's colours.
  final LacquerColors colors;

  /// The plain fill; null, none.
  final Color? fill;

  /// How far the fill has turned to brass, 0 to 1.
  final double brass;

  /// The rim, inside the outline.
  final Color edge;

  /// The rim's and the inlay's width.
  final double stroke;

  /// The line inlaid 3 px inside.
  final Color inlay;

  /// The hover and press layer over the fill.
  final Color overlay;

  /// The focus lines' colour.
  final Color lines;

  /// How far the focus lines have risen.
  final double linesT;

  /// How far in from each end the focus lines stand.
  final double linesInset;

  /// The line work on its rim; null, none.
  final LacquerTrim? trim;

  /// The trim's brass.
  final Color trimColor;

  /// The outline the trim follows.
  final LacquerTrimShape trimShape;
}

/// Paints [plate] behind its child.
class LacquerPlatePainter extends CustomPainter {
  /// Paints [plate] in [direction].
  const LacquerPlatePainter(this.plate, this.direction);

  /// What to paint.
  final LacquerPlate plate;

  /// The reading direction.
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final p = plate;
    final rect = Offset.zero & size;
    final outer = p.shape.getOuterPath(rect, textDirection: direction);
    final hasEdge = p.edge.a > 0;
    final inner = hasEdge ? _inside(p.shape, rect, p.stroke) : outer;
    if (hasEdge) canvas.drawPath(outer, Paint()..color = p.edge);
    if (p.fill case final fill? when fill.a > 0) {
      canvas.drawPath(inner, Paint()..color = fill);
    }
    if (p.brass > 0) lacquerPaintBrass(canvas, inner, p.colors, t: p.brass);
    if (p.overlay.a > 0) canvas.drawPath(inner, Paint()..color = p.overlay);
    if (p.trim case final trim?) {
      lacquerPaintTrim(
        canvas,
        rect,
        trim,
        p.trimColor,
        shape: p.trimShape,
        radius: _radius(p.shape),
        stroke: p.stroke,
      );
    } else if (p.inlay.a > 0) {
      canvas.drawPath(
        _inside(p.shape, rect, LacquerMetrics.inlayInset + p.stroke / 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = p.stroke
          ..color = p.inlay,
      );
    }
    lacquerPaintEndLines(
      canvas,
      rect,
      p.lines,
      p.linesT,
      inset: p.linesInset,
      stroke: p.stroke * 1.5,
    );
  }

  double _radius(ShapeBorder shape) => switch (shape) {
    RawCornerBorder(:final borderRadius) =>
      borderRadius.resolve(direction).topLeft.x,
    RoundedRectangleBorder(:final borderRadius) =>
      borderRadius.resolve(direction).topLeft.x,
    _ => 2,
  };

  Path _inside(ShapeBorder shape, Rect rect, double by) {
    if (shape is OutlinedBorder) {
      return shape
          .copyWith(side: BorderSide(width: by))
          .getInnerPath(rect, textDirection: direction);
    }
    return shape.getOuterPath(rect.deflate(by), textDirection: direction);
  }

  @override
  bool shouldRepaint(LacquerPlatePainter old) =>
      old.direction != direction ||
      old.plate.shape != plate.shape ||
      old.plate.colors != plate.colors ||
      old.plate.fill != plate.fill ||
      old.plate.brass != plate.brass ||
      old.plate.edge != plate.edge ||
      old.plate.stroke != plate.stroke ||
      old.plate.inlay != plate.inlay ||
      old.plate.overlay != plate.overlay ||
      old.plate.lines != plate.lines ||
      old.plate.linesT != plate.linesT ||
      old.plate.linesInset != plate.linesInset ||
      old.plate.trim != plate.trim ||
      old.plate.trimColor != plate.trimColor ||
      old.plate.trimShape != plate.trimShape;
}

/// The hover lift and the press shade over a fill, [ink] the part's words.
///
/// Given [metal], a press on lacquer polishes toward brass (black on black
/// would not show by night), and a press on brass ([brass] 1) shades it;
/// [polish] is how far a full press goes (0.22 toward brass, 0.2 toward
/// black when null). [sheen] is the theme's [LacquerOrnament.polish]: below
/// 1 the press leans from brass toward a plain shade (toward black, or
/// toward light words on a near-black [fill]), so it shows at every strength
/// and its words keep their contrast.
Color lacquerPlateOverlay(
  LacquerStateLike v,
  Color ink, {
  Color? metal,
  double brass = 0,
  double? polish,
  double sheen = 1,
  Color? fill,
}) {
  const black = Color(0xFF000000);
  final lift = ink.withValues(alpha: 0.08 * v.hover * (1 - v.press));
  // Without brass a press lifts toward light words only on a near-black fill
  // (where a sink would not show); on any other fill it sinks, so the words
  // keep their contrast.
  final shade =
      ink.computeLuminance() > 0.4 &&
          (fill == null || fill.computeLuminance() < 0.03)
      ? ink
      : black;
  final toward = metal == null || polish != null || sheen >= 1
      ? metal
      : Color.lerp(shade, metal, sheen)!;
  final tone = toward == null ? black : Color.lerp(toward, black, brass)!;
  final reach = polish ?? (metal == null ? 0.2 : 0.22);
  final sink = tone.withValues(alpha: reach * v.press);
  return Color.alphaBlend(sink, lift);
}

/// How far a full press may polish [fill] toward [tone], at most [want],
/// with [ink] still 4.5:1 on the polished fill.
double lacquerPressPolish(Color fill, Color tone, Color ink, double want) {
  double ratio(Color a, Color b) {
    final x = a.computeLuminance(), y = b.computeLuminance();
    return x > y ? (x + 0.05) / (y + 0.05) : (y + 0.05) / (x + 0.05);
  }

  var a = want;
  while (a > 0 &&
      ratio(ink, Color.alphaBlend(tone.withValues(alpha: a), fill)) < 4.6) {
    a -= 0.02;
  }
  return a < 0 ? 0 : a;
}

/// The hover and press values a plate reads.
abstract interface class LacquerStateLike {
  /// The pointer over it.
  double get hover;

  /// Pressed down.
  double get press;
}

/// [child]'s words in tracked capitals, its own words kept for a screen
/// reader; any other child as it is.
Widget lacquerCaps(Widget child) {
  if (child is Text && child.data != null) {
    final words = child.data!;
    return Text(
      words.toUpperCase(),
      key: child.key,
      semanticsLabel: child.semanticsLabel ?? words,
      style: child.style,
      textAlign: child.textAlign,
      maxLines: child.maxLines,
      overflow: child.overflow,
      softWrap: child.softWrap,
    );
  }
  return child;
}
