/// Carbon's planes: what every part stands on. A part is a flat plane of
/// colour, one step from the plane under it, square unless the theme opens
/// its radius; no shadow lifts it. A rule along one side says what a part
/// is or where you are: a field's rule at its foot, the chosen tab's under
/// it, the chosen place's at its start, the focused part's at its foot.
library;

import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// A side of a part's box, start and end following the reading direction.
///
/// {@category Theme}
enum CarbonSide {
  /// The top edge.
  top,

  /// The bottom edge.
  bottom,

  /// The inline start: the left in a left-to-right page, the right in a
  /// right-to-left one.
  start,

  /// The inline end.
  end,
}

/// A rule along one side of a part: [color], [width] thick, held [inset]
/// in from the side's two ends and [offset] in from the side itself.
///
/// ```dart
/// const CarbonLine(side: CarbonSide.bottom, color: Color(0xFF8A8A8A))
/// ```
///
/// {@category Theme}
@immutable
class CarbonLine {
  /// A rule along [side].
  const CarbonLine({
    required this.side,
    required this.color,
    this.width = 1,
    this.inset = 0,
    this.offset = 0,
  });

  /// Which side it runs along.
  final CarbonSide side;

  /// Its colour.
  final Color color;

  /// Its thickness.
  final double width;

  /// How far in from each end of the side it stops.
  final double inset;

  /// How far in from the side it runs.
  final double offset;

  /// Between [a] and [b] at [t]; a rule on another side does not blend.
  static CarbonLine lerp(CarbonLine a, CarbonLine b, double t) => CarbonLine(
    side: t < 0.5 ? a.side : b.side,
    color: Color.lerp(a.color, b.color, t)!,
    width: lerpDouble(a.width, b.width, t)!,
    inset: lerpDouble(a.inset, b.inset, t)!,
    offset: lerpDouble(a.offset, b.offset, t)!,
  );

  /// The rule's rectangle in [rect], start and end read in [direction].
  Rect rectIn(Rect rect, TextDirection direction) {
    final rtl = direction == TextDirection.rtl;
    final s = switch (side) {
      CarbonSide.start => rtl ? AxisDirection.right : AxisDirection.left,
      CarbonSide.end => rtl ? AxisDirection.left : AxisDirection.right,
      CarbonSide.top => AxisDirection.up,
      CarbonSide.bottom => AxisDirection.down,
    };
    return switch (s) {
      AxisDirection.up => Rect.fromLTWH(
        rect.left + inset,
        rect.top + offset,
        rect.width - inset * 2,
        width,
      ),
      AxisDirection.down => Rect.fromLTWH(
        rect.left + inset,
        rect.bottom - offset - width,
        rect.width - inset * 2,
        width,
      ),
      AxisDirection.left => Rect.fromLTWH(
        rect.left + offset,
        rect.top + inset,
        width,
        rect.height - inset * 2,
      ),
      AxisDirection.right => Rect.fromLTWH(
        rect.right - offset - width,
        rect.top + inset,
        width,
        rect.height - inset * 2,
      ),
    };
  }

  @override
  bool operator ==(Object other) =>
      other is CarbonLine &&
      other.side == side &&
      other.color == color &&
      other.width == width &&
      other.inset == inset &&
      other.offset == offset;

  @override
  int get hashCode => Object.hash(side, color, width, inset, offset);
}

/// What Carbon paints for a part: the plane ([fill]), a [overlayColor] over it (a
/// pointer's, a finger's, a choice's), a frame round it in [edge] (a
/// checkbox's box, an outlined key, a ruled surface), and [rules] along its
/// sides. A [round] part is a circle or a pill; [radii] round a box's
/// corners; a [shape] (any [ShapeBorder], a style's) stands in for the box.
/// [shadows] are cast only by what floats: a menu, a toast.
///
/// ```dart
/// CarbonDecoration(fill: colors.layer01, rules: [CarbonLine(side: CarbonSide.bottom, color: colors.borderStrong01)])
/// ```
///
/// {@category Theme}
typedef CarbonDecoration = CarbonInk;

/// The same as [CarbonDecoration], under its old name.
///
/// {@category Theme}
@Deprecated('Use CarbonDecoration. This was deprecated in carbon_ui 0.2.1.')
@immutable
class CarbonInk {
  /// A part's plane.
  const CarbonInk({
    this.fill,
    this.edge,
    this.stroke = 1,
    Color? overlayColor,
    @Deprecated('Use overlayColor. This was deprecated in carbon_ui 0.2.1.')
    Color? wash,
    this.rules = const [],
    this.round = false,
    this.radii = BorderRadiusDirectional.zero,
    this.shape,
    this.shadows,
  }) : overlayColor = overlayColor ?? wash;

  /// The plane's colour; null paints none.
  final Color? fill;

  /// The frame's colour; null draws none.
  final Color? edge;

  /// The frame's width.
  final double stroke;

  /// A state layer over the fill: a pointer's, a finger's, a choice's.
  final Color? overlayColor;

  /// The same as [overlayColor].
  @Deprecated('Use overlayColor. This was deprecated in carbon_ui 0.2.1.')
  Color? get wash => overlayColor;

  /// Rules along the sides, drawn over the plane and its overlay, in order.
  final List<CarbonLine> rules;

  /// Whether the shape is a circle or a pill.
  final bool round;

  /// The corners' radii for a box.
  final BorderRadiusGeometry radii;

  /// The outline in place of the box (a style's shape). Null: the box,
  /// rounded by [radii] (or [round]).
  final ShapeBorder? shape;

  /// Shadows under the plane, for what floats.
  final List<BoxShadow>? shadows;

  /// This text colour with the given values replaced.
  CarbonDecoration copyWith({
    Color? fill,
    Color? edge,
    double? stroke,
    Color? overlayColor,
    @Deprecated('Use overlayColor. This was deprecated in carbon_ui 0.2.1.')
    Color? wash,
    List<CarbonLine>? rules,
    bool? round,
    BorderRadiusGeometry? radii,
    ShapeBorder? shape,
    List<BoxShadow>? shadows,
  }) => CarbonDecoration(
    fill: fill ?? this.fill,
    edge: edge ?? this.edge,
    stroke: stroke ?? this.stroke,
    overlayColor: overlayColor ?? wash ?? this.overlayColor,
    rules: rules ?? this.rules,
    round: round ?? this.round,
    radii: radii ?? this.radii,
    shape: shape ?? this.shape,
    shadows: shadows ?? this.shadows,
  );

  /// Between [a] and [b] at [t]: a colour that one side lacks fades in or
  /// out; a rule present on both sides moves, others fade.
  static CarbonDecoration lerp(
    CarbonDecoration a,
    CarbonDecoration b,
    double t,
  ) {
    if (identical(a, b) || t >= 1) return b;
    if (t <= 0) return a;
    Color? c(Color? x, Color? y) => x == null && y == null
        ? null
        : Color.lerp(
            x ?? y!.withValues(alpha: 0),
            y ?? x!.withValues(alpha: 0),
            t,
          );
    final rules = <CarbonLine>[];
    for (final r in b.rules) {
      final from = a.rules.where((x) => x.side == r.side).firstOrNull;
      rules.add(
        from == null
            ? CarbonLine(
                side: r.side,
                color: r.color.withValues(alpha: r.color.a * t),
                width: r.width,
                inset: r.inset,
                offset: r.offset,
              )
            : CarbonLine.lerp(from, r, t),
      );
    }
    for (final r in a.rules) {
      if (b.rules.any((x) => x.side == r.side)) continue;
      rules.add(
        CarbonLine(
          side: r.side,
          color: r.color.withValues(alpha: r.color.a * (1 - t)),
          width: r.width,
          inset: r.inset,
          offset: r.offset,
        ),
      );
    }
    return CarbonDecoration(
      fill: c(a.fill, b.fill),
      edge: c(a.edge, b.edge),
      stroke: lerpDouble(a.stroke, b.stroke, t)!,
      overlayColor: c(a.overlayColor, b.overlayColor),
      rules: rules,
      round: t < 0.5 ? a.round : b.round,
      radii: BorderRadiusGeometry.lerp(a.radii, b.radii, t) ?? b.radii,
      shape: a.shape == null || b.shape == null
          ? (t < 0.5 ? a.shape : b.shape)
          : ShapeBorder.lerp(a.shape, b.shape, t),
      shadows: BoxShadow.lerpList(a.shadows, b.shadows, t),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CarbonDecoration &&
      other.fill == fill &&
      other.edge == edge &&
      other.stroke == stroke &&
      other.overlayColor == overlayColor &&
      listEquals(other.rules, rules) &&
      other.round == round &&
      other.radii == radii &&
      other.shape == shape &&
      listEquals(other.shadows, shadows);

  @override
  int get hashCode => Object.hash(
    fill,
    edge,
    stroke,
    overlayColor,
    Object.hashAll(rules),
    round,
    radii,
    shape,
    shadows == null ? null : Object.hashAll(shadows!),
  );
}

/// The outline [decoration] fills in [rect]: its shape's, a circle or pill when
/// round, else the box rounded by its radii read in [direction].
///
/// {@category Theme}
Path carbonDecorationOutline(
  CarbonDecoration decoration,
  Rect rect,
  TextDirection direction,
) {
  final shape = decoration.shape;
  if (shape != null) return shape.getOuterPath(rect, textDirection: direction);
  if (decoration.round) {
    return Path()..addRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(rect.shortestSide / 2)),
    );
  }
  final radii = decoration.radii.resolve(direction);
  return radii == BorderRadius.zero
      ? (Path()..addRect(rect))
      : (Path()..addRRect(radii.toRRect(rect)));
}

/// The same as [carbonDecorationOutline].
///
/// {@category Theme}
@Deprecated(
  'Use carbonDecorationOutline. This was deprecated in carbon_ui 0.2.1.',
)
Path carbonInkOutline(
  CarbonDecoration decoration,
  Rect rect,
  TextDirection direction,
) => carbonDecorationOutline(decoration, rect, direction);

/// Paints a [CarbonDecoration] in its box.
///
/// {@category Theme}
typedef CarbonDecorationPainter = CarbonInkPainter;

/// The same as [CarbonDecorationPainter], under its old name.
///
/// {@category Theme}
@Deprecated(
  'Use CarbonDecorationPainter. This was deprecated in carbon_ui 0.2.1.',
)
class CarbonInkPainter extends CustomPainter {
  /// A painter for [decoration].
  const CarbonInkPainter({
    CarbonDecoration? decoration,
    @Deprecated('Use decoration. This was deprecated in carbon_ui 0.2.1.')
    CarbonDecoration? ink,
    required this.textDirection,
  }) : assert(
         (decoration ?? ink) != null,
         'CarbonDecorationPainter needs decoration.',
       ),
       decoration = decoration ?? ink ?? const CarbonDecoration();

  /// What to paint.
  final CarbonDecoration decoration;

  /// The same as [decoration].
  @Deprecated('Use decoration. This was deprecated in carbon_ui 0.2.1.')
  CarbonDecoration get ink => decoration;

  /// Where the inline start is, for a rule at the start and directional
  /// radii.
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final outline = carbonDecorationOutline(decoration, rect, textDirection);
    for (final s in decoration.shadows ?? const <BoxShadow>[]) {
      canvas.drawPath(outline.shift(s.offset), s.toPaint());
    }
    final fill = decoration.fill;
    if (fill != null && fill.a > 0) {
      canvas.drawPath(outline, Paint()..color = fill);
    }
    final wash = decoration.overlayColor;
    if (wash != null && wash.a > 0) {
      canvas.drawPath(outline, Paint()..color = wash);
    }
    final edge = decoration.edge;
    if (edge != null && edge.a > 0 && decoration.stroke > 0) {
      final w = decoration.stroke;
      final inner = carbonDecorationOutline(
        decoration,
        rect.deflate(w / 2),
        textDirection,
      );
      canvas.drawPath(
        inner,
        Paint()
          ..color = edge
          ..style = PaintingStyle.stroke
          ..strokeWidth = w,
      );
    }
    if (decoration.rules.isEmpty) return;
    canvas.save();
    canvas.clipPath(outline);
    for (final r in decoration.rules) {
      if (r.color.a <= 0 || r.width <= 0) continue;
      canvas.drawRect(r.rectIn(rect, textDirection), Paint()..color = r.color);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(CarbonDecorationPainter old) =>
      old.decoration != decoration || old.textDirection != textDirection;
}

/// A part's plane: [child] on the plane [decoration] says. A new [decoration] (a press,
/// a hover, a choice) moves on [spring] ([CarbonMotion.state] when null);
/// at once under Reduce Motion, and at once when the theme moved with it (a
/// new palette, day to night), so the part keeps the page's timing.
///
/// ```dart
/// CarbonFrame(decoration: CarbonDecoration(fill: colors.layer01), child: Padding(padding: const EdgeInsets.all(16), child: content))
/// ```
///
/// {@category Lists and data}
class CarbonFrame extends StatefulWidget {
  /// A plane under [child].
  const CarbonFrame({
    super.key,
    CarbonDecoration? decoration,
    @Deprecated('Use decoration. This was deprecated in carbon_ui 0.2.1.')
    CarbonDecoration? ink,
    this.child,
    this.spring,
  }) : assert((decoration ?? ink) != null, 'CarbonFrame needs decoration.'),
       decoration = decoration ?? ink ?? const CarbonDecoration();

  /// What to paint.
  final CarbonDecoration decoration;

  /// The same as [decoration].
  @Deprecated('Use decoration. This was deprecated in carbon_ui 0.2.1.')
  CarbonDecoration get ink => decoration;

  /// What stands on it.
  final Widget? child;

  /// The spring a change of [decoration] runs on; [CarbonMotion.state] when null.
  final ({double dampingRatio, double stiffness})? spring;

  @override
  State<CarbonFrame> createState() => _CarbonFrameState();
}

class _CarbonFrameState extends State<CarbonFrame>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(
    vsync: this,
    value: 1,
  );
  late CarbonDecoration _from = widget.decoration;
  late CarbonDecoration _to = widget.decoration;
  CarbonThemeData? _theme;

  @override
  void didUpdateWidget(CarbonFrame old) {
    super.didUpdateWidget(old);
    if (widget.decoration == _to) return;
    _from = CarbonDecoration.lerp(_from, _to, _t.value);
    _to = widget.decoration;
    final theme = CarbonTheme.of(context);
    final themed =
        _theme != null && !identical(theme, _theme) && theme != _theme;
    if (themed || rawReduceMotionOf(context)) {
      _t
        ..stop()
        ..value = 1;
      _from = _to;
      return;
    }
    final s = widget.spring ?? CarbonMotion.of(context).stateSpring;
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
    _theme = CarbonTheme.of(context);
    final direction = Directionality.of(context);
    return AnimatedBuilder(
      animation: _t,
      child: widget.child,
      builder: (context, child) => CustomPaint(
        painter: CarbonDecorationPainter(
          decoration: _t.value >= 1
              ? _to
              : CarbonDecoration.lerp(_from, _to, _t.value),
          textDirection: direction,
        ),
        child: child,
      ),
    );
  }
}

/// A straight rule along one [side] of [child]'s box: a bar's foot, a
/// side column's end, the rule over a section.
///
/// ```dart
/// CarbonRule(color: colors.borderSubtle01, side: CarbonSide.bottom)
/// ```
///
/// {@category Lists and data}
class CarbonRule extends StatelessWidget {
  /// A rule along [side] of [child]'s box.
  const CarbonRule({
    super.key,
    required this.color,
    this.side = CarbonSide.bottom,
    this.width = 1,
    this.child,
  });

  /// The rule's colour.
  final Color color;

  /// Which side it runs along.
  final CarbonSide side;

  /// Its thickness.
  final double width;

  /// What it runs along.
  final Widget? child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: CarbonDecorationPainter(
      decoration: CarbonDecoration(
        rules: [CarbonLine(side: side, color: color, width: width)],
      ),
      textDirection: Directionality.of(context),
    ),
    child: child,
  );
}

/// Carbon's focus: a border [width] thick (2) in [color] (the theme's
/// `focus`) just inside [child]'s box, Carbon's `focus-outline('outline')`
/// (`outline: 2px solid $focus; outline-offset: -2px`), shown at once
/// ([CarbonMotion.focus]) while [shown]. A filled part (a primary button, a
/// chosen content switch) passes [filled]: a 1 px ring in the theme's
/// `background` inside the border, as Carbon's buttons draw
/// (`inset 0 0 0 2px $background`). [inset] moves the border in from the
/// box (negative: out past it, as a link's ring).
///
/// ```dart
/// CarbonFocusBorder(shown: focused, child: box)
/// ```
///
/// {@category Theme}
class CarbonFocusBorder extends StatelessWidget {
  /// Carbon's focus border round [child] while [shown].
  const CarbonFocusBorder({
    super.key,
    required this.shown,
    required this.child,
    this.color,
    this.width = 2,
    this.filled = false,
    this.inset = EdgeInsets.zero,
  });

  /// Whether the part shows its focus.
  final bool shown;

  /// The part.
  final Widget child;

  /// The border's colour; the theme's `focus` when null.
  final Color? color;

  /// Its thickness: 2, or 1 for Carbon's `focus-outline('border')`.
  final double width;

  /// Whether a 1 px ring in the theme's `background` lies inside it.
  final bool filled;

  /// How far in from [child]'s box it lies.
  final EdgeInsets inset;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final color = this.color ?? theme.colors.focus;
    final duration = rawReduceMotionOf(context)
        ? Duration.zero
        : RawMotion.durationOf(theme.motion.focus);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: shown ? 1 : 0),
      duration: duration,
      builder: (context, t, child) => CustomPaint(
        foregroundPainter: t <= 0.001
            ? null
            : _FocusBorderPainter(
                color: color.withValues(alpha: color.a * t),
                ring: filled
                    ? theme.colors.background.withValues(
                        alpha: theme.colors.background.a * t,
                      )
                    : null,
                width: width,
                inset: inset,
              ),
        child: child,
      ),
      child: child,
    );
  }
}

class _FocusBorderPainter extends CustomPainter {
  const _FocusBorderPainter({
    required this.color,
    required this.ring,
    required this.width,
    required this.inset,
  });

  final Color color;
  final Color? ring;
  final double width;
  final EdgeInsets inset;

  @override
  void paint(Canvas canvas, Size size) {
    final box = inset.deflateRect(Offset.zero & size);
    canvas.drawRect(
      box.deflate(width / 2),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width,
    );
    final ring = this.ring;
    if (ring != null) {
      canvas.drawRect(
        box.deflate(width + 0.5),
        Paint()
          ..color = ring
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    }
  }

  @override
  bool shouldRepaint(_FocusBorderPainter old) =>
      old.color != color ||
      old.ring != ring ||
      old.width != width ||
      old.inset != inset;
}

/// The text colour of a surface laid on the layer at [context] (a tile, a side
/// panel): the next layer up. [overlayColor] lies over it; [radii] rounds it. Lay
/// its content with [CarbonLayer.above].
///
/// {@category Theme}
CarbonDecoration carbonSurface(
  BuildContext context, {
  Color? overlayColor,
  @Deprecated('Use overlayColor. This was deprecated in carbon_ui 0.2.1.')
  Color? wash,
  BorderRadiusGeometry radii = BorderRadiusDirectional.zero,
}) {
  overlayColor ??= wash;
  return CarbonDecoration(
    fill: CarbonLayer.nextOf(context),
    overlayColor: overlayColor,
    radii: radii,
  );
}

/// Carbon's layering model (its `Layer`): how many layers up from the
/// page's background [child] stands. A part reads it to take its fill one
/// step up (a field on the background takes `field-01`, on a tile
/// `field-02`), as Carbon's components do inside `<Layer>`. A part that
/// lays a layer (a tile, a modal, a side panel) puts its children one up.
///
/// ```dart
/// CarbonLayer(level: CarbonLayer.levelOf(context) + 1, child: body)
/// ```
///
/// {@category Theme}
class CarbonLayer extends InheritedWidget {
  /// [child] at [level] layers up.
  const CarbonLayer({super.key, required this.level, required super.child});

  /// [child] one layer above the one at [context].
  static Widget above(BuildContext context, {required Widget child}) =>
      CarbonLayer(level: levelOf(context) + 1, child: child);

  /// How many layers up from the background.
  final int level;

  /// The level at [context]: 0 (the background) when no layer is above it.
  static int levelOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CarbonLayer>()?.level ?? 0;

  /// The colour of the layer at [context]: `background` at level 0.
  static Color colorOf(BuildContext context) =>
      CarbonTheme.of(context).colors.layerAt(levelOf(context));

  /// The colour a part laid on the layer at [context] takes: one step up
  /// (`layer-01` on the background).
  static Color nextOf(BuildContext context) =>
      CarbonTheme.of(context).colors.layerAt(levelOf(context) + 1);

  @override
  bool updateShouldNotify(CarbonLayer old) => level != old.level;
}
