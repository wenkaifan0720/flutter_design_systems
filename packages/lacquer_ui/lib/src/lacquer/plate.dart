// The lacquer plate every pressable part stands on: an edge, a fill (plain
// lacquer or brass), the hover and press layers, the inlaid line and the
// focus lines, painted in the part's own outline.
import 'dart:math' as math;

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
    this.side,
    this.stroke = 1,
    this.inlay = const Color(0x00000000),
    this.inlayInset = 3,
    this.overlay = const Color(0x00000000),
    this.lines = const Color(0x00000000),
    this.linesT = 0,
    this.linesInset = 8,
    this.trim,
    this.trimColor = const Color(0x00000000),
    this.trimShape = LacquerTrimShape.filet,
    this.flush = false,
  });

  /// The outline.
  final ShapeBorder shape;

  /// The lacquer, for the brass's colours.
  final LacquerColors colors;

  /// The plain fill; null, none.
  final Color? fill;

  /// How far the fill has turned to brass, 0 to 1.
  final double brass;

  /// Whether the brass is inlaid flush: a flat polished field level with the
  /// lacquer, inside the border's hairline, with no lit top or shaded foot.
  final bool flush;

  /// The border, inside the outline.
  final Color edge;

  /// The border as a style gives it, over [edge] and [stroke]: its colour and
  /// its width (the inlay keeps [stroke]). A side of no width or
  /// [BorderStyle.none] leaves no border; the inlay still draws. Null: [edge].
  final BorderSide? side;

  /// The border's and the inlay's width.
  final double stroke;

  /// The inlaid line.
  final Color inlay;

  /// How far inside the border [inlay] runs (the theme's
  /// [LacquerMetrics.inlayInset]).
  final double inlayInset;

  /// The hover and press layer over the fill.
  final Color overlay;

  /// The focus lines' colour.
  final Color lines;

  /// How far the focus lines have risen.
  final double linesT;

  /// How far in from each end the focus lines stand.
  final double linesInset;

  /// The line work on its border; null, none.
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
    final side = p.side;
    final rim = side == null
        ? p.edge
        : side.style == BorderStyle.none || side.width <= 0
        ? const Color(0x00000000)
        : side.color;
    final rimWidth = side?.width ?? p.stroke;
    final hasEdge = rim.a > 0;
    final inner = hasEdge ? _inside(p.shape, rect, rimWidth) : outer;
    // The rim under an opaque face; round a see-through one, a ring alone.
    final covered = (p.fill?.a ?? 0) >= 1 || p.brass > 0;
    if (hasEdge) {
      canvas.drawPath(
        covered
            ? outer
            // A ring as one even-odd path: a Path.combine difference comes
            // back without its hole on the web.
            : (Path()
                ..fillType = PathFillType.evenOdd
                ..addPath(outer, Offset.zero)
                ..addPath(inner, Offset.zero)),
        Paint()..color = rim,
      );
    }
    if (p.fill case final fill? when fill.a > 0) {
      canvas.drawPath(inner, Paint()..color = fill);
    }
    if (p.brass > 0 && p.flush) {
      // Inlaid flush: the lacquer shows between the hairline and the field.
      canvas.drawPath(inner, Paint()..color = p.colors.background);
      final field = _inside(p.shape, rect, rimWidth + 2 * p.stroke);
      final bounds = field.getBounds();
      canvas.drawPath(
        field,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              p.colors.metal,
              Color.lerp(p.colors.metal, p.colors.metalLight, 0.35)!,
              p.colors.metal,
            ],
            stops: const [0.2, 0.5, 0.8],
          ).createShader(bounds)
          ..color = Color.fromRGBO(0, 0, 0, p.brass),
      );
    } else if (p.brass > 0) {
      lacquerPaintBrass(canvas, inner, p.colors, t: p.brass);
    }
    if (p.overlay.a > 0) canvas.drawPath(inner, Paint()..color = p.overlay);
    // Round corners (a rounded rectangle, a stadium) take the hardware,
    // following each corner; any other outline its inlaid line alone.
    final rectLike = switch (p.shape) {
      RoundedRectangleBorder() || StadiumBorder() => true,
      final RawCornerBorder b =>
        b.style == RawCornerStyle.round && b.styles == null,
      _ => false,
    };
    if (p.trim case final trim? when !rectLike && trim.filet) {
      // The hardware sits on a rectangle's corners: any other outline takes
      // its inlaid line alone, along the outline.
      canvas.drawPath(
        _inside(p.shape, rect, p.inlayInset + p.stroke / 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = p.stroke
          ..color = p.trimColor,
      );
    } else if (p.trim case final trim?) {
      lacquerPaintTrim(
        canvas,
        rect,
        trim,
        p.trimColor,
        shape: p.trimShape,
        outline: p.shape,
        direction: direction,
        stroke: p.stroke,
      );
    } else if (p.inlay.a > 0) {
      canvas.drawPath(
        _inside(p.shape, rect, p.inlayInset + p.stroke / 2),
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
      old.plate.flush != plate.flush ||
      old.plate.edge != plate.edge ||
      old.plate.side != plate.side ||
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

/// The hover lift and the press shade over a fill, [foreground] the part's text.
///
/// Given [metal], a press on lacquer polishes toward brass (black on black
/// would not show in dark mode), and a press on brass ([brass] 1) shades it;
/// [polish] is how far a full press goes (0.22 toward brass, 0.2 toward
/// black when null). [sheen] is the theme's [LacquerOrnament.polish]: below
/// 1 the press leans from brass toward a plain shade (toward black, or
/// toward light text on a near-black [fill]), so it shows at every
/// strength; above 1 a press on lacquer polishes further toward brass, a
/// brighter sheen.
Color lacquerPlateOverlay(
  LacquerStateLike v,
  Color foreground, {
  Color? metal,
  double brass = 0,
  double? polish,
  double sheen = 1,
  Color? fill,
}) {
  const black = Color(0xFF000000);
  final lift = foreground.withValues(alpha: 0.08 * v.hover * (1 - v.press));
  // Without brass a press lifts toward light words only on a near-black fill
  // (where a sink would not show); on any other fill it sinks, so the words
  // keep their contrast.
  final shade =
      foreground.computeLuminance() > 0.4 &&
          (fill == null || fill.computeLuminance() < 0.03)
      ? foreground
      : black;
  final toward = metal == null || polish != null || sheen >= 1
      ? metal
      : Color.lerp(shade, metal, sheen)!;
  final tone = toward == null ? black : Color.lerp(toward, black, brass)!;
  final reach =
      (polish ?? (metal == null ? 0.2 : 0.22)) *
      (metal != null && brass == 0 && sheen > 1 ? sheen : 1);
  final sink = tone.withValues(alpha: math.min(1, reach * v.press));
  return Color.alphaBlend(sink, lift);
}

/// The hover and press values a plate reads.
abstract interface class LacquerStateLike {
  /// The pointer over it.
  double get hover;

  /// Pressed down.
  double get press;
}

/// [child]'s text in tracked capitals, its own text kept for a screen
/// reader; any other child as it is. The capitals are those of the language
/// in force there, the text's own locale or else the app's ([upperCaseFor]).
Widget lacquerCaps(Widget child) {
  if (child is Text && child.data != null) {
    final words = child.data!;
    return Builder(
      key: child.key,
      builder: (context) => Text(
        upperCaseFor(
          words,
          child.locale ?? Localizations.maybeLocaleOf(context),
        ),
        semanticsLabel: child.semanticsLabel ?? words,
        style: child.style,
        textAlign: child.textAlign,
        maxLines: child.maxLines,
        overflow: child.overflow,
        softWrap: child.softWrap,
      ),
    );
  }
  return child;
}

/// [child] set in [style]: a [Text] of a string in tracked capitals when
/// [caps] ([lacquerCaps]); any other widget laid out as given, [style] the
/// default for any [Text] inside it. The other values are the text's
/// defaults, as a [DefaultTextStyle.merge]'s.
Widget lacquerText(
  Widget child, {
  required TextStyle style,
  bool caps = false,
  int? maxLines,
  TextOverflow? overflow,
  TextAlign? textAlign,
  bool? softWrap,
}) => DefaultTextStyle.merge(
  style: style,
  maxLines: maxLines,
  overflow: overflow,
  textAlign: textAlign,
  softWrap: softWrap,
  child: caps ? lacquerCaps(child) : child,
);

/// The text of [slot] when it is a [Text] (of a string or a span), for a
/// screen reader's label or a measure; null for any other widget.
String? lacquerTextOf(Widget? slot) => slot is Text
    ? (slot.data ?? slot.textSpan?.toPlainText(includeSemanticsLabels: false))
    : null;
