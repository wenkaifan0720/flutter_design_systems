// What a style gives a Carbon part, slot by slot: its box's size, its
// outline and line, its words and glyphs, the layers an app draws under and
// over it, its cursor, its target and its motion. Each helper leaves a part
// untouched by a style exactly as it was.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../layer.dart';
import '../theme.dart';

/// The cursor [layers] give a pressable part: the first layer's
/// [RawStyle.mouseCursor] for its state, a hand (an arrow when disabled)
/// where it gives none; null when no layer gives one, so the part keeps
/// its own.
///
/// ```dart
/// RawButton(mouseCursor: carbonCursor([style, theme.cardStyle]), onPressed: open, builder: build)
/// ```
MouseCursor? carbonCursor(List<RawStyle?> layers) =>
    layers.any((layer) => layer?.mouseCursor != null)
    ? WidgetStateMouseCursor.resolveWith(
        (states) =>
            RawStyleOf(layers, states).mouseCursor ??
            (states.contains(WidgetState.disabled)
                ? SystemMouseCursors.basic
                : SystemMouseCursors.click),
      )
    : null;

/// The pointer over a part that is dragged (a slider's track or thumb, a
/// reorder handle, a divider, a colour area, a wheel), as ui_core's
/// `RawRangeSlider` has it: the basic arrow when [enabled] is false,
/// grabbing for the whole drag ([dragging], wherever the pointer goes over
/// the part), else [idle] (the click cursor over a track, a grab over a
/// thumb). A style's [RawStyle.mouseCursor] in [layers], resolved for the
/// disabled and dragged states, stands over all of it.
///
/// ```dart
/// MouseRegion(cursor: carbonDragCursor(layers, enabled: on, dragging: held, idle: SystemMouseCursors.click))
/// ```
MouseCursor carbonDragCursor(
  List<RawStyle?> layers, {
  required bool enabled,
  required bool dragging,
  required MouseCursor idle,
}) {
  final states = <WidgetState>{
    if (!enabled) WidgetState.disabled,
    if (enabled && dragging) WidgetState.dragged,
  };
  final own = RawStyleOf(layers, states).mouseCursor;
  if (own != null) {
    return WidgetStateProperty.resolveAs<MouseCursor>(own, states);
  }
  return !enabled
      ? SystemMouseCursors.basic
      : dragging
      ? SystemMouseCursors.grabbing
      : idle;
}

/// A part's box as [style] sizes it, as Material's `ButtonStyle` does: its
/// `fixedSize` in each direction it gives (a side it leaves infinite keeps
/// the part's), else at least its `minimumSize` (else [minWidth] and
/// [minHeight], the part's own, which yield to a `maximumSize` under them)
/// and at most its `maximumSize` (else [maxWidth] and [maxHeight]).
///
/// ```dart
/// ConstrainedBox(constraints: carbonConstraints(RawStyleOf([style], const {}), minHeight: 44), child: row)
/// ```
BoxConstraints carbonConstraints(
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

/// [child] sized by [style] ([carbonConstraints] over [minWidth] and
/// [minHeight], the part's own least); untouched by [style] and with no
/// least of its own, [child] itself.
///
/// ```dart
/// carbonSized(RawStyleOf([style], states), box, minHeight: 40)
/// ```
Widget carbonSized(
  RawStyleOf style,
  Widget child, {
  double minWidth = 0,
  double minHeight = 0,
  double maxWidth = double.infinity,
  double maxHeight = double.infinity,
}) =>
    style.fixedSize == null &&
        style.minimumSize == null &&
        style.maximumSize == null &&
        minWidth == 0 &&
        minHeight == 0 &&
        maxWidth == double.infinity &&
        maxHeight == double.infinity
    ? child
    : ConstrainedBox(
        constraints: carbonConstraints(
          style,
          minWidth: minWidth,
          minHeight: minHeight,
          maxWidth: maxWidth,
          maxHeight: maxHeight,
        ),
        child: child,
      );

/// A drawn surface's size ([own]: a checkbox's box, a switch's track, a
/// radio's circle, an avatar) as [style] gives it: its `fixedSize` in each
/// direction it gives, else [own]; at least its `minimumSize` (unless
/// [least] is false, where the part's row takes it) and at most its
/// `maximumSize`.
///
/// ```dart
/// carbonIndicatorSize(RawStyleOf([style], states), const Size.square(22))
/// ```
Size carbonIndicatorSize(RawStyleOf style, Size own, {bool least = true}) {
  final fixed = style.fixedSize;
  final lowest = least ? style.minimumSize : null;
  final most = style.maximumSize;
  double side(double own, double? f, double? lo, double? hi) {
    var v = f != null && f.isFinite ? f : own;
    if (lo != null) v = math.max(v, lo);
    return hi == null ? v : math.min(v, hi);
  }

  return Size(
    side(own.width, fixed?.width, lowest?.width, most?.width),
    side(own.height, fixed?.height, lowest?.height, most?.height),
  );
}

/// The same as [carbonIndicatorSize].
@Deprecated('Use carbonIndicatorSize. This was deprecated in carbon_ui 0.2.1.')
Size carbonFaceSize(RawStyleOf style, Size own, {bool least = true}) =>
    carbonIndicatorSize(style, own, least: least);

/// [decoration] for what stands [inset] inside it: its radii each less [inset]
/// (none under zero), so a picture's corners in a framed part run with
/// the frame's.
CarbonDecoration carbonNested(
  CarbonDecoration decoration,
  double inset,
  TextDirection direction,
) {
  if (decoration.round || decoration.shape != null || inset == 0) {
    return decoration;
  }
  final r = decoration.radii.resolve(direction);
  Radius less(Radius c) =>
      Radius.elliptical(math.max(0, c.x - inset), math.max(0, c.y - inset));
  return decoration.copyWith(
    radii: BorderRadius.only(
      topLeft: less(r.topLeft),
      topRight: less(r.topRight),
      bottomLeft: less(r.bottomLeft),
      bottomRight: less(r.bottomRight),
    ),
  );
}

/// A clip of [decoration]'s outline ([carbonDecorationOutline]).
typedef CarbonDecorationClipper = CarbonInkClipper;

/// The same as [CarbonDecorationClipper], under its old name.
@Deprecated(
  'Use CarbonDecorationClipper. This was deprecated in carbon_ui 0.2.1.',
)
class CarbonInkClipper extends CustomClipper<Path> {
  /// A clip of [decoration]'s outline, read in [direction].
  const CarbonInkClipper(this.decoration, this.direction);

  /// The text colour whose outline is the clip.
  final CarbonDecoration decoration;

  /// The same as [decoration].
  @Deprecated('Use decoration. This was deprecated in carbon_ui 0.2.1.')
  CarbonDecoration get ink => decoration;

  /// Which way the radii read.
  final TextDirection direction;

  @override
  Path getClip(Size size) =>
      carbonDecorationOutline(decoration, Offset.zero & size, direction);

  @override
  bool shouldReclip(CarbonDecorationClipper old) =>
      old.decoration != decoration || old.direction != direction;
}

/// [child], a control's surface, in a target at least the minimum touch target, which
/// [RawStyle.tapTargetSize] may raise (never lower); with no target size
/// given and a surface [style] leaves unsized, [child] itself.
///
/// ```dart
/// carbonTarget(RawStyleOf([style], states), box)
/// ```
Widget carbonTarget(RawStyleOf style, Widget child, {bool always = false}) {
  final given = style.tapTargetSize;
  if (given == null &&
      !always &&
      style.fixedSize == null &&
      style.maximumSize == null) {
    return child;
  }
  return Builder(
    builder: (context) {
      final floor = RawTapTargets.of(context).sizeOn();
      return RawTapTargetPadding(
        minSize: given == null
            ? floor
            : Size(
                math.max(floor.width, given.width),
                math.max(floor.height, given.height),
              ),
        child: child,
      );
    },
  );
}

/// Whether [style] shapes its part: a shape, a radius or corners of its own.
///
/// ```dart
/// carbonShaped(RawStyleOf([style, theme.cardStyle], const {}))
/// ```
bool carbonShaped(RawStyleOf style) =>
    style.shape != null || style.borderRadius != null || style.corners != null;

/// The states a part keeps its own line's colour in, whatever a style gives
/// every state: wrong and off.
const Set<WidgetState> _ownLineStates = {
  WidgetState.error,
  WidgetState.disabled,
};

/// The colour of a part's line as [style] gives it over [own], the part's
/// own for its states: [RawStyle.side]'s colour, else [RawStyle.sideColor], else
/// [own]. Wrong ([WidgetState.error]) or off ([WidgetState.disabled]), the
/// part keeps [own] (the danger text colour, the faint line) on the side's width and
/// shape, unless the style gives that state a colour of its own (a value
/// that changes with it). A side of [BorderStyle.none] is the caller's.
///
/// ```dart
/// carbonLineColor(RawStyleOf([style], {WidgetState.error}), c.supportError)
/// ```
Color? carbonLineColor(RawStyleOf style, Color? own) {
  final side = style.side;
  final held = style.states.intersection(_ownLineStates);
  if (held.isEmpty) return side?.color ?? style.sideColor ?? own;
  final calm = style.at(style.states.difference(held));
  if (side != null && side.color != calm.side?.color) return side.color;
  final edge = style.sideColor;
  if (edge != null && edge != calm.sideColor) return edge;
  return own;
}

/// [own], a part's text colour, as [style] gives it: its fill
/// ([RawStyle.backgroundColor]), its line (the colour of [RawStyle.side], else
/// [RawStyle.sideColor], as [carbonLineColor] reads them, so a wrong or an off
/// part keeps its own colour; the side's width its weight, a side of
/// [BorderStyle.none] no line), its outline ([RawStyle.shape]; else
/// [RawStyle.borderRadius]; else [RawStyle.corners] over
/// [corners], the part's own steps, through the theme's scale at [size])
/// and its [RawStyle.shadows].
///
/// ```dart
/// carbonStyledDecoration(theme, layered, CarbonDecoration(fill: c.layer02, edge: c.borderStrong01), corners: const RawCorners.all(RawCorner.medium))
/// ```
CarbonDecoration carbonStyledDecoration(
  CarbonThemeData theme,
  RawStyleOf style,
  CarbonDecoration own, {
  RawCorners? corners,
  Size size = const Size(120, 48),
}) {
  final side = style.side;
  final none = side != null && side.style == BorderStyle.none;
  final shape = style.shape;
  final radius = style.borderRadius;
  final steps = style.corners;
  return CarbonDecoration(
    fill: style.backgroundColor ?? own.fill,
    edge: none ? null : carbonLineColor(style, own.edge),
    stroke: none ? own.stroke : side?.width ?? own.stroke,
    overlayColor: own.overlayColor,
    rules: own.edge != null
        ? own.rules
        : [
            if (!none)
              for (final r in own.rules)
                CarbonLine(
                  side: r.side,
                  color: carbonLineColor(style, r.color) ?? r.color,
                  width: side?.width ?? r.width,
                  inset: r.inset,
                  offset: r.offset,
                ),
          ],
    round: shape == null && radius == null && steps == null && own.round,
    radii:
        radius ??
        (steps == null
            ? own.radii
            : theme.radiiFor(corners ?? steps, size, override: steps)),
    shape: shape ?? own.shape,
    shadows: style.shadows ?? own.shadows,
  );
}

/// The same as [carbonStyledDecoration].
@Deprecated(
  'Use carbonStyledDecoration. This was deprecated in carbon_ui 0.2.1.',
)
CarbonDecoration carbonInk(
  CarbonThemeData theme,
  RawStyleOf style,
  CarbonDecoration own, {
  RawCorners? corners,
  Size size = const Size(120, 48),
}) => carbonStyledDecoration(theme, style, own, corners: corners, size: size);

/// [own] with only [style]'s outline and shadows: [RawStyle.shape], else
/// [RawStyle.borderRadius], else [RawStyle.corners] over [corners] at
/// [size]; and [RawStyle.shadows]. Its fill and its line stay [own]'s: for
/// a mark inside a part whose fill and line the same style gives the part
/// (the rule over a bar's current place).
CarbonDecoration carbonOutline(
  CarbonThemeData theme,
  RawStyleOf style,
  CarbonDecoration own, {
  RawCorners? corners,
  Size size = const Size(120, 48),
}) {
  final shape = style.shape;
  final radius = style.borderRadius;
  final steps = style.corners;
  return CarbonDecoration(
    fill: own.fill,
    edge: own.edge,
    stroke: own.stroke,
    overlayColor: own.overlayColor,
    rules: own.rules,
    round: shape == null && radius == null && steps == null && own.round,
    radii:
        radius ??
        (steps == null
            ? own.radii
            : theme.radiiFor(corners ?? steps, size, override: steps)),
    shape: shape ?? own.shape,
    shadows: style.shadows ?? own.shadows,
  );
}

/// [child] in the text and glyphs [style] gives over the part's own:
/// [text] merged with [RawStyle.textStyle], coloured [RawStyle.foregroundColor]
/// (else [foreground]); glyphs [RawStyle.iconSize] (else [iconSize]) in
/// [RawStyle.iconColor] (else the text's colour, else [iconColor]).
///
/// ```dart
/// carbonContent(layered, text: theme.textTheme.body01, foreground: c.textPrimary, iconSize: 18, child: row)
/// ```
Widget carbonContent(
  RawStyleOf style, {
  TextStyle? text,
  Color? foreground,
  double? iconSize,
  Color? iconColor,
  required Widget child,
}) {
  if (text == null &&
      foreground == null &&
      iconSize == null &&
      iconColor == null &&
      style.foregroundColor == null &&
      style.textStyle == null &&
      style.iconColor == null &&
      style.iconSize == null) {
    return child;
  }
  final words = style.foregroundColor ?? foreground;
  final merged = (text ?? const TextStyle())
      .merge(style.textStyle)
      .copyWith(color: words);
  final glyph = style.iconColor ?? style.foregroundColor ?? iconColor ?? words;
  final size = style.iconSize ?? iconSize;
  return DefaultTextStyle.merge(
    style: merged,
    child: glyph == null && size == null
        ? child
        : IconTheme.merge(
            data: IconThemeData(color: glyph, size: size),
            child: child,
          ),
  );
}

/// [child] with [style]'s layers: [RawStyle.backgroundBuilder] under it and
/// [RawStyle.foregroundBuilder] over it, for [states]; with neither,
/// [child] itself.
///
/// ```dart
/// carbonLayers(layered, states, box)
/// ```
Widget carbonLayers(RawStyleOf style, Set<WidgetState> states, Widget child) {
  final under = style.backgroundBuilder;
  final over = style.foregroundBuilder;
  if (under == null && over == null) return child;
  return Builder(
    builder: (context) {
      var shown = child;
      if (under != null) {
        shown = Stack(
          fit: StackFit.passthrough,
          children: [
            Positioned.fill(child: under(context, states, null)),
            shown,
          ],
        );
      }
      if (over != null) shown = over(context, states, shown);
      return shown;
    },
  );
}

/// [child] placed by [RawStyle.alignment] in its part's box; with none,
/// [child] itself.
///
/// ```dart
/// carbonAligned(layered, label)
/// ```
Widget carbonAligned(RawStyleOf style, Widget child) {
  final at = style.alignment;
  return at == null
      ? child
      : Align(alignment: at, widthFactor: 1, heightFactor: 1, child: child);
}

/// The spring [style]'s [RawStyle.motion] runs a part's change on, or null
/// for the theme's.
///
/// ```dart
/// CarbonFrame(decoration: decoration, spring: carbonSpring(layered), child: label)
/// ```
({double dampingRatio, double stiffness})? carbonSpring(RawStyleOf style) {
  final motion = style.motion;
  return motion == null ? null : CarbonMotion.springOf(motion);
}

/// [own] padding, or [RawStyle.padding] when [style] gives it.
///
/// ```dart
/// Padding(padding: carbonPadding(layered, context, const EdgeInsets.all(16)), child: body)
/// ```
EdgeInsetsGeometry carbonPadding(
  RawStyleOf style,
  BuildContext context,
  EdgeInsetsGeometry own,
) => style.padding(Directionality.maybeOf(context) ?? TextDirection.ltr) ?? own;
