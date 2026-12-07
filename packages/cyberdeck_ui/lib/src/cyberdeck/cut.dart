// Cyberdeck's material: a flat block with its corners cut, the corner pips
// that show the keyboard's focus, and the hazard stripes. Every part draws
// with these, and resolves its corners in one place ([cyberdeckBorder]).
import 'dart:async' show scheduleMicrotask;
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show listEquals, objectRuntimeType;
import 'package:flutter/rendering.dart' show RenderProxyBox;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// A part's outline: the one place its corners are resolved, so the pips,
/// the hover overlay and the stroke follow whatever corners it has.
///
/// A style's [shape] is drawn as given, as Material's `ButtonStyle.shape`:
/// a [RawCornerBorder], or one of Flutter's rounded, bevelled, superellipse
/// or stadium borders, is drawn as a [CyberdeckCutBorder] in
/// [CyberdeckThemeData.lineStyle]; any other [OutlinedBorder] is drawn as it
/// is. A style's [borderRadius] comes next: each corner's radius, cut in
/// the theme's corner style. Otherwise a style's [corners] go over the
/// part's own ([step] on the corners [CyberdeckThemeData.cuts] names), every
/// corner as given, and are drawn in [theme]'s corner scale. Start and end
/// mirror in RTL.
OutlinedBorder cyberdeckBorder(
  CyberdeckThemeData theme,
  RawCorner step, {
  RawCorners? corners,
  OutlinedBorder? shape,
  BorderRadiusGeometry? borderRadius,
}) => cyberdeckCut(
  theme,
  step,
  corners: corners,
  shape: shape,
  borderRadius: borderRadius,
).border;

/// [cut], a part's own cut at [step] in Cyberdeck's scheme
/// ([cyberdeckShapeScheme]), as [theme]'s scheme sizes that step: as given
/// under Cyberdeck's own, deeper or shallower with the theme's step, none
/// when the theme's corners are square.
///
/// ```dart
/// cyberdeckScaledCut(CyberdeckTheme.of(context), RawCorner.small, 7)
/// ```
double cyberdeckScaledCut(
  CyberdeckThemeData theme,
  RawCorner step,
  double cut,
) {
  final own = cyberdeckShapeScheme.corners.radius(step);
  return own == 0 ? cut : cut * theme.shapeScheme.corners.radius(step) / own;
}

/// The surface a part paints, alongside the default cut that sizes its pips.
/// A part's own [cut] at [step] follows the theme's scheme
/// ([cyberdeckScaledCut]).
({OutlinedBorder border, double defaultCut}) cyberdeckCut(
  CyberdeckThemeData theme,
  RawCorner step, {
  RawCorners? corners,
  OutlinedBorder? shape,
  BorderRadiusGeometry? borderRadius,
  RawCorners? own,
  double? cut,
}) {
  final scale = theme.shapeScheme.corners;
  final ownCut = cut == null ? null : cyberdeckScaledCut(theme, step, cut);
  final defaultCut = ownCut ?? scale.radius(step);
  if (shape != null) {
    final corner = _asCorner(shape);
    return (
      border: corner == null
          ? shape
          : CyberdeckCutBorder.of(corner, theme.lineStyle),
      defaultCut: defaultCut,
    );
  }
  if (borderRadius != null) {
    return (
      border: CyberdeckCutBorder.of(
        RawCornerBorder(style: scale.style, borderRadius: borderRadius),
        theme.lineStyle,
      ),
      defaultCut: defaultCut,
    );
  }
  final base = own ?? _patterned(theme.cuts, step);
  final drawn = ownCut == null
      ? scale
      : switch (step) {
          RawCorner.extraSmall => scale.copyWith(extraSmall: ownCut),
          RawCorner.small => scale.copyWith(small: ownCut),
          RawCorner.medium => scale.copyWith(medium: ownCut),
          RawCorner.large => scale.copyWith(large: ownCut),
          RawCorner.extraLarge => scale.copyWith(extraLarge: ownCut),
          RawCorner.none || RawCorner.full => scale,
        };
  return (
    border: CyberdeckCutBorder.of(
      drawn.borderOf(corners == null ? base : corners.over(base)),
      theme.lineStyle,
    ),
    defaultCut: defaultCut,
  );
}

// [step] on the corners [cuts] names, the others square.
RawCorners _patterned(CyberdeckCuts cuts, RawCorner step) => switch (cuts) {
  CyberdeckCuts.all => RawCorners.all(step),
  CyberdeckCuts.top => RawCorners.only(topStart: step, topEnd: step),
  CyberdeckCuts.bottom => RawCorners.only(bottomStart: step, bottomEnd: step),
  CyberdeckCuts.diagonal => RawCorners.only(topStart: step, bottomEnd: step),
  CyberdeckCuts.single => RawCorners.only(topEnd: step),
};

// A shape as a corner border when it is one, or one of Flutter's a corner
// border stands in for; null for any other.
RawCornerBorder? _asCorner(OutlinedBorder shape) => switch (shape) {
  final RawCornerBorder border => border,
  BeveledRectangleBorder(:final side, :final borderRadius) => RawCornerBorder(
    side: side,
    style: RawCornerStyle.bevel,
    borderRadius: borderRadius,
  ),
  RoundedRectangleBorder(:final side, :final borderRadius) => RawCornerBorder(
    side: side,
    borderRadius: borderRadius,
  ),
  RoundedSuperellipseBorder(:final side, :final borderRadius) =>
    RawCornerBorder(
      side: side,
      style: RawCornerStyle.continuous,
      borderRadius: borderRadius,
    ),
  StadiumBorder(:final side) => RawCornerBorder(side: side, full: true),
  _ => null,
};

/// [border] [by] further in: concentric for a [RawCornerBorder], the same
/// shape on the smaller box for any other.
OutlinedBorder cyberdeckInset(OutlinedBorder border, EdgeInsetsGeometry by) =>
    switch (border) {
      final CyberdeckCutBorder cut => cut.inset(by),
      final RawCornerBorder corner => corner.inset(by),
      _ => border,
    };

/// [border]'s corners' reach for a box of [size]: a corner border's radii,
/// half the short side for a stadium, none for a shape with no corners to
/// read.
BorderRadius cyberdeckCornerRadii(
  OutlinedBorder border,
  Size size,
  TextDirection direction,
) {
  final half = Radius.circular(size.shortestSide / 2);
  return switch (border) {
    CyberdeckCutBorder(full: true) ||
    RawCornerBorder(full: true) => BorderRadius.all(half),
    CyberdeckCutBorder(:final borderRadius) => borderRadius.resolve(direction),
    RawCornerBorder(:final borderRadius) => borderRadius.resolve(direction),
    RoundedRectangleBorder(:final borderRadius) ||
    BeveledRectangleBorder(:final borderRadius) ||
    RoundedSuperellipseBorder(
      :final borderRadius,
    ) => borderRadius.resolve(direction),
    StadiumBorder() => BorderRadius.all(half),
    _ => BorderRadius.zero,
  };
}

/// The radio's diamond: a square's corners cut to its middle.
///
/// ```dart
/// const DecoratedBox(decoration: ShapeDecoration(color: Color(0xFF2FE3FF), shape: CyberdeckDiamondBorder()))
/// ```
class CyberdeckDiamondBorder extends CyberdeckCutBorder {
  /// A diamond with an edge of [side], drawn in [line].
  const CyberdeckDiamondBorder({super.side, super.line}) : super(full: true);
}

/// [border] with a part's own [side] when given, else its edge in [color]
/// at [width].
OutlinedBorder cyberdeckEdged(
  OutlinedBorder border,
  BorderSide? side, {
  required Color color,
  required double width,
}) => border.copyWith(
  side: side ?? BorderSide(color: color, width: width),
);

/// How a chosen item reads under [CyberdeckThemeData.selection]: its block
/// `fill`, its text's `ink`, and a `mark` painted over it (null when the
/// item inverts). [rest] and [restColor] are the item's own when not chosen.
({Color fill, Color ink, CustomPainter? mark}) cyberdeckChosen(
  CyberdeckThemeData theme, {
  required Color rest,
  Color? restColor,
  @Deprecated('Use restColor. This was deprecated in cyberdeck_ui 4.1.0.')
  Color? restInk,
  Color? block,
  Color? onBlock,
}) {
  assert(
    restColor != null || restInk != null,
    'cyberdeckChosen needs restColor.',
  );
  restColor ??= restInk!;
  final c = theme.colors;
  final kind = theme.selection;
  if (kind == CyberdeckSelection.invert) {
    return (fill: block ?? c.fill, ink: onBlock ?? c.onFill, mark: null);
  }
  final ink = c.brightness == Brightness.dark ? c.fill : c.fillEdge;
  return (
    fill: cyberdeckMarkedFill(theme, true, rest),
    ink: restColor,
    mark: CyberdeckSelectionPainter(kind: kind, color: block ?? ink),
  );
}

/// A chosen item's mark when it does not invert
/// ([CyberdeckThemeData.selection]): a bar along its foot
/// ([CyberdeckSelection.underline]) or a bracket the whole height of each
/// end ([CyberdeckSelection.bracket]), in [color]. The item's background takes a
/// tint of the same text colour beneath it ([cyberdeckMarkedFill]).
class CyberdeckSelectionPainter extends CustomPainter {
  /// A mark of [kind] in [color].
  const CyberdeckSelectionPainter({
    required this.kind,
    required this.color,
    this.weight = 3,
  });

  /// Which mark.
  final CyberdeckSelection kind;

  /// Its text colour.
  final Color color;

  /// The bar's height, the brackets' stroke.
  final double weight;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final paint = Paint()..color = color;
    switch (kind) {
      case CyberdeckSelection.underline:
        canvas.drawRect(
          Rect.fromLTWH(0, size.height - weight, size.width, weight),
          paint,
        );
      case CyberdeckSelection.bracket:
        // [ at the start and ] at the end, each the whole height.
        final arm = math.min(10.0, size.width / 4);
        final w = weight - 1;
        final h = size.height;
        for (final (x, dx) in [(0.0, 1.0), (size.width, -1.0)]) {
          canvas
            ..drawRect(
              Rect.fromPoints(Offset(x, 0), Offset(x + dx * w, h)),
              paint,
            )
            ..drawRect(
              Rect.fromPoints(Offset(x, 0), Offset(x + dx * arm, w)),
              paint,
            )
            ..drawRect(
              Rect.fromPoints(Offset(x, h), Offset(x + dx * arm, h - w)),
              paint,
            );
        }
      case CyberdeckSelection.invert:
        break;
    }
  }

  @override
  bool shouldRepaint(CyberdeckSelectionPainter old) =>
      old.kind != kind || old.color != color || old.weight != weight;
}

/// A chosen item's background when the theme's selection marks it rather than
/// inverting it ([marked]): [rest] under a tint of the mark's text colour, so the
/// chosen item reads at a glance beside the rest; [rest] otherwise.
Color cyberdeckMarkedFill(CyberdeckThemeData theme, bool marked, Color rest) {
  if (!marked) return rest;
  final c = theme.colors;
  final night = c.brightness == Brightness.dark;
  return Color.alphaBlend(
    (night ? c.fill : c.fillEdge).withValues(alpha: night ? 0.22 : 0.18),
    rest,
  );
}

/// A chosen item's mark when the theme's selection does not invert it
/// ([CyberdeckThemeData.selection]); null when [on] is false or it inverts.
CustomPainter? cyberdeckMarkOf(CyberdeckThemeData theme, bool on) {
  if (!on || theme.selection == CyberdeckSelection.invert) return null;
  final c = theme.colors;
  return CyberdeckSelectionPainter(
    kind: theme.selection,
    color: c.brightness == Brightness.dark ? c.fill : c.fillEdge,
  );
}

/// How much text colour a disabled Cyberdeck choice retains.
const double cyberdeckDisabledOpacity = .4;

/// Resolves the app stroke while preserving a native error or fading a plain disabled colour.
Color cyberdeckStateEdge(
  RawStyleOf style,
  Color fallback, {
  Color? errorColor,
  Color? background,
  @Deprecated('Use background. This was deprecated in cyberdeck_ui 4.1.0.')
  Color? ground,
}) {
  background ??= ground;
  final side = style.side, edge = style.sideColor;
  if (side?.style == BorderStyle.none) return const Color(0x00000000);
  final ink = side?.color ?? edge;
  if (ink == null) return fallback;
  final error = style.states.contains(WidgetState.error);
  final disabled = style.states.contains(WidgetState.disabled);
  if (!error && !disabled) return ink;
  final rest = style.at(
    style.states.difference(const {WidgetState.error, WidgetState.disabled}),
  );
  if (side != null && side.color != rest.side?.color) return side.color;
  if (edge != null && edge != rest.sideColor) return edge;
  if (error) return errorColor ?? fallback;
  // On a bright selected fill the rim still belongs to the surrounding page.
  return background == null
      ? ink.withValues(alpha: ink.a * cyberdeckDisabledOpacity)
      : Color.lerp(
          background.withValues(alpha: ink.a),
          ink,
          cyberdeckDisabledOpacity,
        )!;
}

/// The resolved app side including its width, style and stroke alignment.
BorderSide cyberdeckStateSide(
  RawStyleOf style,
  Color fallback,
  double width, {
  Color? background,
  @Deprecated('Use background. This was deprecated in cyberdeck_ui 4.1.0.')
  Color? ground,
}) {
  background ??= ground;
  return (style.side ?? BorderSide(width: width)).copyWith(
    color: cyberdeckStateEdge(style, fallback, background: background),
  );
}

/// The part's own shape unless the app supplies a border.
OutlinedBorder cyberdeckAppBorder(
  OutlinedBorder border,
  RawStyleOf style,
  double width,
) => style.side == null && style.sideColor == null
    ? border
    : border.copyWith(
        side: cyberdeckStateSide(style, border.side.color, width),
      );

/// The same as [cyberdeckAppBorder].
@Deprecated(
  'Use cyberdeckAppBorder. This was deprecated in cyberdeck_ui 4.1.0.',
)
OutlinedBorder cyberdeckAppRim(
  OutlinedBorder border,
  RawStyleOf style,
  double width,
) => cyberdeckAppBorder(border, style, width);

/// A surface's fill in [states]: the look's own [stated] tone, or, where a
/// part's own overlay ([RawStyle.overlayColor]) has one for the states, that over
/// [rest].
Color cyberdeckStateFill(
  RawStyleOf style,
  Set<WidgetState> states, {
  required Color rest,
  required Color stated,
}) {
  final over = style.overlayColor?.resolve(states);
  return over == null ? stated : Color.alphaBlend(over, rest);
}

/// A part's own overlay in [states] ([RawStyle.overlayColor]), else [fallback].
Color cyberdeckOverlay(
  RawStyleOf style,
  Set<WidgetState> states,
  Color fallback,
) => style.overlayColor?.resolve(states) ?? fallback;

/// A part's cursor from its style's layers ([RawStyle.mouseCursor]), per
/// state: null when no layer gives one, so the part keeps its own.
///
/// ```dart
/// RawButton(mouseCursor: cyberdeckCursor([style, theme.buttonStyle]), onPressed: save, builder: build)
/// ```
MouseCursor? cyberdeckCursor(List<RawStyle?> layers) =>
    layers.any((layer) => layer?.mouseCursor != null)
    ? WidgetStateMouseCursor.resolveWith(
        (states) =>
            RawStyleOf(layers, states).mouseCursor ??
            (states.contains(WidgetState.disabled)
                ? SystemMouseCursors.basic
                : SystemMouseCursors.click),
      )
    : null;

/// [child] sized by [style]: its [RawStyle.fixedSize] in each direction it
/// gives, else between its [RawStyle.minimumSize] and
/// [RawStyle.maximumSize]; untouched by [style], [child] itself.
///
/// ```dart
/// cyberdeckSized(RawStyleOf([style], states), indicator)
/// ```
Widget cyberdeckSized(RawStyleOf style, Widget child) =>
    style.fixedSize == null &&
        style.minimumSize == null &&
        style.maximumSize == null
    ? child
    : ConstrainedBox(constraints: cyberdeckConstraints(style), child: child);

/// A part's box as [style] sizes it, as Material's `ButtonStyle` does: its
/// `fixedSize` in each direction it gives (a side it leaves infinite keeps
/// the part's), else at least its `minimumSize` (else [minWidth] and
/// [minHeight], the part's own, which yield to a `maximumSize` under them)
/// and at most its `maximumSize` (else [maxWidth] and [maxHeight]).
///
/// ```dart
/// ConstrainedBox(constraints: cyberdeckConstraints(RawStyleOf([style], const {}), minHeight: 44), child: row)
/// ```
BoxConstraints cyberdeckConstraints(
  RawStyleOf style, {
  double minWidth = 0,
  double minHeight = 0,
  double maxWidth = double.infinity,
  double maxHeight = double.infinity,
}) {
  final fixed = style.fixedSize;
  final least = style.minimumSize;
  final most = style.maximumSize;
  if (fixed == null && least == null && most == null) {
    return BoxConstraints(
      minWidth: minWidth,
      minHeight: minHeight,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
    );
  }
  double low(double? f, double? lo, double? hi, double own) =>
      f != null && f.isFinite
      ? f
      : (lo ?? (hi == null ? own : math.min(own, hi)));
  double high(double? f, double? hi, double own) =>
      f != null && f.isFinite ? f : (hi ?? own);
  return BoxConstraints(
    minWidth: low(fixed?.width, least?.width, most?.width, minWidth),
    minHeight: low(fixed?.height, least?.height, most?.height, minHeight),
    maxWidth: high(fixed?.width, most?.width, maxWidth),
    maxHeight: high(fixed?.height, most?.height, maxHeight),
  ).normalize();
}

/// A drawn surface's size ([own]: a checkbox's block, a switch's track, a
/// segmented row's height) as [style] gives it: its `fixedSize` in each
/// direction it gives, else [own], at most its `maximumSize`. A surface whose
/// `minimumSize` is its size passes it as [own].
///
/// ```dart
/// cyberdeckIndicatorSize(RawStyleOf([style], states), const Size.square(22))
/// ```
Size cyberdeckIndicatorSize(RawStyleOf style, Size own) {
  final fixed = style.fixedSize;
  final most = style.maximumSize;
  double side(double own, double? f, double? hi) {
    final v = f != null && f.isFinite ? f : own;
    return hi == null ? v : math.min(v, hi);
  }

  return Size(
    side(own.width, fixed?.width, most?.width),
    side(own.height, fixed?.height, most?.height),
  );
}

/// The same as [cyberdeckIndicatorSize].
@Deprecated(
  'Use cyberdeckIndicatorSize. This was deprecated in cyberdeck_ui 4.1.0.',
)
Size cyberdeckFaceSize(RawStyleOf style, Size own) =>
    cyberdeckIndicatorSize(style, own);

/// [child], a control's surface, kept at least the minimum touch target to a finger
/// when [style] sizes it (its `fixedSize` or `maximumSize`): the surface
/// draws as small as given, its target never under the base. Untouched by
/// [style], [child] itself.
///
/// ```dart
/// cyberdeckTarget(RawStyleOf([style], states), row)
/// ```
Widget cyberdeckTarget(RawStyleOf style, Widget child) =>
    style.fixedSize == null && style.maximumSize == null
    ? child
    : RawTapTargetPadding(child: child);

/// Whether [style] shapes its part: a shape, a radius or corners of its own.
///
/// ```dart
/// cyberdeckShaped(RawStyleOf([style, theme.cardStyle], const {}))
/// ```
bool cyberdeckShaped(RawStyleOf style) =>
    style.shape != null || style.borderRadius != null || style.corners != null;

/// The outline a frame an app shapes gives the parts it holds: a fill
/// nested in it runs concentric to it, the frame's radius less the fill's
/// inset, never below 0. Only a shape on the nested part's own style
/// overrides it.
///
/// ```dart
/// CyberdeckNest(outline: cyberdeckInset(frame, padding), child: rows)
/// ```
class CyberdeckNest extends InheritedWidget {
  /// [child] held in [outline].
  const CyberdeckNest({super.key, required this.outline, required super.child});

  /// The frame's outline, brought in to its content's edge.
  final OutlinedBorder outline;

  /// The outline of the frame an app shapes round [context], or null.
  static OutlinedBorder? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CyberdeckNest>()?.outline;

  @override
  bool updateShouldNotify(CyberdeckNest oldWidget) =>
      oldWidget.outline != outline;
}

/// [child] clipped inside [outline]'s border, [borderWidth] wide, its corners
/// concentric with the outline's, so the wells a frame holds stay inside it;
/// null [outline]: [child] as it is.
///
/// ```dart
/// cyberdeckInside(context, border, 1, row)
/// ```
Widget cyberdeckInside(
  BuildContext context,
  OutlinedBorder? outline,
  double borderWidth,
  Widget child,
) => outline == null
    ? child
    : ClipPath(
        clipper: CyberdeckInsideClipper(
          outline,
          borderWidth,
          Directionality.of(context),
        ),
        child: child,
      );

/// Clips to the inside of an [outline]'s border, [borderWidth] wide: the outline
/// brought in by the border, concentric with it.
class CyberdeckInsideClipper extends CustomClipper<Path> {
  /// Inside [outline]'s [borderWidth] in [direction].
  const CyberdeckInsideClipper(this.outline, this.borderWidth, this.direction);

  /// The frame's outline.
  final OutlinedBorder outline;

  /// Its border's width.
  final double borderWidth;

  /// The same as [borderWidth].
  @Deprecated('Use borderWidth. This was deprecated in cyberdeck_ui 4.1.0.')
  double get rim => borderWidth;

  /// How start and end corners land.
  final TextDirection direction;

  @override
  Path getClip(Size size) {
    final by = EdgeInsets.all(borderWidth);
    return cyberdeckInset(outline, by).getOuterPath(
      by.deflateRect(Offset.zero & size),
      textDirection: direction,
    );
  }

  @override
  bool shouldReclip(CyberdeckInsideClipper oldClipper) =>
      oldClipper.outline != outline ||
      oldClipper.borderWidth != borderWidth ||
      oldClipper.direction != direction;
}

/// The style's [given] outline in [own]'s edge; untouched, [own].
///
/// ```dart
/// cyberdeckShapeOr(layered.shape, RawCornerBorder(borderRadius: BorderRadius.circular(4)))
/// ```
OutlinedBorder cyberdeckShapeOr(OutlinedBorder? given, OutlinedBorder own) =>
    given == null ? own : given.copyWith(side: own.side);

/// A small control's [indicator] (a checkbox's, a radio's) in a 40 dp target
/// that grows with a surface the app draws larger.
Widget cyberdeckAround(Widget indicator) => ConstrainedBox(
  constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
  child: Center(widthFactor: 1, heightFactor: 1, child: indicator),
);

/// [child] at least [minimum] in each direction when given
/// ([RawStyle.minimumSize]).
Widget cyberdeckAtLeast(Size? minimum, Widget child) => minimum == null
    ? child
    : ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: minimum.width,
          minHeight: minimum.height,
        ),
        child: child,
      );

/// Cyberdeck's cut: [corner], a [RawCornerBorder] (corners cut at 45° by
/// default), its edge drawn in [line]. Every part draws its outline with
/// one, and an app can use it anywhere a [ShapeBorder] goes.
///
/// [dashPattern] gives a dashed line's dash and gap in widths of the side
/// ([CyberdeckLineStyle.dashed]); [glowSigma] a glow's blur
/// ([CyberdeckLineStyle.glow]).
///
/// ```dart
/// const DecoratedBox(decoration: ShapeDecoration(color: Color(0xFF13101D), shape: CyberdeckCutBorder(side: BorderSide(color: Color(0xFF2FE3FF)), borderRadius: BorderRadius.all(Radius.circular(10)), line: CyberdeckLineStyle.brackets)))
/// ```
@immutable
class CyberdeckCutBorder extends OutlinedBorder {
  /// Corners cut in [style] to [borderRadius] (with [full], to half the
  /// shorter side, at most [maxRadius]), the edge in [line].
  const CyberdeckCutBorder({
    super.side,
    RawCornerStyle style = RawCornerStyle.bevel,
    BorderRadiusGeometry borderRadius = BorderRadius.zero,
    bool full = false,
    double? maxRadius,
    this.line = CyberdeckLineStyle.solid,
    this.dashPattern = const [6, 4],
    this.glowSigma = 1.5,
  }) : _given = const RawCornerBorder(),
       _cutStyle = style,
       _radii = borderRadius,
       _whole = full,
       _radiusCap = maxRadius;

  /// [corner] with its edge drawn in [line].
  const CyberdeckCutBorder.from(
    RawCornerBorder corner, {
    this.line = CyberdeckLineStyle.solid,
    this.dashPattern = const [6, 4],
    this.glowSigma = 1.5,
  }) : _given = corner,
       _cutStyle = null,
       _radii = null,
       _whole = null,
       _radiusCap = null,
       super(side: BorderSide.none);

  // A const constructor cannot build [corner] from its parts: they wait
  // here until [_corner] makes it.
  final RawCornerStyle? _cutStyle;
  final BorderRadiusGeometry? _radii;
  final bool? _whole;
  final double? _radiusCap;

  final RawCornerBorder _given;

  /// The outline: its corners, their style and the side.
  RawCornerBorder get corner => _corner;

  RawCornerBorder get _corner => _cutStyle == null
      ? _given
      : RawCornerBorder(
          side: super.side,
          style: _cutStyle,
          borderRadius: _radii!,
          full: _whole!,
          maxRadius: _radiusCap,
        );

  /// How the edge is drawn.
  final CyberdeckLineStyle line;

  /// A dashed edge's dash and gap, in widths of the side; stretched so a
  /// whole number of them goes round the outline.
  final List<double> dashPattern;

  /// A glowing edge's blur: a tight bloom hugging the line, 1.5 by default.
  final double glowSigma;

  /// [border] with its edge drawn in [line]: [border] itself when it already
  /// is.
  static CyberdeckCutBorder of(
    RawCornerBorder border,
    CyberdeckLineStyle line,
  ) => CyberdeckCutBorder.from(border, line: line);

  @override
  BorderSide get side => _corner.side;

  /// How every corner is cut.
  RawCornerStyle get style => _corner.style;

  /// Each corner's radius.
  BorderRadiusGeometry get borderRadius => _corner.borderRadius;

  /// Whether every corner is half the shorter side.
  bool get full => _corner.full;

  CyberdeckCutBorder _with(RawCornerBorder corner) => CyberdeckCutBorder.from(
    corner,
    line: line,
    dashPattern: dashPattern,
    glowSigma: glowSigma,
  );

  /// This with its edge drawn in [line].
  CyberdeckCutBorder withLine(CyberdeckLineStyle line) =>
      CyberdeckCutBorder.from(
        _corner,
        line: line,
        dashPattern: dashPattern,
        glowSigma: glowSigma,
      );

  /// The surface [by] inside this one, its corners concentric
  /// ([RawCornerBorder.inset]).
  CyberdeckCutBorder inset(EdgeInsetsGeometry by, {double floor = 0}) =>
      _with(_corner.inset(by, floor: floor));

  @override
  EdgeInsetsGeometry get dimensions => _corner.dimensions;

  @override
  CyberdeckCutBorder copyWith({
    BorderSide? side,
    RawCornerStyle? style,
    BorderRadiusGeometry? borderRadius,
    bool? full,
    double? maxRadius,
  }) => _with(
    _corner.copyWith(
      side: side,
      style: style,
      borderRadius: borderRadius,
      full: full,
      maxRadius: maxRadius,
    ),
  );

  @override
  CyberdeckCutBorder scale(double t) => CyberdeckCutBorder.from(
    _corner.scale(t),
    line: line,
    dashPattern: dashPattern,
    glowSigma: glowSigma * t,
  );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    final from = a is CyberdeckCutBorder ? a._corner : a;
    final lerped = _corner.lerpFrom(from, t);
    if (lerped is! RawCornerBorder) return super.lerpFrom(a, t);
    final near = t < 0.5 && a is CyberdeckCutBorder ? a : this;
    return CyberdeckCutBorder.from(
      lerped,
      line: t < 0.5 ? (a is CyberdeckCutBorder ? a.line : line) : line,
      dashPattern: near.dashPattern,
      glowSigma: near.glowSigma,
    );
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    final to = b is CyberdeckCutBorder ? b._corner : b;
    final lerped = _corner.lerpTo(to, t);
    if (lerped is! RawCornerBorder) return super.lerpTo(b, t);
    final near = t >= 0.5 && b is CyberdeckCutBorder ? b : this;
    return CyberdeckCutBorder.from(
      lerped,
      line: t >= 0.5 ? (b is CyberdeckCutBorder ? b.line : line) : line,
      dashPattern: near.dashPattern,
      glowSigma: near.glowSigma,
    );
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      _corner.getOuterPath(rect, textDirection: textDirection);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      _corner.getInnerPath(rect, textDirection: textDirection);

  @override
  bool get preferPaintInterior => _corner.preferPaintInterior;

  @override
  void paintInterior(
    Canvas canvas,
    Rect rect,
    Paint paint, {
    TextDirection? textDirection,
  }) =>
      _corner.paintInterior(canvas, rect, paint, textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final corner = _corner;
    final side = corner.side;
    final w = side.width;
    if (line == CyberdeckLineStyle.solid ||
        side.style == BorderStyle.none ||
        w <= 0) {
      corner.paint(canvas, rect, textDirection: textDirection);
      return;
    }
    final paint = Paint()
      ..color = side.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w;
    // The outline [d] in from [rect]'s edge, its corners concentric.
    Path along(double d) => corner
        .inset(EdgeInsets.all(d))
        .getOuterPath(rect.deflate(d), textDirection: textDirection);
    final centre = -side.strokeOffset / 2;
    final dir = textDirection ?? TextDirection.ltr;
    switch (line) {
      case CyberdeckLineStyle.doubled:
        canvas.drawPath(along(centre), paint);
        if (rect.shortestSide >= 24) {
          canvas.drawPath(along(centre + 2 * w), paint);
        }
      case CyberdeckLineStyle.dashed:
        final dash = dashPattern.isEmpty ? 6.0 : dashPattern[0];
        final gap = dashPattern.length < 2 ? dash * 2 / 3 : dashPattern[1];
        canvas.drawPath(_dashes(along(centre), dash * w, gap * w), paint);
      case CyberdeckLineStyle.brackets:
        final r = cyberdeckCornerRadii(corner, rect.size, dir);
        double reach(Radius c) => math.max(c.x, c.y) + math.max(6, 4 * w);
        final tl = reach(r.topLeft), tr = reach(r.topRight);
        final br = reach(r.bottomRight), bl = reach(r.bottomLeft);
        final clip = Path()
          ..addRect(Rect.fromLTWH(rect.left, rect.top, tl, tl))
          ..addRect(Rect.fromLTWH(rect.right - tr, rect.top, tr, tr))
          ..addRect(Rect.fromLTWH(rect.right - br, rect.bottom - br, br, br))
          ..addRect(Rect.fromLTWH(rect.left, rect.bottom - bl, bl, bl));
        canvas
          ..save()
          ..clipPath(clip)
          ..drawPath(along(centre), paint)
          ..restore();
      case CyberdeckLineStyle.rail:
        corner.paint(canvas, rect, textDirection: textDirection);
        final r = cyberdeckCornerRadii(corner, rect.size, dir);
        final rtl = dir == TextDirection.rtl;
        final top = rect.top + (rtl ? r.topRight.y : r.topLeft.y);
        final bottom = rect.bottom - (rtl ? r.bottomRight.y : r.bottomLeft.y);
        if (bottom > top) {
          final x = rtl ? rect.right - 3 * w : rect.left;
          canvas.drawRect(
            Rect.fromLTRB(x, top, x + 3 * w, bottom),
            Paint()..color = side.color,
          );
        }
      case CyberdeckLineStyle.glow:
        canvas.drawPath(
          along(centre),
          Paint()
            ..color = side.color.withValues(alpha: side.color.a * 0.6)
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * 1.5
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, glowSigma),
        );
        corner.paint(canvas, rect, textDirection: textDirection);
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
      identical(this, other) ||
      other is CyberdeckCutBorder &&
          other.line == line &&
          other.glowSigma == glowSigma &&
          listEquals(other.dashPattern, dashPattern) &&
          other._corner == _corner;

  @override
  int get hashCode =>
      Object.hash(_corner, line, Object.hashAll(dashPattern), glowSigma);

  @override
  String toString() =>
      '${objectRuntimeType(this, 'CyberdeckCutBorder')}(${line.name}, $_corner)';
}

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
    EdgeInsets? surfaceInset,
    @Deprecated('Use surfaceInset. This was deprecated in cyberdeck_ui 4.1.0.')
    EdgeInsets? faceInset,
    this.corners = cyberdeckAllCorners,
    this.clipToBox = false,
  }) : surfaceInset = surfaceInset ?? faceInset ?? const EdgeInsets.all(-1);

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
  /// The vertical mask follows the surface edge so the 1 px arm stays visible.
  static const CyberdeckPipSpec tab = CyberdeckPipSpec(
    gap: Offset(4, 1),
    legs: 9,
    surfaceInset: EdgeInsets.symmetric(horizontal: -2),
  );

  /// A row's marks stay within its bounds, including during focus motion,
  /// sized to crisp 3x14 px corner brackets legible at 1x.
  static const CyberdeckPipSpec row = CyberdeckPipSpec(
    gap: Offset(-1, -1),
    legs: 14,
    surfaceInset: EdgeInsets.all(CyberdeckSpacing.tight),
    clipToBox: true,
  );

  /// The offset from the part's edges. Negative values anchor inside.
  final Offset gap;

  /// The length of both uncut legs.
  final double legs;

  /// How far the resolved surface keeps clear of the pip. Negative is outward.
  final EdgeInsets surfaceInset;

  /// The same as [surfaceInset].
  @Deprecated('Use surfaceInset. This was deprecated in cyberdeck_ui 4.1.0.')
  EdgeInsets get faceInset => surfaceInset;

  /// The corners that carry a mark.
  final Set<CyberdeckCorner> corners;

  /// Whether to confine the settling marks to the part's box.
  final bool clipToBox;

  /// The full triangle at [corner], before the surface eats into it.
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

  /// The marks left after subtracting the resolved surface and its clearance.
  List<Path> visiblePaths(
    OutlinedBorder border,
    Rect box,
    TextDirection direction,
  ) {
    final triangles = [
      for (final corner in corners) triangle(corner, box, direction),
    ];
    final maskBounds = surfaceInset.deflateRect(box);
    if (maskBounds.isEmpty) return triangles;
    final mask = cyberdeckInset(
      border,
      surfaceInset,
    ).getOuterPath(maskBounds, textDirection: direction);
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
      other.surfaceInset == surfaceInset &&
      other.clipToBox == clipToBox &&
      other.corners.length == corners.length &&
      other.corners.containsAll(corners);

  @override
  int get hashCode => Object.hash(
    gap,
    legs,
    surfaceInset,
    clipToBox,
    Object.hashAllUnordered(corners),
  );
}

/// The focus marks' text colour where they fall on a part's surface of [fill]:
/// [CyberdeckColors.focusOnFill] on a block of the fill text colour,
/// [CyberdeckColors.focusMark] on anything else.
Color cyberdeckFocusColorOn(CyberdeckColors colors, Color fill) =>
    fill.a > 0.5 && _near(fill, colors.fill)
    ? colors.focusOnFill
    : colors.focusMark;

/// The same as [cyberdeckFocusColorOn].
@Deprecated(
  'Use cyberdeckFocusColorOn. This was deprecated in cyberdeck_ui 4.1.0.',
)
Color cyberdeckFocusOnFace(CyberdeckColors colors, Color fill) =>
    cyberdeckFocusColorOn(colors, fill);

// Whether [a] is [b] or a hover or press tone of it (within a tenth of a
// channel's range on each channel), as a chosen row's block is.
bool _near(Color a, Color b) =>
    (a.r - b.r).abs() <= 0.1 &&
    (a.g - b.g).abs() <= 0.1 &&
    (a.b - b.b).abs() <= 0.1;

/// Whether the parts below stand on a block of the fill text colour (a chosen row's
/// action): a plain icon button there takes the text colour on the fill.
class CyberdeckOnFill extends InheritedWidget {
  /// [child] on the fill text colour while [on].
  const CyberdeckOnFill({super.key, required this.on, required super.child});

  /// Whether it stands on the fill text colour.
  final bool on;

  /// Whether the parts at [context] stand on the fill text colour.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CyberdeckOnFill>()?.on ??
      false;

  @override
  bool updateShouldNotify(CyberdeckOnFill oldWidget) => on != oldWidget.on;
}

/// The keyboard focus's marks round [child] in [color], a gap off it,
/// closing in from 108% over 90 ms while [shown]: the cut corners filled
/// solid ([CyberdeckFocus.pips]), a line round the shape
/// ([CyberdeckFocus.outline]), corner brackets ([CyberdeckFocus.bracket]) or
/// nothing ([CyberdeckFocus.none]), as [CyberdeckThemeData.focusIndicator]
/// says.
class CyberdeckPips extends StatefulWidget {
  /// Pips round [child] while [shown].
  const CyberdeckPips({
    super.key,
    required this.shown,
    required this.color,
    required this.border,
    required this.spec,
    Color? onSurfaceColor,
    @Deprecated(
      'Use onSurfaceColor. This was deprecated in cyberdeck_ui 4.1.0.',
    )
    Color? onFaceColor,
    required this.child,
  }) : onSurfaceColor = onSurfaceColor ?? onFaceColor;

  /// Whether they show: the keyboard's focus.
  final bool shown;

  /// Their text colour.
  final Color color;

  /// The text colour for the portion of a pip that sits over the surface.
  final Color? onSurfaceColor;

  /// The same as [onSurfaceColor].
  @Deprecated('Use onSurfaceColor. This was deprecated in cyberdeck_ui 4.1.0.')
  Color? get onFaceColor => onSurfaceColor;

  /// The part's resolved shape.
  final OutlinedBorder border;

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
    value: widget.shown ? 1 : 0,
  );
  late final CurvedAnimation _eased = CurvedAnimation(
    parent: _t,
    curve: Curves.linear,
  );

  // The theme's pips token, cut under Reduce Motion.
  RawMotion get _motion => CyberdeckMotion.of(context).pips;

  @override
  void didUpdateWidget(CyberdeckPips old) {
    super.didUpdateWidget(old);
    if (old.shown == widget.shown) return;
    final motion = _motion;
    _t.duration = RawMotion.durationOf(motion);
    _eased.curve = RawMotion.curveOf(motion);
    if (_t.duration == Duration.zero) {
      _t.value = widget.shown ? 1 : 0;
    } else if (widget.shown) {
      _t.forward();
    } else {
      _t.reverse();
    }
  }

  @override
  void dispose() {
    _eased.dispose();
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final colors = theme.colors;
    final kind = theme.focusIndicator;
    if (kind == CyberdeckFocus.none) return widget.child;
    return CustomPaint(
      foregroundPainter: _PipPainter(
        t: _eased,
        // The marks' own ink where a part names the focus block's.
        color: widget.color == colors.focus ? colors.focusMark : widget.color,
        onFaceColor: widget.onSurfaceColor,
        border: widget.border,
        spec: widget.spec,
        kind: kind,
        direction: Directionality.of(context),
      ),
      child: widget.child,
    );
  }
}

class _PipPainter extends CustomPainter {
  _PipPainter({
    required this.t,
    required this.color,
    required this.onFaceColor,
    required this.border,
    required this.spec,
    required this.kind,
    required this.direction,
  }) : super(repaint: t);

  final Animation<double> t;
  final Color color;
  final Color? onFaceColor;
  final OutlinedBorder border;
  final CyberdeckPipSpec spec;
  final CyberdeckFocus kind;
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
    if (kind != CyberdeckFocus.pips) {
      _paintLine(canvas, box, v);
      return;
    }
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

  // The outline or the brackets: the part's shape a gap off it (inside it
  // for a row's marks), a 2 px line.
  void _paintLine(Canvas canvas, Rect box, double v) {
    final gap = spec.gap.dx + 1;
    final at = box.inflate(gap);
    if (at.isEmpty) return;
    final path = cyberdeckInset(
      border,
      EdgeInsets.all(-gap),
    ).getOuterPath(at, textDirection: direction);
    final ink = spec.gap.dx < 0 && onFaceColor != null ? onFaceColor! : color;
    final paint = Paint()
      ..color = ink.withValues(alpha: ink.a * v)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final scale = 1.08 - 0.08 * v;
    canvas
      ..save()
      ..translate(box.center.dx, box.center.dy)
      ..scale(scale)
      ..translate(-box.center.dx, -box.center.dy);
    if (spec.clipToBox) canvas.clipRect(box);
    if (kind == CyberdeckFocus.bracket) {
      final r = cyberdeckCornerRadii(border, at.size, direction);
      double reach(Radius c) => math.max(c.x, c.y) + spec.legs * 0.6;
      final tl = reach(r.topLeft), tr = reach(r.topRight);
      final br = reach(r.bottomRight), bl = reach(r.bottomLeft);
      canvas.clipPath(
        Path()
          ..addRect(Rect.fromLTWH(at.left - 2, at.top - 2, tl + 2, tl + 2))
          ..addRect(Rect.fromLTWH(at.right - tr, at.top - 2, tr + 2, tr + 2))
          ..addRect(
            Rect.fromLTWH(at.right - br, at.bottom - br, br + 2, br + 2),
          )
          ..addRect(Rect.fromLTWH(at.left - 2, at.bottom - bl, bl + 2, bl + 2)),
      );
    }
    canvas
      ..drawPath(path, paint)
      ..restore();
  }

  @override
  bool shouldRepaint(_PipPainter old) =>
      old.t != t ||
      old.color != color ||
      old.onFaceColor != onFaceColor ||
      old.border != border ||
      old.spec != spec ||
      old.kind != kind ||
      old.direction != direction;
}

/// A flat cut block: [fill] inside [border], an [edge] line of [width]
/// along its inside, both moving to new values in a short linear blend.
/// [builder] draws what stands on it in the blended [foreground].
///
/// A part's [style] reaches the block: its `shadows` under it, or, for a
/// `depth` above 0, a hard drop of its edge text colour that many pixels below it,
/// the block standing off the page as a plate; its `backgroundBuilder`
/// around what stands on it, inside the fill, and its `foregroundBuilder`
/// around [builder]'s widget.
typedef CyberdeckSurface = CyberdeckFace;

/// The same as [CyberdeckSurface], under its old name.
@Deprecated('Use CyberdeckSurface. This was deprecated in cyberdeck_ui 4.1.0.')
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
    this.style,
    super.duration = const Duration(milliseconds: 70),
    super.curve = Curves.linear,
  });

  /// Its shape.
  final OutlinedBorder border;

  /// Its inside.
  final Color fill;

  /// Its edge line's text colour.
  final Color edge;

  /// Its edge line's width; 0: none.
  final double width;

  /// The text colour of what stands on it.
  final Color foreground;

  /// Builds what stands on it, in the blended [foreground].
  final Widget Function(BuildContext context, Color foreground) builder;

  /// The part's style at its states, for its shadows, depth and builders.
  final RawStyleOf? style;

  @override
  AnimatedWidgetBaseState<CyberdeckSurface> createState() => _DeckFaceState();
}

class _DeckFaceState extends AnimatedWidgetBaseState<CyberdeckSurface> {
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
    if (t <= 0 || t >= 1 || beginFg == endFg || fill.a <= 0.5) {
      fg = _fg!.evaluate(animation)!;
    } else {
      // Across a block's change (an outlined button's press inverting it),
      // the words keep whichever end's ink stands further from the block
      // between, so they never fade through its tone.
      fg =
          RawPalette.contrastRatio(beginFg, fill) >=
              RawPalette.contrastRatio(endFg, fill)
          ? beginFg
          : endFg;
    }
    final style = widget.style;
    final states = style?.states ?? const <WidgetState>{};
    final depth = style?.depth ?? 0;
    var content = widget.builder(context, fg);
    final front = style?.foregroundBuilder;
    if (front != null) content = front(context, states, content);
    final back = style?.backgroundBuilder;
    if (back != null) content = back(context, states, content);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: fill,
        shape: widget.border.copyWith(
          side: edge.a == 0 || widget.width <= 0
              ? BorderSide.none
              : BorderSide(color: edge, width: widget.width),
        ),
        shadows:
            style?.shadows ??
            (depth > 0
                ? [
                    BoxShadow(
                      color: edge.a == 0
                          ? CyberdeckTheme.of(context).colors.line
                          : edge.withValues(alpha: 1),
                      offset: Offset(0, depth),
                    ),
                  ]
                : null),
      ),
      child: content,
    );
  }
}

/// Hazard stripes: [color] bands [CyberdeckStripes.width] wide and
/// [CyberdeckStripes.gap] apart, rising at [CyberdeckStripes.angle] degrees
/// (7 px bands 7 px apart at 45 degrees by default).
class CyberdeckHazardPainter extends CustomPainter {
  /// Stripes in [color], in [stripes]' pattern.
  const CyberdeckHazardPainter(
    this.color, {
    this.stripes = CyberdeckStripes.standard,
  });

  /// The bands' text colour.
  final Color color;

  /// The bands' angle, width and gap.
  final CyberdeckStripes stripes;

  @override
  void paint(Canvas canvas, Size size) {
    if (stripes.width <= 0) return;
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    final paint = Paint()..color = color;
    // A band w wide across a line rising at θ takes w / sin θ along x, and
    // climbs h over h / tan θ.
    final standard = stripes.angle == 45;
    final rad = stripes.angle * math.pi / 180;
    final along = standard ? math.sqrt2 : 1 / math.sin(rad);
    final period = (stripes.width + stripes.gap) * along;
    final band = stripes.width * along;
    final h = size.height;
    final run = standard ? h : h / math.tan(rad);
    final from = math.min(-run, 0.0) - band;
    for (
      var x = standard ? -h : from;
      x < size.width + run.abs();
      x += period
    ) {
      canvas.drawPath(
        Path()
          ..moveTo(x, h)
          ..lineTo(x + band, h)
          ..lineTo(x + band + run, 0)
          ..lineTo(x + run, 0)
          ..close(),
        paint,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(CyberdeckHazardPainter old) =>
      old.color != color || old.stripes != stripes;
}

/// [a] mixed [t] of the way to [b].
Color cyberdeckMix(Color a, Color b, double t) => Color.lerp(a, b, t)!;

/// [base] with [layer] at [alpha] laid over it: the hover overlay.
Color cyberdeckOver(Color base, Color layer, double alpha) =>
    Color.alphaBlend(layer.withValues(alpha: alpha), base);

const Color _white = Color(0xFFFFFFFF);
const Color _black = Color(0xFF000000);

/// A button's text colours for a widget state set: its block's `fill`, its `edge` line
/// of `width`, and the `foreground` of its text.
typedef CyberdeckButtonColors = ({
  Color fill,
  Color edge,
  double width,
  Color foreground,
});

/// The same as [CyberdeckButtonColors].
@Deprecated(
  'Use CyberdeckButtonColors. This was deprecated in cyberdeck_ui 4.1.0.',
)
typedef CyberdeckButtonFace = CyberdeckButtonColors;

/// The text colours of a button of the given kind in [states].
CyberdeckButtonColors cyberdeckButtonColors(
  CyberdeckThemeData theme,
  Set<WidgetState> states, {
  bool primary = false,
  bool text = false,
  bool destructive = false,
  bool selected = false,
}) {
  final c = theme.colors;
  final clear = c.background.withValues(alpha: 0);
  final night = c.brightness == Brightness.dark;
  final hovered = states.contains(WidgetState.hovered);
  final pressed = states.contains(WidgetState.pressed);
  if (states.contains(WidgetState.disabled)) {
    return (
      fill: text ? clear : c.disabled,
      edge: text ? clear : c.disabled,
      width: theme.stroke,
      foreground: c.textFaint,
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
  final ink = destructive ? c.danger : (text ? c.lineText : c.text);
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
    return (
      fill: focus,
      edge: focus,
      width: theme.stroke * 1.5,
      foreground: c.onFocus,
    );
  }
  return (
    fill: hovered ? line.withValues(alpha: 0.12) : clear,
    edge: line,
    width: theme.stroke * 1.5,
    foreground: ink,
  );
}

/// The same as [cyberdeckButtonColors].
@Deprecated(
  'Use cyberdeckButtonColors. This was deprecated in cyberdeck_ui 4.1.0.',
)
CyberdeckButtonColors cyberdeckButtonFace(
  CyberdeckThemeData theme,
  Set<WidgetState> states, {
  bool primary = false,
  bool text = false,
  bool destructive = false,
  bool selected = false,
}) => cyberdeckButtonColors(
  theme,
  states,
  primary: primary,
  text: text,
  destructive: destructive,
  selected: selected,
);

/// The contrasting partner text colour for stepped plinths, corner locks and trace
/// lines: each palette's `line` text colour in both In dark and light mode (falling back to
/// `focus` when `line` equals `fill`, as in Ice Night).
Color cyberdeckRailColor(CyberdeckColors colors, {bool destructive = false}) {
  if (destructive) return colors.danger;
  return colors.line == colors.fill ? colors.focus : colors.line;
}

/// Paints a pixel-sharp 4-point diamond centred at [center] with half-width
/// [radius].
void paintCyberdeckDiamond(
  Canvas canvas,
  Offset center,
  double radius,
  Paint paint,
) {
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

/// Armored HUD corner-lock brackets hugging the inside of a part's resolved
/// shape, following its corners (a cut border's, one by one) and mirroring
/// in RTL; at the box's corners on a shape with no corners to read. On any
/// corner but a 45° cut (a notch, a step, a scoop, a round) they run along
/// the shape's own outline, inset evenly, so the frame and the panel agree.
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
  final OutlinedBorder border;

  /// The clamps' text colour.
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

  /// Text colour for the centre datum ticks; defaults to [color].
  final Color? centerTickColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || color.a == 0) return;
    final r = cyberdeckCornerRadii(border, size, direction);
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

    if (!_cutAt45(border)) {
      // Any other corner (a notch, a step, a scoop, a round): the clamps run
      // along the part's own outline, inset evenly, so frame and panel
      // agree, out to the same wings.
      final outline = cyberdeckInset(border, EdgeInsets.all(inset))
          .getOuterPath(
            (Offset.zero & size).deflate(inset),
            textDirection: direction,
          );
      final s = strokeWidth;
      canvas
        ..save()
        ..clipPath(
          Path()
            ..addRect(Rect.fromLTRB(-s, -s, l + tl + wx, t + tl + wy))
            ..addRect(
              Rect.fromLTRB(right - tr - wx, -s, size.width + s, t + tr + wy),
            )
            ..addRect(
              Rect.fromLTRB(
                right - br - wx,
                b - br - wy,
                size.width + s,
                size.height + s,
              ),
            )
            ..addRect(
              Rect.fromLTRB(-s, b - bl - wy, l + bl + wx, size.height + s),
            ),
        )
        ..drawPath(outline, paint)
        ..restore();
    } else {
      _bevelClamps(canvas, paint, l, t, right, b, tl, tr, br, bl, wx, wy);
    }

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

  // Whether [border]'s corners are cut at 45°, the clamps' own drawing.
  static bool _cutAt45(OutlinedBorder border) => switch (border) {
    CyberdeckCutBorder(:final style) ||
    RawCornerBorder(:final style) => style == RawCornerStyle.bevel,
    BeveledRectangleBorder() => true,
    _ => false,
  };

  // The clamps on 45° cuts: each an arm along the side, the cut, and an
  // arm along the top or the foot.
  static void _bevelClamps(
    Canvas canvas,
    Paint paint,
    double l,
    double t,
    double right,
    double b,
    double tl,
    double tr,
    double br,
    double bl,
    double wx,
    double wy,
  ) {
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
  final OutlinedBorder border;

  /// Dash text colour.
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
    if (size.isEmpty || color.a == 0 || strokeWidth <= 0) return;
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

  /// Notch text colour.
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

  /// Rail text colour.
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

  /// Main rule text colour.
  final Color color;

  /// Sub-track and micro-tick text colour.
  final Color subColor;

  /// Reading direction.
  final TextDirection direction;

  /// Main bar height.
  final double ruleWidth;

  /// Optional thicker accent datum segment at reading start.
  final double datumLength;

  /// Accent datum segment text colour.
  final Color? datumColor;

  /// Whether to paint evenly spaced micro ruler ticks.
  final bool showTicks;

  /// Whether to terminate the reading end with a diamond node.
  final bool endDiamond;

  /// Optional inward margin before the reading-end terminal diamond.
  final double endInset;

  /// Optional partner text colour for telemetry tail blocks at the reading end.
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
      paintCyberdeckDiamond(
        canvas,
        Offset(dx, y + ruleWidth / 2),
        3.2,
        mainPaint,
      );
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

/// The HUD grid's line text colour on the page background at [strength] (1 full, 0.5
/// faint): in dark mode the rule at 44% over the background at full strength, low
/// enough that a line beside a figure never reads as one of its strokes; in
/// light mode white drafting lines over the warm paper.
Color cyberdeckGridLineColor(CyberdeckColors colors, [double strength = 1]) {
  if (colors.brightness == Brightness.dark) {
    return Color.alphaBlend(
      colors.rule.withValues(alpha: 0.44 * strength),
      colors.background,
    );
  }
  return strength >= 1
      ? colors.raised
      : Color.alphaBlend(
          colors.raised.withValues(alpha: 0.1 + 0.9 * strength),
          colors.background,
        );
}

/// The HUD grid's crosshair text colour behind content: in dark mode the rule at 72%
/// over the background, a step above the grid line as the line is above the
/// background; in light mode the rule at 24% over the paper.
Color cyberdeckGridNodeColor(CyberdeckColors colors) =>
    colors.brightness == Brightness.dark
    ? Color.alphaBlend(colors.rule.withValues(alpha: 0.72), colors.background)
    : Color.alphaBlend(colors.rule.withValues(alpha: 0.24), colors.background);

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

  /// Trace stroke text colour.
  final Color busColor;

  /// Diamond junction node text colour.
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

  /// Connecting line text colour.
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

  /// Connecting line text colour.
  final Color traceColor;

  /// Junction diamond text colour.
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
    paintCyberdeckDiamond(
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

  /// Primary crown fill text colour.
  final Color accentColor;

  /// Secondary partner bar text colour.
  final Color partnerColor;

  /// Full-width base hairline text colour.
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
/// - Under the content region: faint grid lines and major intersection `+`
///   reticles, held back so the text over them read.
/// - In open desktop bays beyond [contentSpan] (zero text): a stronger
///   diagnostic grid, vertical bay boundary rail, graduated outer calibration
///   ruler scale, and corner reticle markers.
class CyberdeckHudGridPainter extends CustomPainter {
  /// HUD coordinate field over [size].
  const CyberdeckHudGridPainter({
    this.kind = CyberdeckGridKind.lines,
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

  /// What the grid draws under the content.
  final CyberdeckGridKind kind;

  /// The grid's line text colour.
  final Color gridColor;

  /// The crosshairs' and dots' text colour.
  final Color nodeColor;

  /// Stronger structural grid text colour for empty open bays (no text).
  final Color openBayRuleColor;

  /// Crosshair reticle text colour for empty open bays.
  final Color openBayReticleColor;

  /// Accent text colour for outer bay calibration diamonds and datum ticks.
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

    if (kind == CyberdeckGridKind.none || cell <= 0) return;
    // 1. The grid across the full ground, in its kind.
    switch (kind) {
      case CyberdeckGridKind.lines:
        for (var x = cell; x < size.width; x += cell) {
          canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
        }
        for (var y = cell; y < size.height; y += cell) {
          canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
        }
      case CyberdeckGridKind.dots:
        final dot = Paint()..color = nodeColor;
        for (var x = cell; x < size.width; x += cell) {
          for (var y = cell; y < size.height; y += cell) {
            canvas.drawRect(Rect.fromLTWH(x - 1, y - 1, 2, 2), dot);
          }
        }
      case CyberdeckGridKind.crosshairs:
        const arm = 3.0;
        for (var x = cell; x < size.width; x += cell) {
          for (var y = cell; y < size.height; y += cell) {
            canvas
              ..drawLine(Offset(x - arm, y), Offset(x + arm, y), gridPaint)
              ..drawLine(Offset(x, y - arm), Offset(x, y + arm), gridPaint);
          }
        }
      case CyberdeckGridKind.hex:
        // Flat-topped hexagons a pitch across, in rows offset by half.
        final r = cell / 2;
        final h = r * math.sqrt(3) / 2;
        final stroke = Paint()
          ..color = gridColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1;
        final mesh = Path();
        var col = 0;
        for (var cx = 0.0; cx < size.width + r; cx += r * 1.5, col++) {
          for (
            var cy = col.isOdd ? h : 0.0;
            cy < size.height + h;
            cy += 2 * h
          ) {
            mesh
              ..moveTo(cx + r, cy)
              ..lineTo(cx + r / 2, cy + h)
              ..lineTo(cx - r / 2, cy + h)
              ..lineTo(cx - r, cy)
              ..lineTo(cx - r / 2, cy - h)
              ..lineTo(cx + r / 2, cy - h)
              ..close();
          }
        }
        canvas.drawPath(mesh, stroke);
      case CyberdeckGridKind.none:
        break;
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
      paintCyberdeckDiamond(
        canvas,
        Offset(bayX, 14),
        3.2,
        Paint()..color = accentColor,
      );
      paintCyberdeckDiamond(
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
        paintCyberdeckDiamond(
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
      old.kind != kind ||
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
    this.kind = CyberdeckGridKind.lines,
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

  /// What the grid draws.
  final CyberdeckGridKind kind;

  /// The grid's line text colour.
  final Color gridColor;

  /// The crosshairs' and dots' text colour.
  final Color nodeColor;

  /// Stronger structural grid text colour for empty open bays (no text).
  final Color openBayRuleColor;

  /// Crosshair reticle text colour for empty open bays.
  final Color openBayReticleColor;

  /// Accent text colour for outer bay calibration diamonds and datum ticks.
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
    if (old.kind != widget.kind ||
        old.gridColor != widget.gridColor ||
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
      kind: widget.kind,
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
        kind: widget.kind,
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
    required this.kind,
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

  final CyberdeckGridKind kind;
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
      old.kind != kind ||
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

/// Fine horizontal scanlines on a page's background, as on a display, under its
/// parts: a 1 px line of [color] every [pitch] px ([CyberdeckGrid.scanlines]).
class CyberdeckScanlinesPainter extends CustomPainter {
  /// Scanlines in [color].
  const CyberdeckScanlinesPainter({required this.color, this.pitch = 3});

  /// The lines' text colour.
  final Color color;

  /// The distance from one line to the next.
  final double pitch;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || color.a == 0 || pitch < 1) return;
    final paint = Paint()..color = color;
    for (var y = 0.0; y < size.height; y += pitch) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 1), paint);
    }
  }

  @override
  bool shouldRepaint(CyberdeckScanlinesPainter old) =>
      old.color != color || old.pitch != pitch;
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

  /// Armored corner-lock bracket text colour.
  final Color bracketColor;

  /// Continuous start-edge bus line text colour.
  final Color busColor;

  /// Perimeter hairline text colour.
  final Color ruleColor;

  /// Micro ruler tick text colour along the start bus spine.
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
          paintCyberdeckDiamond(canvas, Offset(busX, topY), 2.4, cap);
          paintCyberdeckDiamond(canvas, Offset(busX, botY), 2.4, cap);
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
      paintCyberdeckDiamond(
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
