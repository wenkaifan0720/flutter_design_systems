// Cyberdeck's material: a flat block with its corners cut, the corner pips
// that show the keyboard's focus, and the hazard stripes. Every part draws
// with these, and resolves its corners in one place ([cyberdeckBorder]).
import 'dart:async' show scheduleMicrotask;
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show RenderProxyBox;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// A part's outline: the one place its corners are resolved, so the pips,
/// the hover wash and the stroke follow whatever corners it has.
///
/// A style's [shape] is the raw path, as Material's `ButtonStyle.shape`:
/// a [RawCornerBorder], or a bevelled or rounded rectangle border, is drawn
/// as given, outside the look's limits. Otherwise a style's [corners] go over
/// the part's own ([step] on the corners [CyberdeckThemeData.cuts] names),
/// held to [CyberdeckThemeData.shapeLimits] (a step per corner, none to extra
/// large) and to the shape law (symmetric corners, [_symmetric]), and drawn
/// in [theme]'s corner scale. Start and end mirror in RTL. Either way the
/// edge is drawn in [CyberdeckThemeData.lineStyle].
RawCornerBorder cyberdeckBorder(
  CyberdeckThemeData theme,
  RawCorner step, {
  RawCorners? corners,
  OutlinedBorder? shape,
}) => cyberdeckCut(theme, step, corners: corners, shape: shape).border;

/// The face a part paints, alongside the default cut that sizes its pips.
({RawCornerBorder border, double defaultCut}) cyberdeckCut(
  CyberdeckThemeData theme,
  RawCorner step, {
  RawCorners? corners,
  OutlinedBorder? shape,
  RawCorners? own,
  double? cut,
}) {
  final scale = theme.shapeScheme.corners;
  final defaultCut = cut ?? scale.radius(step);
  final given = _asGiven(shape);
  if (given != null) {
    return (
      border: _LinedBorder.of(given, theme.lineStyle),
      defaultCut: defaultCut,
    );
  }
  final held = _symmetric(
    CyberdeckThemeData.shapeLimits.clampCorners(
      corners,
      base: own ?? _patterned(theme.cuts, step),
      look: 'Cyberdeck',
    ),
    corners,
  );
  final drawn = cut == null
      ? scale
      : switch (step) {
          RawCorner.extraSmall => scale.copyWith(extraSmall: cut),
          RawCorner.small => scale.copyWith(small: cut),
          RawCorner.medium => scale.copyWith(medium: cut),
          RawCorner.large => scale.copyWith(large: cut),
          RawCorner.extraLarge => scale.copyWith(extraLarge: cut),
          RawCorner.none || RawCorner.full => scale,
        };
  return (
    border: _LinedBorder.of(drawn.borderOf(held), theme.lineStyle),
    defaultCut: defaultCut,
  );
}

// [step] on the corners [cuts] names, the others square.
RawCorners _patterned(CyberdeckCuts cuts, RawCorner step) => switch (cuts) {
  CyberdeckCuts.all => RawCorners.all(step),
  CyberdeckCuts.top => RawCorners.only(topStart: step, topEnd: step),
  CyberdeckCuts.bottom => RawCorners.only(bottomStart: step, bottomEnd: step),
  CyberdeckCuts.diagonal => RawCorners.only(topStart: step, bottomEnd: step),
};

// The corners uneven ones have already been reported for, once each.
final Set<RawCorners> _toldUneven = {};

// The shape law on [held], the corners a part draws once [given] (a style's)
// went over its own: symmetric across the part, top for bottom, or about the
// middle, as they stand; else each corner given takes its mirror across the
// part unless that mirror is given too; else the start side's corners win.
RawCorners _symmetric(RawCorners held, RawCorners? given) {
  RawCorner at(RawCorner? c) => c ?? RawCorner.none;
  bool even(RawCorner ts, RawCorner te, RawCorner bs, RawCorner be) =>
      (ts == te && bs == be) ||
      (ts == bs && te == be) ||
      (ts == be && te == bs);
  var ts = at(held.topStart), te = at(held.topEnd);
  var bs = at(held.bottomStart), be = at(held.bottomEnd);
  if (given == null || given.isEmpty || even(ts, te, bs, be)) return held;
  if (given.topStart != null && given.topEnd == null) te = ts;
  if (given.topEnd != null && given.topStart == null) ts = te;
  if (given.bottomStart != null && given.bottomEnd == null) be = bs;
  if (given.bottomEnd != null && given.bottomStart == null) bs = be;
  if (!even(ts, te, bs, be)) {
    te = ts;
    be = bs;
  }
  final out = RawCorners(
    topStart: ts,
    topEnd: te,
    bottomStart: bs,
    bottomEnd: be,
  );
  assert(() {
    if (_toldUneven.add(given)) {
      debugPrint(
        'Cyberdeck draws a part\'s corners symmetric: $given came to $held, '
        'drawn as $out (see CyberdeckThemeData, the shape law).',
      );
    }
    return true;
  }());
  return out;
}

// A cut outline whose edge draws as [line]: dashed or doubled here, solid as
// [RawCornerBorder] draws it. copyWith, scale and lerp keep the line, so a
// part that sets its edge's ink (border.copyWith(side: ...)) keeps it too.
//
// RawCornerBorder's == takes any RawCornerBorder with the same fields as
// equal, so a solid border would equal a dashed one and a change of line go
// unpainted. The line is tagged on [maxRadius], which a corner that is not
// full never reads (only a full corner's radius stops at it), so the two
// differ from either side.
class _LinedBorder extends RawCornerBorder {
  const _LinedBorder._(
    this.line, {
    super.side,
    super.style,
    super.borderRadius,
    super.full,
    super.maxRadius,
  });

  factory _LinedBorder(
    CyberdeckLineStyle line, {
    BorderSide side = BorderSide.none,
    RawCornerStyle style = RawCornerStyle.round,
    BorderRadiusGeometry borderRadius = BorderRadius.zero,
    bool full = false,
    double? maxRadius,
  }) => _LinedBorder._(
    line,
    side: side,
    style: style,
    borderRadius: borderRadius,
    full: full,
    maxRadius: full ? maxRadius : _tag(line),
  );

  // A line's tag, far past any radius drawn.
  static double? _tag(CyberdeckLineStyle line) => switch (line) {
    CyberdeckLineStyle.solid => null,
    CyberdeckLineStyle.dashed => 1e9,
    CyberdeckLineStyle.doubled => 2e9,
  };

  // [border] drawn in [line]: as it is when solid.
  static RawCornerBorder of(RawCornerBorder border, CyberdeckLineStyle line) {
    if (border is _LinedBorder && border.line == line) return border;
    if (line == CyberdeckLineStyle.solid) {
      if (border is! _LinedBorder) return border;
      return RawCornerBorder(
        side: border.side,
        style: border.style,
        borderRadius: border.borderRadius,
        full: border.full,
        maxRadius: border.full ? border.maxRadius : null,
      );
    }
    return _LinedBorder(
      line,
      side: border.side,
      style: border.style,
      borderRadius: border.borderRadius,
      full: border.full,
      maxRadius: border.maxRadius,
    );
  }

  final CyberdeckLineStyle line;

  @override
  RawCornerBorder copyWith({
    BorderSide? side,
    RawCornerStyle? style,
    BorderRadiusGeometry? borderRadius,
    bool? full,
    double? maxRadius,
  }) => _LinedBorder(
    line,
    side: side ?? this.side,
    style: style ?? this.style,
    borderRadius: borderRadius ?? this.borderRadius,
    full: full ?? this.full,
    maxRadius: maxRadius ?? this.maxRadius,
  );

  @override
  RawCornerBorder scale(double t) => _LinedBorder(
    line,
    side: side.scale(t),
    style: style,
    borderRadius: borderRadius * t,
    full: full,
    maxRadius: maxRadius == null ? null : maxRadius! * t,
  );

  static CyberdeckLineStyle _lineOf(ShapeBorder? s) =>
      s is _LinedBorder ? s.line : CyberdeckLineStyle.solid;

  static ShapeBorder? _keep(ShapeBorder? s, CyberdeckLineStyle line) =>
      s is RawCornerBorder ? of(s, line) : s;

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) =>
      _keep(super.lerpFrom(a, t), t < 0.5 ? _lineOf(a) : line);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) =>
      _keep(super.lerpTo(b, t), t < 0.5 ? line : _lineOf(b));

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final w = side.width;
    if (line == CyberdeckLineStyle.solid ||
        side.style == BorderStyle.none ||
        w <= 0) {
      super.paint(canvas, rect, textDirection: textDirection);
      return;
    }
    final paint = Paint()
      ..color = side.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w;
    // The outline [d] in from [rect]'s edge, its corners concentric.
    Path along(double d) =>
        inset(EdgeInsets.all(d))
            .getOuterPath(rect.deflate(d), textDirection: textDirection);
    final centre = -side.strokeOffset / 2;
    switch (line) {
      case CyberdeckLineStyle.doubled:
        canvas.drawPath(along(centre), paint);
        if (rect.shortestSide >= 24) {
          canvas.drawPath(along(centre + 2 * w), paint);
        }
      case CyberdeckLineStyle.dashed:
        canvas.drawPath(_dashes(along(centre), 6 * w, 4 * w), paint);
      case CyberdeckLineStyle.solid:
        break;
    }
  }

  // [source] in dashes of about [dash] with gaps of about [gap], stretched
  // so a whole number of them goes round each closed outline.
  static Path _dashes(Path source, double dash, double gap) {
    final out = Path();
    for (final metric in source.computeMetrics()) {
      final n = math.max(1, (metric.length / (dash + gap)).round());
      final period = metric.length / n;
      final on = period * dash / (dash + gap);
      for (var i = 0; i < n; i++) {
        out.addPath(
          metric.extractPath(i * period, i * period + on),
          Offset.zero,
        );
      }
    }
    return out;
  }

  @override
  bool operator ==(Object other) =>
      other is _LinedBorder && other.line == line && super == other;

  @override
  int get hashCode => Object.hash(super.hashCode, line);
}

// A style's shape as a corner border, as given; null for one the pips
// cannot follow, which leaves the part its own corners.
RawCornerBorder? _asGiven(OutlinedBorder? shape) => switch (shape) {
  final RawCornerBorder border => border,
  BeveledRectangleBorder(:final borderRadius) => RawCornerBorder(
    style: RawCornerStyle.bevel,
    borderRadius: borderRadius,
  ),
  RoundedRectangleBorder(:final borderRadius) => RawCornerBorder(
    borderRadius: borderRadius,
  ),
  _ => null,
};

/// Which corners carry a pip, start-relative.
enum CyberdeckCorner {
  /// The top corner at the reading start.
  topStart,

  /// The top corner at the reading end.
  topEnd,

  /// The bottom corner at the reading end.
  bottomEnd,

  /// The bottom corner at the reading start.
  bottomStart,
}

/// Every corner.
const Set<CyberdeckCorner> cyberdeckAllCorners = {
  CyberdeckCorner.topStart,
  CyberdeckCorner.topEnd,
  CyberdeckCorner.bottomEnd,
  CyberdeckCorner.bottomStart,
};

/// The fixed triangles for a part and the offset of their exclusion contour.
@immutable
class CyberdeckPipSpec {
  /// Equal [legs] at [corners], anchored [gap] outside the bounds.
  const CyberdeckPipSpec({
    required this.legs,
    this.gap = const Offset(CyberdeckMetrics.pipGap, CyberdeckMetrics.pipGap),
    this.faceInset = const EdgeInsets.all(-1),
    this.corners = cyberdeckAllCorners,
    this.clipToBox = false,
  });

  /// For a cut block, size every triangle from the part's default cut.
  const CyberdeckPipSpec.cut(
    double defaultCut, {
    Set<CyberdeckCorner> corners = cyberdeckAllCorners,
  }) : this(
         legs: (defaultCut < 4 ? 4 : defaultCut) + CyberdeckMetrics.pipReach,
         corners: corners,
       );

  /// Two marks for the checkbox, at the top start and bottom end.
  static CyberdeckPipSpec checkbox(double defaultCut) => CyberdeckPipSpec.cut(
    defaultCut,
    corners: const {CyberdeckCorner.topStart, CyberdeckCorner.bottomEnd},
  );

  /// Four marks at the box corners, with the diamond between them.
  static const CyberdeckPipSpec radio = CyberdeckPipSpec(
    gap: Offset.zero,
    legs: 8,
  );

  /// Keeps the tab's original anchors in the narrow gutter along the strip.
  /// The vertical mask follows the face edge so the 1 px arm stays visible.
  static const CyberdeckPipSpec tab = CyberdeckPipSpec(
    gap: Offset(4, 1),
    legs: 9,
    faceInset: EdgeInsets.symmetric(horizontal: -2),
  );

  /// A row's marks stay within its bounds, including during focus motion,
  /// sized to crisp 3x14 px corner brackets legible at 1x.
  static const CyberdeckPipSpec row = CyberdeckPipSpec(
    gap: Offset(-1, -1),
    legs: 14,
    faceInset: EdgeInsets.all(CyberdeckSpacing.tight),
    clipToBox: true,
  );

  /// The offset from the part's edges. Negative values anchor inside.
  final Offset gap;

  /// The length of both uncut legs.
  final double legs;

  /// How far the resolved face keeps clear of the pip. Negative is outward.
  final EdgeInsets faceInset;

  /// The corners that carry a mark.
  final Set<CyberdeckCorner> corners;

  /// Whether to confine the settling marks to the part's box.
  final bool clipToBox;

  /// The full triangle at [corner], before the face eats into it.
  Path triangle(CyberdeckCorner corner, Rect box, TextDirection direction) {
    final top =
        corner == CyberdeckCorner.topStart || corner == CyberdeckCorner.topEnd;
    final start =
        corner == CyberdeckCorner.topStart ||
        corner == CyberdeckCorner.bottomStart;
    final left = start == (direction == TextDirection.ltr);
    final origin = Offset(
      left ? box.left - gap.dx : box.right + gap.dx,
      top ? box.top - gap.dy : box.bottom + gap.dy,
    );
    final across = origin.translate(left ? legs : -legs, 0);
    final down = origin.translate(0, top ? legs : -legs);
    final (first, second) = top == left ? (across, down) : (down, across);
    return Path()
      ..moveTo(origin.dx, origin.dy)
      ..lineTo(first.dx, first.dy)
      ..lineTo(second.dx, second.dy)
      ..close();
  }

  /// The marks left after subtracting the resolved face and its clearance.
  List<Path> visiblePaths(
    RawCornerBorder border,
    Rect box,
    TextDirection direction,
  ) {
    final triangles = [
      for (final corner in corners) triangle(corner, box, direction),
    ];
    final maskBounds = faceInset.deflateRect(box);
    if (maskBounds.isEmpty) return triangles;
    final mask = border
        .inset(faceInset)
        .getOuterPath(maskBounds, textDirection: direction);
    return [
      for (final triangle in triangles)
        // Draw an untouched triangle with the same raster path as before.
        Path.combine(
              PathOperation.intersect,
              triangle,
              mask,
            ).computeMetrics().isEmpty
            ? triangle
            : Path.combine(PathOperation.difference, triangle, mask),
    ];
  }

  @override
  bool operator ==(Object other) =>
      other is CyberdeckPipSpec &&
      other.gap == gap &&
      other.legs == legs &&
      other.faceInset == faceInset &&
      other.clipToBox == clipToBox &&
      other.corners.length == corners.length &&
      other.corners.containsAll(corners);

  @override
  int get hashCode => Object.hash(
    gap,
    legs,
    faceInset,
    clipToBox,
    Object.hashAllUnordered(corners),
  );
}

/// Picks the ink where a row's mark falls on its face, including a selection.
Color cyberdeckFocusOnFace(CyberdeckColors colors, Color fill) {
  final focus = cyberdeckFocusInk(colors);
  if (fill.a == 0) return focus;
  final grounds = [
    Color.alphaBlend(fill, colors.ground),
    Color.alphaBlend(fill, colors.surface),
    Color.alphaBlend(fill, colors.raised),
  ];
  bool holds(Color ink) =>
      grounds.every((ground) => cyberdeckContrast(ink, ground) >= 3);
  if (holds(focus)) return focus;
  if (holds(colors.onFill)) return colors.onFill;
  const black = Color(0xFF000000);
  return holds(black) ? black : const Color(0xFFFFFFFF);
}

/// Whether the parts below stand on a block of the fill ink (a chosen row's
/// action): a plain icon button there takes the ink on the fill.
class CyberdeckOnFill extends InheritedWidget {
  /// [child] on the fill ink while [on].
  const CyberdeckOnFill({super.key, required this.on, required super.child});

  /// Whether it stands on the fill ink.
  final bool on;

  /// Whether the parts at [context] stand on the fill ink.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CyberdeckOnFill>()?.on ??
      false;

  @override
  bool updateShouldNotify(CyberdeckOnFill oldWidget) => on != oldWidget.on;
}

/// The pips round [child]: the cut corners filled solid in [color], a gap
/// off the cut, closing in from 108% over 90 ms while [shown].
class CyberdeckPips extends StatefulWidget {
  /// Pips round [child] while [shown].
  const CyberdeckPips({
    super.key,
    required this.shown,
    required this.color,
    required this.border,
    required this.spec,
    this.onFaceColor,
    required this.child,
  });

  /// Whether they show: the keyboard's focus.
  final bool shown;

  /// Their ink.
  final Color color;

  /// The ink for the portion of a pip that sits over the face.
  final Color? onFaceColor;

  /// The part's resolved shape.
  final RawCornerBorder border;

  /// Where and how big.
  final CyberdeckPipSpec spec;

  /// The part.
  final Widget child;

  @override
  State<CyberdeckPips> createState() => _DeckPipsState();
}

class _DeckPipsState extends State<CyberdeckPips>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(
    vsync: this,
    duration: CyberdeckMotion.pips,
    value: widget.shown ? 1 : 0,
  );

  @override
  void didUpdateWidget(CyberdeckPips old) {
    super.didUpdateWidget(old);
    if (old.shown == widget.shown) return;
    if (CyberdeckMotion.of(context, CyberdeckMotion.pips) == Duration.zero) {
      _t.value = widget.shown ? 1 : 0;
    } else if (widget.shown) {
      _t.forward();
    } else {
      _t.reverse();
    }
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  // The focus ink as the pips wear it: an ink of their own where the focus
  // ink is the one controls' corners carry at rest.
  Color _ink(BuildContext context) {
    final colors = CyberdeckTheme.of(context).colors;
    return widget.color == colors.focus
        ? cyberdeckFocusInk(colors)
        : widget.color;
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: _PipPainter(
      t: _t,
      color: _ink(context),
      onFaceColor: widget.onFaceColor,
      border: widget.border,
      spec: widget.spec,
      direction: Directionality.of(context),
    ),
    child: widget.child,
  );
}

class _PipPainter extends CustomPainter {
  _PipPainter({
    required this.t,
    required this.color,
    required this.onFaceColor,
    required this.border,
    required this.spec,
    required this.direction,
  }) : super(repaint: t);

  final Animation<double> t;
  final Color color;
  final Color? onFaceColor;
  final RawCornerBorder border;
  final CyberdeckPipSpec spec;
  final TextDirection direction;

  Size? _lastSize;
  late List<Path> _pips;
  List<Path> _onFace = const [];

  @override
  void paint(Canvas canvas, Size size) {
    final v = t.value;
    if (v <= 0 || size.isEmpty) return;
    final box = Offset.zero & size;
    final faceColor = onFaceColor;
    if (_lastSize != size) {
      _lastSize = size;
      _pips = spec.visiblePaths(border, box, direction);
      if (faceColor != null && faceColor != color) {
        final face = border.getOuterPath(box, textDirection: direction);
        _onFace = [
          for (final pip in _pips)
            Path.combine(PathOperation.intersect, pip, face),
        ];
        _pips = [
          for (final pip in _pips)
            Path.combine(PathOperation.difference, pip, face),
        ];
      }
    }
    final scale = 1.08 - 0.08 * v;
    canvas.save();
    if (spec.clipToBox) canvas.clipRect(box);
    canvas
      ..translate(box.center.dx, box.center.dy)
      ..scale(scale)
      ..translate(-box.center.dx, -box.center.dy);
    final paint = Paint()..color = color.withValues(alpha: color.a * v);
    for (final pip in _pips) {
      canvas.drawPath(pip, paint);
    }
    if (faceColor != null) {
      paint.color = faceColor.withValues(alpha: faceColor.a * v);
      for (final pip in _onFace) {
        canvas.drawPath(pip, paint);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PipPainter old) =>
      old.t != t ||
      old.color != color ||
      old.onFaceColor != onFaceColor ||
      old.border != border ||
      old.spec != spec ||
      old.direction != direction;
}

/// A flat cut block: [fill] inside [border], an [edge] line of [width]
/// along its inside, both moving to new values in a short linear blend.
/// [builder] draws what stands on it in the blended [foreground].
class CyberdeckFace extends ImplicitlyAnimatedWidget {
  /// A block in [border].
  const CyberdeckFace({
    super.key,
    required this.border,
    required this.fill,
    required this.edge,
    this.width = 1,
    required this.foreground,
    required this.builder,
    super.duration = CyberdeckMotion.state,
    super.curve = Curves.linear,
  });

  /// Its shape.
  final RawCornerBorder border;

  /// Its inside.
  final Color fill;

  /// Its edge line's ink.
  final Color edge;

  /// Its edge line's width; 0: none.
  final double width;

  /// The ink of what stands on it.
  final Color foreground;

  /// Builds what stands on it, in the blended [foreground].
  final Widget Function(BuildContext context, Color foreground) builder;

  @override
  AnimatedWidgetBaseState<CyberdeckFace> createState() => _DeckFaceState();
}

class _DeckFaceState extends AnimatedWidgetBaseState<CyberdeckFace> {
  ColorTween? _fill;
  ColorTween? _edge;
  ColorTween? _fg;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _fill = visitor(
      _fill,
      widget.fill,
      (v) => ColorTween(begin: v as Color),
    ) as ColorTween?;
    _edge = visitor(
      _edge,
      widget.edge,
      (v) => ColorTween(begin: v as Color),
    ) as ColorTween?;
    _fg = visitor(
      _fg,
      widget.foreground,
      (v) => ColorTween(begin: v as Color),
    ) as ColorTween?;
  }

  @override
  Widget build(BuildContext context) {
    final fill = _fill!.evaluate(animation)!;
    final edge = _edge!.evaluate(animation)!;
    final beginFg = _fg!.begin ?? widget.foreground;
    final endFg = _fg!.end ?? widget.foreground;
    final t = animation.value;
    Color fg;
    if (t <= 0 || t >= 1 || beginFg == endFg) {
      fg = _fg!.evaluate(animation)!;
    } else if (cyberdeckContrast(beginFg, endFg) > 4.5 && fill.a > 0.5) {
      // Polarity-crossing transition (e.g. secondary button press): keep the
      // label opaque so it never fades through mid-grey below 4.5:1.
      final bestEndpoint =
          cyberdeckContrast(beginFg, fill) >= cyberdeckContrast(endFg, fill)
          ? beginFg
          : endFg;
      fg = cyberdeckContrast(bestEndpoint, fill) >= 4.6
          ? bestEndpoint
          : cyberdeckBestInk(fill, const [_white, _black]);
    } else {
      fg = _fg!.evaluate(animation)!;
    }
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: fill,
        shape: widget.border.copyWith(
          side: edge.a == 0 || widget.width <= 0
              ? BorderSide.none
              : BorderSide(color: edge, width: widget.width),
        ),
      ),
      child: widget.builder(context, fg),
    );
  }
}

/// Hazard stripes: [color] bands 7 px wide at -45 degrees, 7 px apart.
class CyberdeckHazardPainter extends CustomPainter {
  /// Stripes in [color].
  const CyberdeckHazardPainter(this.color);

  /// The bands' ink.
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    final paint = Paint()..color = color;
    // A band 7 px wide across a 45-degree line takes 7·√2 along x.
    const period = 14 * math.sqrt2;
    const band = 7 * math.sqrt2;
    final h = size.height;
    for (var x = -h; x < size.width + h; x += period) {
      canvas.drawPath(
        Path()
          ..moveTo(x, h)
          ..lineTo(x + band, h)
          ..lineTo(x + band + h, 0)
          ..lineTo(x + h, 0)
          ..close(),
        paint,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(CyberdeckHazardPainter old) => old.color != color;
}

/// [a] mixed [t] of the way to [b].
Color cyberdeckMix(Color a, Color b, double t) => Color.lerp(a, b, t)!;

/// [base] with [layer] at [alpha] laid over it: the hover wash.
Color cyberdeckOver(Color base, Color layer, double alpha) =>
    Color.alphaBlend(layer.withValues(alpha: alpha), base);

const Color _white = Color(0xFFFFFFFF);
const Color _black = Color(0xFF000000);

/// Picks the candidate ink with highest WCAG contrast against [background].
Color cyberdeckBestInk(Color background, List<Color> candidates) {
  var best = candidates.first;
  var bestRatio = cyberdeckContrast(best, background);
  for (var i = 1; i < candidates.length; i++) {
    final candidate = candidates[i];
    final ratio = cyberdeckContrast(candidate, background);
    if (ratio > bestRatio) {
      best = candidate;
      bestRatio = ratio;
    }
  }
  return best;
}

/// A button's inks for a widget state set: its block's `fill`, its `edge` line
/// of `width`, and the `foreground` of its words.
typedef CyberdeckButtonFace = ({
  Color fill,
  Color edge,
  double width,
  Color foreground,
});

/// The inks of a button of the given kind in [states].
CyberdeckButtonFace cyberdeckButtonFace(
  CyberdeckThemeData theme,
  Set<WidgetState> states, {
  bool primary = false,
  bool text = false,
  bool destructive = false,
  bool selected = false,
}) {
  final c = theme.colors;
  final clear = c.ground.withValues(alpha: 0);
  final night = c.brightness == Brightness.dark;
  final hovered = states.contains(WidgetState.hovered);
  final pressed = states.contains(WidgetState.pressed);
  if (states.contains(WidgetState.disabled)) {
    return (
      fill: text ? clear : c.disabled,
      edge: text ? clear : c.disabled,
      width: theme.stroke,
      foreground: c.inkFaint,
    );
  }
  if (primary || selected) {
    final base = destructive ? c.danger : c.fill;
    final on = destructive ? c.onDanger : c.onFill;
    final lightBase = base.computeLuminance() > 0.25;
    final fill = pressed
        ? cyberdeckMix(base, _black, lightBase ? 0.10 : 0.18)
        : hovered
        ? cyberdeckMix(base, _white, lightBase ? 0.10 : 0.08)
        : base;
    return (
      fill: fill,
      edge: destructive ? fill : c.fillEdge,
      width: night ? theme.stroke : theme.stroke * 1.5,
      foreground: on,
    );
  }
  final ink = destructive ? c.danger : (text ? c.lineInk : c.ink);
  final line = destructive ? c.danger : c.line;
  if (text) {
    return (
      fill: pressed
          ? ink.withValues(alpha: 0.18)
          : hovered
          ? ink.withValues(alpha: 0.09)
          : clear,
      edge: clear,
      width: 0,
      foreground: ink,
    );
  }
  if (pressed) {
    final focus = destructive ? c.danger : c.focus;
    final onPressed = cyberdeckBestInk(focus, [
      c.ground,
      _white,
      const Color(0xFF0B0912),
    ]);
    return (
      fill: focus,
      edge: focus,
      width: theme.stroke * 1.5,
      foreground: onPressed,
    );
  }
  return (
    fill: hovered ? line.withValues(alpha: 0.12) : clear,
    edge: line,
    width: theme.stroke * 1.5,
    foreground: ink,
  );
}

/// The contrasting partner ink for stepped plinths, corner locks and trace
/// lines: each palette's `line` ink in both Night and Day (falling back to
/// `focus` when `line` equals `fill`, as in Ice Night).
Color cyberdeckRailColor(CyberdeckColors colors, {bool destructive = false}) {
  if (destructive) return colors.danger;
  return colors.line == colors.fill ? colors.focus : colors.line;
}

/// The keyboard focus pips' ink: [CyberdeckColors.focus], unless that is the
/// ink controls' cut corners carry at rest ([cyberdeckRailColor], the line ink by
/// night) or near it, when the pips take the words' ink, or where that is
/// near it too (Ice and Amber by night, their locks already white or bone)
/// the line's ink for words ([CyberdeckColors.lineInk]): the first that
/// stands apart from the rest ink and reads 3:1 on the ground. Focus never
/// reads as a field, a checkbox or a switch at rest.
Color cyberdeckFocusInk(CyberdeckColors colors) {
  final rest = cyberdeckRailColor(colors);
  for (final ink in [colors.focus, colors.ink, colors.lineInk]) {
    if (cyberdeckInksApart(ink, rest) &&
        cyberdeckContrast(ink, colors.ground) >= 3) {
      return ink;
    }
  }
  return colors.focus;
}

/// Whether two inks read as different at a glance: at least 100 apart in
/// RGB (0 to 255 a channel), so white and bone, or navy and teal, do not.
bool cyberdeckInksApart(Color a, Color b) {
  final dr = (a.r - b.r) * 255;
  final dg = (a.g - b.g) * 255;
  final db = (a.b - b.b) * 255;
  return math.sqrt(dr * dr + dg * dg + db * db) >= 100;
}

/// Paints a pixel-sharp 4-point diamond centred at [center] with half-width
/// [radius].
void drawDeckDiamond(Canvas canvas, Offset center, double radius, Paint paint) {
  canvas.drawPath(
    Path()
      ..moveTo(center.dx, center.dy - radius)
      ..lineTo(center.dx + radius, center.dy)
      ..lineTo(center.dx, center.dy + radius)
      ..lineTo(center.dx - radius, center.dy)
      ..close(),
    paint,
  );
}

/// Armored HUD corner-lock brackets hugging the inside of a resolved
/// [RawCornerBorder], following any symmetric or per-corner `RawCorners`
/// override and mirroring cleanly in RTL.
class CyberdeckCornerClampsPainter extends CustomPainter {
  /// Clamps in [color] around [border].
  const CyberdeckCornerClampsPainter({
    required this.border,
    required this.color,
    required this.direction,
    this.strokeWidth = 2.0,
    this.wing = 6.0,
    this.inset = 0.5,
    this.centerTicks = false,
    this.centerTickWidth = 20.0,
    this.centerTickColor,
  });

  /// The part's resolved shape.
  final RawCornerBorder border;

  /// The clamps' ink.
  final Color color;

  /// Reading direction for resolving start/end radii.
  final TextDirection direction;

  /// Bracket stroke thickness.
  final double strokeWidth;

  /// Length of straight arms extending past each corner cut.
  final double wing;

  /// Inward inset from the box edge.
  final double inset;

  /// Whether to paint symmetric top and bottom centre datum ticks.
  final bool centerTicks;

  /// Width of the top and bottom centre datum ticks.
  final double centerTickWidth;

  /// Ink for the centre datum ticks; defaults to [color].
  final Color? centerTickColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || color.a == 0) return;
    final r = border.borderRadius.resolve(direction);
    final tl = r.topLeft.x.clamp(0.0, math.min(size.width, size.height) / 2);
    final tr = r.topRight.x.clamp(0.0, math.min(size.width, size.height) / 2);
    final br = r.bottomRight.x.clamp(
      0.0,
      math.min(size.width, size.height) / 2,
    );
    final bl = r.bottomLeft.x.clamp(0.0, math.min(size.width, size.height) / 2);

    final l = inset;
    final t = inset;
    final right = size.width - inset;
    final b = size.height - inset;

    final maxWingX = math.max(0.0, (size.width - tl - tr) / 2 - 4);
    final maxWingY = math.max(0.0, (size.height - tl - bl) / 2 - 2);
    final wx = math.min(wing, maxWingX);
    final wy = math.min(wing, maxWingY);

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt
      ..strokeJoin = StrokeJoin.miter;

    void corner(Offset p1, Offset c1, Offset c2, Offset p2) {
      final path = Path()..moveTo(p1.dx, p1.dy);
      path.lineTo(c1.dx, c1.dy);
      if (c1 != c2) path.lineTo(c2.dx, c2.dy);
      path.lineTo(p2.dx, p2.dy);
      canvas.drawPath(path, paint);
    }

    // Top-left
    corner(
      Offset(l, t + tl + wy),
      Offset(l, t + tl),
      Offset(l + tl, t),
      Offset(l + tl + wx, t),
    );
    // Top-right
    corner(
      Offset(right - tr - wx, t),
      Offset(right - tr, t),
      Offset(right, t + tr),
      Offset(right, t + tr + wy),
    );
    // Bottom-right
    corner(
      Offset(right, b - br - wy),
      Offset(right, b - br),
      Offset(right - br, b),
      Offset(right - br - wx, b),
    );
    // Bottom-left
    corner(
      Offset(l + bl + wx, b),
      Offset(l + bl, b),
      Offset(l, b - bl),
      Offset(l, b - bl - wy),
    );

    if (centerTicks && size.width > tl + tr + centerTickWidth + 24) {
      final tickPaint = Paint()..color = centerTickColor ?? color;
      final cx = size.width / 2;
      final half = centerTickWidth / 2;
      canvas.drawRect(
        Rect.fromLTWH(cx - half, t, centerTickWidth, 2),
        tickPaint,
      );
      canvas.drawRect(
        Rect.fromLTWH(cx - half, b - 2, centerTickWidth, 2),
        tickPaint,
      );
    }
  }

  @override
  bool shouldRepaint(CyberdeckCornerClampsPainter old) =>
      old.border != border ||
      old.color != color ||
      old.direction != direction ||
      old.strokeWidth != strokeWidth ||
      old.wing != wing ||
      old.inset != inset ||
      old.centerTicks != centerTicks ||
      old.centerTickWidth != centerTickWidth ||
      old.centerTickColor != centerTickColor;
}

/// A dashed chamfered schematic outline for offline / disabled controls:
/// zero ornament behind words.
class CyberdeckDashedBevelPainter extends CustomPainter {
  /// Dashed border along [border] in [color].
  const CyberdeckDashedBevelPainter({
    required this.border,
    required this.color,
    required this.direction,
    this.strokeWidth = 1.0,
    this.dash = 6.0,
    this.gap = 4.0,
  });

  /// Resolved shape.
  final RawCornerBorder border;

  /// Dash ink.
  final Color color;

  /// Reading direction.
  final TextDirection direction;

  /// Line thickness.
  final double strokeWidth;

  /// Drawn segment length.
  final double dash;

  /// Space between dashes.
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || color.a == 0) return;
    final box = (Offset.zero & size).deflate(strokeWidth / 2);
    final path = border.getOuterPath(box, textDirection: direction);
    final dashed = Path();
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        final end = math.min(d + dash, metric.length);
        dashed.addPath(metric.extractPath(d, end), Offset.zero);
        d += dash + gap;
      }
    }
    canvas.drawPath(
      dashed,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );
  }

  @override
  bool shouldRepaint(CyberdeckDashedBevelPainter old) =>
      old.border != border ||
      old.color != color ||
      old.direction != direction ||
      old.strokeWidth != strokeWidth ||
      old.dash != dash ||
      old.gap != gap;
}

/// Symmetric inward triangular cartridge notches on the start and end edges
/// of a flat cyber block (buttons, selected rows).
class CyberdeckSideNotchesPainter extends CustomPainter {
  /// Two symmetric inward triangles in [color].
  const CyberdeckSideNotchesPainter({
    required this.color,
    this.depth = 3.5,
    this.height = 8.0,
    this.inset = 1.0,
  });

  /// Notch ink.
  final Color color;

  /// How far inward each triangle points.
  final double depth;

  /// Vertical base height of each triangle.
  final double height;

  /// Horizontal inset from the outer edge.
  final double inset;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || color.a == 0 || size.height < height + 6) return;
    final cy = size.height / 2;
    final half = height / 2;
    final paint = Paint()..color = color;
    // Left edge inward triangle
    canvas.drawPath(
      Path()
        ..moveTo(inset, cy - half)
        ..lineTo(inset + depth, cy)
        ..lineTo(inset, cy + half)
        ..close(),
      paint,
    );
    // Right edge inward triangle
    canvas.drawPath(
      Path()
        ..moveTo(size.width - inset, cy - half)
        ..lineTo(size.width - inset - depth, cy)
        ..lineTo(size.width - inset, cy + half)
        ..close(),
      paint,
    );
  }

  @override
  bool shouldRepaint(CyberdeckSideNotchesPainter old) =>
      old.color != color ||
      old.depth != depth ||
      old.height != height ||
      old.inset != inset;
}

/// A flat stepped mechanical chassis rail centered strictly within the bottom
/// flat span of a control, clear of all four corner focus pips.
class CyberdeckSteppedRailPainter extends CustomPainter {
  /// A flat stepped rail in [color].
  const CyberdeckSteppedRailPainter({
    required this.color,
    required this.inset,
    this.gap = 1.5,
    this.thickness = 2.5,
  });

  /// Rail ink.
  final Color color;

  /// Horizontal inset from each side (must clear corner pips).
  final double inset;

  /// Gap below the bottom edge.
  final double gap;

  /// Rail height.
  final double thickness;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || color.a == 0) return;
    final span = size.width - inset * 2;
    if (span < 12) return;
    final y = size.height + gap;
    final paint = Paint()..color = color;
    // Chamfered-end flat rail bar
    const bevel = 2.0;
    canvas.drawPath(
      Path()
        ..moveTo(inset, y)
        ..lineTo(size.width - inset, y)
        ..lineTo(size.width - inset - bevel, y + thickness)
        ..lineTo(inset + bevel, y + thickness)
        ..close(),
      paint,
    );
  }

  @override
  bool shouldRepaint(CyberdeckSteppedRailPainter old) =>
      old.color != color ||
      old.inset != inset ||
      old.gap != gap ||
      old.thickness != thickness;
}

/// A calibrated horizontal HUD rule: main bar + symmetric double-beveled datum
/// block + micro ruler ticks + upright telemetry tail blocks + diamond end node.
class CyberdeckRuleTrackPainter extends CustomPainter {
  /// A calibrated rule track in [color] with secondary ticks in [subColor].
  const CyberdeckRuleTrackPainter({
    required this.color,
    required this.subColor,
    required this.direction,
    this.ruleWidth = 2.0,
    this.datumLength = 0.0,
    this.datumColor,
    this.showTicks = true,
    this.endDiamond = true,
    this.endInset = 0.0,
    this.tailBlockColor,
    this.tailBlockCount = 0,
  });

  /// Main rule ink.
  final Color color;

  /// Sub-track and micro-tick ink.
  final Color subColor;

  /// Reading direction.
  final TextDirection direction;

  /// Main bar height.
  final double ruleWidth;

  /// Optional thicker accent datum segment at reading start.
  final double datumLength;

  /// Accent datum segment ink.
  final Color? datumColor;

  /// Whether to paint evenly spaced micro ruler ticks.
  final bool showTicks;

  /// Whether to terminate the reading end with a diamond node.
  final bool endDiamond;

  /// Optional inward margin before the reading-end terminal diamond.
  final double endInset;

  /// Optional partner ink for telemetry tail blocks at the reading end.
  final Color? tailBlockColor;

  /// Number of upright telemetry tail blocks beside the reading-end terminal.
  final int tailBlockCount;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rtl = direction == TextDirection.rtl;
    final y = size.height - ruleWidth - 4;
    final mainPaint = Paint()..color = color;
    final subPaint = Paint()..color = subColor;
    final padEnd = endInset + (endDiamond ? 7.0 : 0.0);
    final startX = rtl ? padEnd : 0.0;
    final endX = rtl ? size.width : size.width - padEnd;

    // Main horizontal rule
    if (endX > startX) {
      canvas.drawRect(Rect.fromLTRB(startX, y, endX, y + ruleWidth), mainPaint);
    }

    // Optional symmetric double-beveled datum block at reading start
    if (datumLength > 0 && size.width > datumLength + 24) {
      final dPaint = Paint()..color = datumColor ?? color;
      const bevel = 3.0;
      final x0 = rtl ? size.width - datumLength - 4 : 4.0;
      final x1 = x0 + datumLength;
      canvas.drawPath(
        Path()
          ..moveTo(x0, y)
          ..lineTo(x1, y)
          ..lineTo(x1 - bevel, y + ruleWidth + 2)
          ..lineTo(x0 + bevel, y + ruleWidth + 2)
          ..close(),
        dPaint,
      );
    }

    // Optional upright telemetry tail blocks above the rule at the reading end
    if (tailBlockCount > 0 && size.width > 120) {
      final tPaint = Paint()..color = tailBlockColor ?? color;
      const bw = 7.0;
      const bgap = 3.0;
      const bh = 6.0;
      final baseTop = y - bh - 2.0;
      if (baseTop >= 0) {
        for (var i = 0; i < tailBlockCount; i++) {
          final offset = padEnd + 4 + i * (bw + bgap);
          final x = rtl ? offset : size.width - offset - bw;
          canvas.drawRect(Rect.fromLTWH(x, baseTop, bw, bh), tPaint);
        }
      }
    }

    // Micro ruler ticks along the underside of the rail
    if (showTicks && size.width > 48) {
      const step = 16.0;
      final tickStart = rtl ? padEnd + 8 : math.max(datumLength + 8, 8.0);
      final tickEnd = rtl
          ? size.width - math.max(datumLength + 8, 8.0)
          : size.width - padEnd - 8;
      var i = 0;
      for (var x = tickStart; x <= tickEnd; x += step, i++) {
        final h = i % 4 == 0 ? 4.0 : 2.5;
        canvas.drawRect(Rect.fromLTWH(x, y + ruleWidth + 1, 1, h), subPaint);
      }
    }

    // Diamond terminal node at the reading end
    if (endDiamond) {
      final dx = rtl ? endInset + 3.5 : size.width - endInset - 3.5;
      drawDeckDiamond(canvas, Offset(dx, y + ruleWidth / 2), 3.2, mainPaint);
    }
  }

  @override
  bool shouldRepaint(CyberdeckRuleTrackPainter old) =>
      old.color != color ||
      old.subColor != subColor ||
      old.direction != direction ||
      old.ruleWidth != ruleWidth ||
      old.datumLength != datumLength ||
      old.datumColor != datumColor ||
      old.showTicks != showTicks ||
      old.endDiamond != endDiamond ||
      old.endInset != endInset ||
      old.tailBlockColor != tailBlockColor ||
      old.tailBlockCount != tailBlockCount;
}

/// Contrast-certified HUD grid line ink for the page ground:
/// - Night: `rule` blended at 44% over `ground` (min text contrast >= 5.0:1),
///   low enough that a line beside a figure never reads as one of its strokes.
/// - Day: pure white (`raised`) drafting lines over warm paper (min text
///   contrast >= 5.7:1, higher than plain ground).
Color cyberdeckGridLineColor(CyberdeckColors colors) =>
    colors.brightness == Brightness.dark
    // A line beside a figure on the open ground never reads as one of its
    // strokes (a 3 as a ]).
    ? Color.alphaBlend(colors.rule.withValues(alpha: 0.44), colors.ground)
    : colors.raised;

/// Quieter half-strength orthogonal grid line ink for [CyberdeckGrid.faint]:
/// even closer to `ground` so text contrast stays strictly above 5.2:1.
Color cyberdeckGridLineColorFaint(CyberdeckColors colors) =>
    colors.brightness == Brightness.dark
    ? Color.alphaBlend(colors.rule.withValues(alpha: 0.22), colors.ground)
    : Color.alphaBlend(colors.raised.withValues(alpha: 0.55), colors.ground);

/// Contrast-certified HUD intersection reticle ink behind content:
/// - Night: `rule` blended at 72% over `ground`, a step above the grid
///   line as the line is above the ground, so an arm beside a figure never
///   reads as one of its strokes (min text contrast >= 4.52:1).
/// - Day: `rule` blended at 24% over `ground` (min text contrast >= 4.58:1).
Color cyberdeckGridNodeColor(CyberdeckColors colors) =>
    colors.brightness == Brightness.dark
    ? Color.alphaBlend(colors.rule.withValues(alpha: 0.72), colors.ground)
    : Color.alphaBlend(colors.rule.withValues(alpha: 0.24), colors.ground);

/// Tracks bus-tapping widgets (section headers, hero cards, data frames)
/// inside a [CyberdeckScreen], activating the vertical bus spine only when at
/// least two nodes are mounted so 0-node and single-node screens never paint
/// an orphan bus line.
class CyberdeckBusRegistry extends ChangeNotifier {
  /// An empty registry: no node plugs into the bus yet.
  CyberdeckBusRegistry();

  final Set<Object> _tokens = {};
  bool _disposed = false;
  bool _scheduled = false;

  /// Whether at least two descendants plug into this screen's bus.
  bool get hasNodes => _tokens.length >= 2;

  /// Registers [token] on mount.
  void attach(Object token) {
    final before = hasNodes;
    _tokens.add(token);
    if (before != hasNodes) _notifyAsync();
  }

  /// Unregisters [token] on unmount.
  void detach(Object token) {
    final before = hasNodes;
    _tokens.remove(token);
    if (before != hasNodes) _notifyAsync();
  }

  void _notifyAsync() {
    if (_disposed || _scheduled) return;
    _scheduled = true;
    scheduleMicrotask(() {
      _scheduled = false;
      if (!_disposed) notifyListeners();
    });
  }

  @override
  void dispose() {
    _disposed = true;
    _tokens.clear();
    super.dispose();
  }
}

/// Inherited screen-level bus geometry provided by [CyberdeckScreen] so
/// section headers, hero cards and data frames plug straight into the
/// start-edge vertical bus line without hard-coding page margins.
class CyberdeckScreenBusScope extends InheritedWidget {
  /// Exposes [busOffset] (distance from padded content start back to the
  /// vertical HUD bus spine) and [registry] to descendants.
  const CyberdeckScreenBusScope({
    super.key,
    required this.busOffset,
    required this.busColor,
    required this.nodeColor,
    required this.registry,
    required this.enabled,
    this.scopeKey,
    this.startMargin,
    required super.child,
  });

  /// Logical distance from content start edge to the vertical bus spine.
  final double busOffset;

  /// Trace stroke ink.
  final Color busColor;

  /// Diamond junction node ink.
  final Color nodeColor;

  /// Screen-owned registry tracking mounted bus nodes.
  final CyberdeckBusRegistry registry;

  /// Whether descendants may tap into the start-edge bus.
  final bool enabled;

  /// Key on the screen's viewport container used to verify a node actually
  /// aligns with the start margin before painting a bus tap (suppressing
  /// floating stubs in secondary columns or detail panes).
  final GlobalKey? scopeKey;

  /// Expected distance from [scopeKey]'s start edge to a start-aligned block.
  final double? startMargin;

  /// Nearest bus scope, or null outside [CyberdeckScreen].
  static CyberdeckScreenBusScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CyberdeckScreenBusScope>();

  @override
  bool updateShouldNotify(CyberdeckScreenBusScope old) =>
      old.busOffset != busOffset ||
      old.busColor != busColor ||
      old.nodeColor != nodeColor ||
      old.registry != registry ||
      old.enabled != enabled ||
      old.scopeKey != scopeKey ||
      old.startMargin != startMargin;
}

/// Registers a major block (section header, hero card, data frame) with the
/// enclosing [CyberdeckScreen]'s [CyberdeckBusRegistry] and paints its connecting
/// trace + diamond junction onto the vertical start-edge bus spine.
class CyberdeckBusNode extends StatefulWidget {
  /// Connects [child] to the enclosing screen's vertical bus at height [tapY].
  const CyberdeckBusNode({
    super.key,
    required this.tapY,
    required this.traceColor,
    this.strokeWidth = 2.0,
    this.nodeRadius = 3.6,
    required this.child,
  });

  /// Vertical position of the tap relative to [child]'s top edge.
  final double tapY;

  /// Connecting line ink.
  final Color traceColor;

  /// Connecting line thickness.
  final double strokeWidth;

  /// Half-width of the junction diamond on the vertical bus spine.
  final double nodeRadius;

  /// The block plugging into the bus.
  final Widget child;

  @override
  State<CyberdeckBusNode> createState() => _DeckBusNodeState();
}

class _DeckBusNodeState extends State<CyberdeckBusNode> {
  CyberdeckBusRegistry? _registry;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = CyberdeckScreenBusScope.maybeOf(context);
    final next = scope != null && scope.enabled ? scope.registry : null;
    if (_registry != next) {
      _registry?.detach(this);
      _registry = next;
      _registry?.attach(this);
    }
  }

  @override
  void dispose() {
    _registry?.detach(this);
    _registry = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scope = CyberdeckScreenBusScope.maybeOf(context);
    if (scope == null || !scope.enabled || scope.busOffset <= 0) {
      return widget.child;
    }
    return ListenableBuilder(
      listenable: scope.registry,
      child: widget.child,
      builder: (context, child) {
        if (!scope.registry.hasNodes) return child!;
        return _DeckBusTapBox(
          busOffset: scope.busOffset,
          tapY: widget.tapY,
          traceColor: widget.traceColor,
          nodeColor: scope.nodeColor,
          direction: Directionality.of(context),
          strokeWidth: widget.strokeWidth,
          nodeRadius: widget.nodeRadius,
          scopeKey: scope.scopeKey,
          startMargin: scope.startMargin,
          child: child,
        );
      },
    );
  }
}

class _DeckBusTapBox extends SingleChildRenderObjectWidget {
  const _DeckBusTapBox({
    required this.busOffset,
    required this.tapY,
    required this.traceColor,
    required this.nodeColor,
    required this.direction,
    required this.strokeWidth,
    required this.nodeRadius,
    required this.scopeKey,
    required this.startMargin,
    super.child,
  });

  final double busOffset;
  final double tapY;
  final Color traceColor;
  final Color nodeColor;
  final TextDirection direction;
  final double strokeWidth;
  final double nodeRadius;
  final GlobalKey? scopeKey;
  final double? startMargin;

  @override
  _RenderDeckBusTap createRenderObject(BuildContext context) =>
      _RenderDeckBusTap(
        busOffset,
        tapY,
        traceColor,
        nodeColor,
        direction,
        strokeWidth,
        nodeRadius,
        scopeKey,
        startMargin,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderDeckBusTap renderObject,
  ) {
    renderObject
      ..busOffset = busOffset
      ..tapY = tapY
      ..traceColor = traceColor
      ..nodeColor = nodeColor
      ..direction = direction
      ..strokeWidth = strokeWidth
      ..nodeRadius = nodeRadius
      ..scopeKey = scopeKey
      ..startMargin = startMargin;
  }
}

class _RenderDeckBusTap extends RenderProxyBox {
  _RenderDeckBusTap(
    this._busOffset,
    this._tapY,
    this._traceColor,
    this._nodeColor,
    this._direction,
    this._strokeWidth,
    this._nodeRadius,
    this._scopeKey,
    this._startMargin,
  );

  double _busOffset;
  double _tapY;
  Color _traceColor;
  Color _nodeColor;
  TextDirection _direction;
  double _strokeWidth;
  double _nodeRadius;
  GlobalKey? _scopeKey;
  double? _startMargin;

  set busOffset(double v) {
    if (_busOffset == v) return;
    _busOffset = v;
    markNeedsPaint();
  }

  set tapY(double v) {
    if (_tapY == v) return;
    _tapY = v;
    markNeedsPaint();
  }

  set traceColor(Color v) {
    if (_traceColor == v) return;
    _traceColor = v;
    markNeedsPaint();
  }

  set nodeColor(Color v) {
    if (_nodeColor == v) return;
    _nodeColor = v;
    markNeedsPaint();
  }

  set direction(TextDirection v) {
    if (_direction == v) return;
    _direction = v;
    markNeedsPaint();
  }

  set strokeWidth(double v) {
    if (_strokeWidth == v) return;
    _strokeWidth = v;
    markNeedsPaint();
  }

  set nodeRadius(double v) {
    if (_nodeRadius == v) return;
    _nodeRadius = v;
    markNeedsPaint();
  }

  set scopeKey(GlobalKey? v) {
    if (_scopeKey == v) return;
    _scopeKey = v;
    markNeedsPaint();
  }

  set startMargin(double? v) {
    if (_startMargin == v) return;
    _startMargin = v;
    markNeedsPaint();
  }

  bool _alignedToStartBus() {
    final key = _scopeKey;
    final margin = _startMargin;
    if (key == null || margin == null) return true;
    final ro = key.currentContext?.findRenderObject();
    if (ro is! RenderBox || !ro.hasSize || !ro.attached) return true;
    final startDelta = _direction == TextDirection.rtl
        ? ro.size.width - localToGlobal(Offset(size.width, 0), ancestor: ro).dx
        : localToGlobal(Offset.zero, ancestor: ro).dx;
    return (startDelta - margin).abs() <= 2.5;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_alignedToStartBus()) {
      context.canvas
        ..save()
        ..translate(offset.dx, offset.dy);
      CyberdeckBusTapPainter(
        busOffset: _busOffset,
        tapY: _tapY,
        traceColor: _traceColor,
        nodeColor: _nodeColor,
        direction: _direction,
        strokeWidth: _strokeWidth,
        nodeRadius: _nodeRadius,
      ).paint(context.canvas, size);
      context.canvas.restore();
    }
    super.paint(context, offset);
  }
}

/// Paints a crisp horizontal connecting trace + solid diamond junction node
/// plugging a major block (section header, hero card, data frame) into the
/// vertical start-edge HUD bus line.
class CyberdeckBusTapPainter extends CustomPainter {
  /// Connects from the part's start edge back by [busOffset] at height [tapY].
  const CyberdeckBusTapPainter({
    required this.busOffset,
    required this.tapY,
    required this.traceColor,
    required this.nodeColor,
    required this.direction,
    this.strokeWidth = 2.0,
    this.nodeRadius = 3.6,
  });

  /// Distance back to the vertical bus rail; 0 paints nothing.
  final double busOffset;

  /// Vertical position of the tap relative to this part's top edge.
  final double tapY;

  /// Connecting line ink.
  final Color traceColor;

  /// Junction diamond ink.
  final Color nodeColor;

  /// Reading direction.
  final TextDirection direction;

  /// Connecting line thickness.
  final double strokeWidth;

  /// Half-width of the junction diamond sitting on the vertical bus rail.
  final double nodeRadius;

  @override
  void paint(Canvas canvas, Size size) {
    if (busOffset <= 0 || size.isEmpty) return;
    final rtl = direction == TextDirection.rtl;
    final y = tapY
        .clamp(nodeRadius, math.max(nodeRadius, size.height - 2))
        .toDouble();
    final partEdgeX = rtl ? size.width : 0.0;
    final busX = rtl ? size.width + busOffset : -busOffset;
    canvas.drawLine(
      Offset(busX, y),
      Offset(partEdgeX, y),
      Paint()
        ..color = traceColor
        ..strokeWidth = strokeWidth
        ..style = PaintingStyle.stroke,
    );
    drawDeckDiamond(
      canvas,
      Offset(busX, y),
      nodeRadius,
      Paint()..color = nodeColor,
    );
  }

  @override
  bool shouldRepaint(CyberdeckBusTapPainter old) =>
      old.busOffset != busOffset ||
      old.tapY != tapY ||
      old.traceColor != traceColor ||
      old.nodeColor != nodeColor ||
      old.direction != direction ||
      old.strokeWidth != strokeWidth ||
      old.nodeRadius != nodeRadius;
}

/// Architectural top trim rail for HUD mastheads (AppBar & Sidebar):
/// full-width rule anchored by a symmetric double-beveled accent crown and
/// matching double-beveled partner bar.
class CyberdeckTopTrimPainter extends CustomPainter {
  /// Top trim rail in [accentColor] + [partnerColor] over [ruleColor].
  const CyberdeckTopTrimPainter({
    required this.accentColor,
    required this.partnerColor,
    required this.ruleColor,
    required this.direction,
    this.crownLength = 96.0,
    this.showCrowns = true,
  });

  /// Primary crown fill ink.
  final Color accentColor;

  /// Secondary partner bar ink.
  final Color partnerColor;

  /// Full-width base hairline ink.
  final Color ruleColor;

  /// Reading direction.
  final TextDirection direction;

  /// Width of the solid accent bar.
  final double crownLength;

  /// Whether to paint the double-beveled accent crown and partner bar.
  final bool showCrowns;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rtl = direction == TextDirection.rtl;
    // Full-width base top rule
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, 1.5),
      Paint()..color = ruleColor,
    );
    if (!showCrowns) return;
    final crown = math.min(crownLength, size.width * 0.45);
    const h = 4.0;
    const bevel = 4.0;
    final accentPaint = Paint()..color = accentColor;
    final partnerPaint = Paint()..color = partnerColor;
    const lead = 4.0;
    final x0 = rtl ? size.width - lead - crown : lead;
    final x1 = x0 + crown;
    canvas.drawPath(
      Path()
        ..moveTo(x0, 0)
        ..lineTo(x1, 0)
        ..lineTo(x1 - bevel, h)
        ..lineTo(x0 + bevel, h)
        ..close(),
      accentPaint,
    );
    if (size.width > crown + 36) {
      const pw = 20.0;
      const pgap = CyberdeckSpacing.small;
      final px0 = rtl ? x0 - pgap - pw : x1 + pgap;
      final px1 = px0 + pw;
      canvas.drawPath(
        Path()
          ..moveTo(px0, 0)
          ..lineTo(px1, 0)
          ..lineTo(px1 - 3, h)
          ..lineTo(px0 + 3, h)
          ..close(),
        partnerPaint,
      );
    }
  }

  @override
  bool shouldRepaint(CyberdeckTopTrimPainter old) =>
      old.accentColor != accentColor ||
      old.partnerColor != partnerColor ||
      old.ruleColor != ruleColor ||
      old.direction != direction ||
      old.crownLength != crownLength ||
      old.showCrowns != showCrowns;
}

/// Full-bleed HUD coordinate grid field for [CyberdeckScreen]:
/// - Under the content region: strictly contrast-certified grid lines and
///   major intersection `+` reticles (>= 4.5:1 text contrast everywhere).
/// - In open desktop bays beyond [contentSpan] (zero text): higher-contrast
///   diagnostic grid, vertical bay boundary rail, graduated outer calibration
///   ruler scale, and corner reticle markers.
class CyberdeckHudGridPainter extends CustomPainter {
  /// HUD coordinate field over [size].
  const CyberdeckHudGridPainter({
    required this.gridColor,
    required this.nodeColor,
    required this.openBayRuleColor,
    required this.openBayReticleColor,
    required this.accentColor,
    required this.direction,
    required this.cell,
    required this.contentSpan,
    this.showNodes = true,
    this.showOpenBay = true,
    this.showRuler = true,
  });

  /// Contrast-certified orthogonal grid line ink.
  final Color gridColor;

  /// Contrast-certified intersection reticle ink.
  final Color nodeColor;

  /// Stronger structural grid ink for empty open bays (no text).
  final Color openBayRuleColor;

  /// Crosshair reticle ink for empty open bays.
  final Color openBayReticleColor;

  /// Accent ink for outer bay calibration diamonds and datum ticks.
  final Color accentColor;

  /// Reading direction.
  final TextDirection direction;

  /// Grid cell pitch in logical pixels.
  final double cell;

  /// Width of the primary content column (maxWidth + 2 * margin).
  final double contentSpan;

  /// Whether to paint major intersection `+` crosshairs.
  final bool showNodes;

  /// Whether to paint the stronger open desktop diagnostic bay beyond [contentSpan].
  final bool showOpenBay;

  /// Whether to paint the far-edge graduated calibration ruler in the open bay.
  final bool showRuler;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rtl = direction == TextDirection.rtl;
    final hasOpenBay =
        showOpenBay && contentSpan.isFinite && size.width - contentSpan > 96;
    final bayX = rtl ? size.width - contentSpan : contentSpan;

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    final nodePaint = Paint()
      ..color = nodeColor
      ..strokeWidth = 1;

    // 1. Contrast-certified orthogonal coordinate grid across the full ground
    for (var x = cell; x < size.width; x += cell) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (var y = cell; y < size.height; y += cell) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // 2. Crisp `+` crosshairs at every 2nd grid intersection
    final majorStep = cell * 2;
    if (showNodes) {
      const arm = 4.0;
      for (var x = cell; x < size.width; x += majorStep) {
        for (var y = cell; y < size.height; y += majorStep) {
          canvas
            ..drawLine(Offset(x - arm, y), Offset(x + arm, y), nodePaint)
            ..drawLine(Offset(x, y - arm), Offset(x, y + arm), nodePaint);
        }
      }
    }

    // 3. Open exterior diagnostic bay on wide screens (zero text lives here)
    if (hasOpenBay) {
      final bayRect = rtl
          ? Rect.fromLTRB(0, 0, bayX, size.height)
          : Rect.fromLTRB(bayX, 0, size.width, size.height);
      canvas
        ..save()
        ..clipRect(bayRect);
      final bayGrid = Paint()
        ..color = openBayRuleColor
        ..strokeWidth = 1;
      final bayReticle = Paint()
        ..color = openBayReticleColor
        ..strokeWidth = 1.2;
      for (var x = cell; x < size.width; x += cell) {
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), bayGrid);
      }
      for (var y = cell; y < size.height; y += cell) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), bayGrid);
      }
      for (var x = cell; x < size.width; x += majorStep) {
        for (var y = cell; y < size.height; y += majorStep) {
          canvas
            ..drawLine(Offset(x - 6, y), Offset(x + 6, y), bayReticle)
            ..drawLine(Offset(x, y - 6), Offset(x, y + 6), bayReticle);
        }
      }
      // Subtle diagonal calibration hatch wedge in far bottom corner of open bay
      final wedgePaint = Paint()
        ..color = openBayRuleColor
        ..strokeWidth = 1.5;
      for (var d = 12.0; d <= 60.0; d += 10.0) {
        if (!rtl) {
          canvas.drawLine(
            Offset(size.width - d, size.height),
            Offset(size.width, size.height - d),
            wedgePaint,
          );
        } else {
          canvas.drawLine(
            Offset(d, size.height),
            Offset(0, size.height - d),
            wedgePaint,
          );
        }
      }
      canvas.restore();

      // Vertical bay boundary rail separating content bay from open field
      canvas.drawLine(
        Offset(bayX, 12),
        Offset(bayX, size.height - 12),
        Paint()
          ..color = openBayRuleColor
          ..strokeWidth = 1.5,
      );
      drawDeckDiamond(
        canvas,
        Offset(bayX, 14),
        3.2,
        Paint()..color = accentColor,
      );
      drawDeckDiamond(
        canvas,
        Offset(bayX, size.height - 14),
        3.2,
        Paint()..color = accentColor,
      );

      // Far-edge graduated vertical calibration ruler rail
      if (showRuler) {
        final rulerX = rtl ? 14.0 : size.width - 14.0;
        canvas.drawLine(
          Offset(rulerX, 34),
          Offset(rulerX, size.height - 34),
          Paint()
            ..color = openBayRuleColor
            ..strokeWidth = 1,
        );
        var idx = 0;
        for (var y = 40.0; y < size.height - 36; y += 16.0, idx++) {
          final major = idx % 4 == 0;
          final len = major ? 10.0 : 5.0;
          final rx = rtl ? rulerX : rulerX - len;
          canvas.drawRect(
            Rect.fromLTWH(rx, y, len, major ? 1.5 : 1.0),
            Paint()..color = major ? openBayReticleColor : openBayRuleColor,
          );
        }
        // Mid-rail accent diamond datum
        drawDeckDiamond(
          canvas,
          Offset(rulerX, size.height / 2),
          3.6,
          Paint()..color = accentColor,
        );
      }
    }
  }

  @override
  bool shouldRepaint(CyberdeckHudGridPainter old) =>
      old.gridColor != gridColor ||
      old.nodeColor != nodeColor ||
      old.openBayRuleColor != openBayRuleColor ||
      old.openBayReticleColor != openBayReticleColor ||
      old.accentColor != accentColor ||
      old.direction != direction ||
      old.cell != cell ||
      old.contentSpan != contentSpan ||
      old.showNodes != showNodes ||
      old.showOpenBay != showOpenBay ||
      old.showRuler != showRuler;
}

/// Caches [CyberdeckHudGridPainter] into a [ui.Picture] per `(size, configuration)`
/// inside a [RepaintBoundary] so scrolling repaints zero grid geometry.
class CyberdeckCachedHudGrid extends StatefulWidget {
  /// A cached HUD grid layer.
  const CyberdeckCachedHudGrid({
    super.key,
    required this.gridColor,
    required this.nodeColor,
    required this.openBayRuleColor,
    required this.openBayReticleColor,
    required this.accentColor,
    required this.direction,
    required this.cell,
    required this.contentSpan,
    this.showNodes = true,
    this.showOpenBay = true,
    this.showRuler = true,
  });

  /// Contrast-certified orthogonal grid line ink.
  final Color gridColor;

  /// Contrast-certified intersection reticle ink.
  final Color nodeColor;

  /// Stronger structural grid ink for empty open bays (no text).
  final Color openBayRuleColor;

  /// Crosshair reticle ink for empty open bays.
  final Color openBayReticleColor;

  /// Accent ink for outer bay calibration diamonds and datum ticks.
  final Color accentColor;

  /// Reading direction.
  final TextDirection direction;

  /// Grid cell pitch in logical pixels.
  final double cell;

  /// Width of the primary content column (`double.infinity` for full-width).
  final double contentSpan;

  /// Whether to paint major intersection `+` crosshairs.
  final bool showNodes;

  /// Whether to paint the open desktop diagnostic bay beyond [contentSpan].
  final bool showOpenBay;

  /// Whether to paint the far-edge calibration ruler in the open bay.
  final bool showRuler;

  /// Number of times a grid [ui.Picture] was recorded (for scroll-cost tests).
  @visibleForTesting
  static int recordCount = 0;

  /// Number of times the cached grid painter executed `paint` (for tests).
  @visibleForTesting
  static int paintCount = 0;

  /// Resets [recordCount] and [paintCount] before a measurement.
  @visibleForTesting
  static void resetPaintMetrics() {
    recordCount = 0;
    paintCount = 0;
  }

  @override
  State<CyberdeckCachedHudGrid> createState() => _DeckCachedHudGridState();
}

class _DeckCachedHudGridState extends State<CyberdeckCachedHudGrid> {
  ui.Picture? _picture;
  Size? _cachedSize;

  void _invalidate() {
    _picture?.dispose();
    _picture = null;
    _cachedSize = null;
  }

  @override
  void didUpdateWidget(CyberdeckCachedHudGrid old) {
    super.didUpdateWidget(old);
    if (old.gridColor != widget.gridColor ||
        old.nodeColor != widget.nodeColor ||
        old.openBayRuleColor != widget.openBayRuleColor ||
        old.openBayReticleColor != widget.openBayReticleColor ||
        old.accentColor != widget.accentColor ||
        old.direction != widget.direction ||
        old.cell != widget.cell ||
        old.contentSpan != widget.contentSpan ||
        old.showNodes != widget.showNodes ||
        old.showOpenBay != widget.showOpenBay ||
        old.showRuler != widget.showRuler) {
      _invalidate();
    }
  }

  @override
  void dispose() {
    _invalidate();
    super.dispose();
  }

  ui.Picture _pictureFor(Size size) {
    if (_picture != null && _cachedSize == size) return _picture!;
    _invalidate();
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, Offset.zero & size);
    CyberdeckHudGridPainter(
      gridColor: widget.gridColor,
      nodeColor: widget.nodeColor,
      openBayRuleColor: widget.openBayRuleColor,
      openBayReticleColor: widget.openBayReticleColor,
      accentColor: widget.accentColor,
      direction: widget.direction,
      cell: widget.cell,
      contentSpan: widget.contentSpan,
      showNodes: widget.showNodes,
      showOpenBay: widget.showOpenBay,
      showRuler: widget.showRuler,
    ).paint(canvas, size);
    _picture = recorder.endRecording();
    _cachedSize = size;
    CyberdeckCachedHudGrid.recordCount++;
    return _picture!;
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      painter: _PictureReplayPainter(
        gridColor: widget.gridColor,
        nodeColor: widget.nodeColor,
        openBayRuleColor: widget.openBayRuleColor,
        openBayReticleColor: widget.openBayReticleColor,
        accentColor: widget.accentColor,
        direction: widget.direction,
        cell: widget.cell,
        contentSpan: widget.contentSpan,
        showNodes: widget.showNodes,
        showOpenBay: widget.showOpenBay,
        showRuler: widget.showRuler,
        pictureFor: _pictureFor,
      ),
    ),
  );
}

class _PictureReplayPainter extends CustomPainter {
  const _PictureReplayPainter({
    required this.gridColor,
    required this.nodeColor,
    required this.openBayRuleColor,
    required this.openBayReticleColor,
    required this.accentColor,
    required this.direction,
    required this.cell,
    required this.contentSpan,
    required this.showNodes,
    required this.showOpenBay,
    required this.showRuler,
    required this.pictureFor,
  });

  final Color gridColor;
  final Color nodeColor;
  final Color openBayRuleColor;
  final Color openBayReticleColor;
  final Color accentColor;
  final TextDirection direction;
  final double cell;
  final double contentSpan;
  final bool showNodes;
  final bool showOpenBay;
  final bool showRuler;
  final ui.Picture Function(Size size) pictureFor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    CyberdeckCachedHudGrid.paintCount++;
    canvas.drawPicture(pictureFor(size));
  }

  @override
  bool shouldRepaint(_PictureReplayPainter old) =>
      old.gridColor != gridColor ||
      old.nodeColor != nodeColor ||
      old.openBayRuleColor != openBayRuleColor ||
      old.openBayReticleColor != openBayReticleColor ||
      old.accentColor != accentColor ||
      old.direction != direction ||
      old.cell != cell ||
      old.contentSpan != contentSpan ||
      old.showNodes != showNodes ||
      old.showOpenBay != showOpenBay ||
      old.showRuler != showRuler;
}

/// Armored HUD viewport enclosure + continuous vertical start-edge bus line
/// framing a [CyberdeckScreen] viewport.
///
/// On compact phone widths [showBrackets] is false so only one bracket system
/// (the cards' and data frames' own corner locks) is shown. The vertical bus
/// line paints only when [showBusOverride] is true or [registry] reports active
/// bus nodes, preventing stray lines on plain screens.
class CyberdeckViewportFramePainter extends CustomPainter {
  /// Viewport frame in [bracketColor] and [busColor] with hairline [ruleColor].
  CyberdeckViewportFramePainter({
    required this.bracketColor,
    required this.busColor,
    required this.ruleColor,
    required this.tickColor,
    required this.direction,
    required this.busInset,
    required this.bracketArm,
    required this.showBrackets,
    required this.showBusOverride,
    required this.registry,
    this.showTicks = true,
  }) : super(repaint: registry);

  /// Armored corner-lock bracket ink.
  final Color bracketColor;

  /// Continuous start-edge bus line ink.
  final Color busColor;

  /// Perimeter hairline ink.
  final Color ruleColor;

  /// Micro ruler tick ink along the start bus spine.
  final Color tickColor;

  /// Reading direction.
  final TextDirection direction;

  /// Inset from viewport edge to the frame perimeter / vertical bus line.
  final double busInset;

  /// Arm length of the 4 symmetric armored viewport corner brackets.
  final double bracketArm;

  /// Whether to paint the 4 outer viewport corner brackets (tablet/desktop).
  final bool showBrackets;

  /// Explicit bus override; null automatically tracks [CyberdeckBusRegistry.hasNodes].
  final bool? showBusOverride;

  /// Registry tracking mounted bus-tapping headers/frames.
  final CyberdeckBusRegistry registry;

  /// Whether to paint micro ruler ticks along the start bus spine.
  final bool showTicks;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 60 || size.height < 60) return;
    final rtl = direction == TextDirection.rtl;
    final drawBus = showBusOverride ?? registry.hasNodes;
    final l = busInset;
    final r = size.width - busInset;
    const t = 6.0;
    final b = size.height - 6.0;

    // 1. Continuous vertical HUD bus spine along reading start (only when nodes exist)
    if (drawBus) {
      final busX = rtl ? r : l;
      final topY = showBrackets ? t + bracketArm : 10.0;
      final botY = showBrackets ? b - bracketArm : size.height - 10.0;
      if (botY > topY) {
        canvas.drawLine(
          Offset(busX, topY),
          Offset(busX, botY),
          Paint()
            ..color = busColor
            ..strokeWidth = showBrackets ? 2.0 : 1.5,
        );
        if (!showBrackets) {
          final cap = Paint()..color = bracketColor;
          drawDeckDiamond(canvas, Offset(busX, topY), 2.4, cap);
          drawDeckDiamond(canvas, Offset(busX, botY), 2.4, cap);
        }
        if (showTicks) {
          final tickPaint = Paint()..color = tickColor;
          var i = 0;
          for (var y = topY + 24; y < botY - 12; y += 24, i++) {
            final len = i % 2 == 0 ? 3.5 : 2.0;
            final tx = rtl ? busX + 1.5 : busX - 1.5 - len;
            canvas.drawRect(Rect.fromLTWH(tx, y, len, 1), tickPaint);
          }
        }
      }
    }

    if (!showBrackets) return;

    // Quiet end-edge perimeter hairline balancing the viewport
    final endX = rtl ? l : r;
    canvas.drawLine(
      Offset(endX, t + bracketArm),
      Offset(endX, b - bracketArm),
      Paint()
        ..color = ruleColor
        ..strokeWidth = 1.0,
    );

    // 2. Four symmetric armored corner-lock L-brackets (3 px stroke)
    final bp = Paint()
      ..color = bracketColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.square
      ..strokeJoin = StrokeJoin.miter;
    final a = bracketArm;
    // Top-left
    canvas.drawPath(
      Path()
        ..moveTo(l, t + a)
        ..lineTo(l, t)
        ..lineTo(l + a, t),
      bp,
    );
    // Top-right
    canvas.drawPath(
      Path()
        ..moveTo(r - a, t)
        ..lineTo(r, t)
        ..lineTo(r, t + a),
      bp,
    );
    // Bottom-right
    canvas.drawPath(
      Path()
        ..moveTo(r, b - a)
        ..lineTo(r, b)
        ..lineTo(r - a, b),
      bp,
    );
    // Bottom-left
    canvas.drawPath(
      Path()
        ..moveTo(l + a, b)
        ..lineTo(l, b)
        ..lineTo(l, b - a),
      bp,
    );

    // Bottom horizontal telemetry datum bar centered on the bottom viewport edge
    if (size.width > 200) {
      final cx = size.width / 2;
      canvas.drawRect(
        Rect.fromLTWH(cx - 24, b - 1, 48, 2),
        Paint()..color = ruleColor,
      );
      drawDeckDiamond(
        canvas,
        Offset(cx, b),
        3.0,
        Paint()..color = bracketColor,
      );
    }
  }

  @override
  bool shouldRepaint(CyberdeckViewportFramePainter old) =>
      old.bracketColor != bracketColor ||
      old.busColor != busColor ||
      old.ruleColor != ruleColor ||
      old.tickColor != tickColor ||
      old.direction != direction ||
      old.busInset != busInset ||
      old.bracketArm != bracketArm ||
      old.showBrackets != showBrackets ||
      old.showBusOverride != showBusOverride ||
      old.registry != registry ||
      old.showTicks != showTicks;
}
