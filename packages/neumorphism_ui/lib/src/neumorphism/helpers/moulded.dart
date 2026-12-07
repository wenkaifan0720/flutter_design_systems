// Where every part reads its style: the layers resolved at the part's states. A style's outline is drawn as given: one
// of the look's own borders (rounded, each corner its own if wanted, a stadium, a circle) carries the relief, insets and
// press the parts know how to draw.
import 'package:flutter/widgets.dart';

import '../component_themes.dart';
import '../theme.dart';

/// [RawStyleOf] for a part at [states]: [layers] resolved, the first given winning. A style's outline is drawn
/// as given, any radius, a square corner too.
RawStyleOf neumorphicStyleOf(
  List<NeumorphicStyle?> layers,
  Set<WidgetState> states,
) => RawStyleOf(layers, states);

/// The same as [neumorphicStateColors].
@Deprecated(
  'Use neumorphicStateColors. This was deprecated in neumorphism_ui 4.1.0.',
)
RawStyleOf neumorphicStateInk(RawStyleOf look, NeumorphicColors c) =>
    neumorphicStateColors(look, c);

/// [look] with its state's own text colour kept: an app's side or edge colour that holds in every state sets the outline's
/// width and shape, and a part in error draws them in the look's failure text colour ([NeumorphicColors.danger]), as Material's
/// InputDecorator does with a plain border and no error border. A value the app gives the error state itself (a
/// [WidgetStateProperty] that answers [WidgetState.error] with its own value) stays as given. Out of use, a part's
/// colours, the app's outline among them, move toward the background ([NeumorphicOutOfUse]), so that state keeps its
/// signal too.
///
/// ```dart
/// final look = neumorphicStateColors(neumorphicStyleOf([style, theme.textFieldStyle], states), theme.colors);
/// ```
RawStyleOf neumorphicStateColors(RawStyleOf look, NeumorphicColors c) {
  if (!look.states.contains(WidgetState.error)) return look;
  final calm = RawStyleOf(
    look.layers,
    {...look.states}..remove(WidgetState.error),
  );
  final side = look.side;
  final edge = look.sideColor;
  final keepSide = side != null && side == calm.side;
  final keepEdge = edge != null && edge == calm.sideColor;
  if (!keepSide && !keepEdge) return look;
  return RawStyleOf([
    NeumorphicStyle(
      side: keepSide
          ? WidgetStatePropertyAll(side.copyWith(color: c.danger))
          : null,
      sideColor: keepEdge ? WidgetStatePropertyAll(c.danger) : null,
    ),
    ...look.layers,
  ], look.states);
}

/// [base] held to [look]'s sizes, as a button's style holds its own: its fixed size where it gives one (an axis left
/// infinite stays free), between its least and its most; a size the style leaves out keeps [base]'s.
BoxConstraints neumorphicSizeConstraints(
  RawStyleOf look, [
  BoxConstraints base = const BoxConstraints(),
]) {
  final fixed = look.fixedSize;
  final least = look.minimumSize;
  final most = look.maximumSize;
  var constraints = BoxConstraints(
    minWidth: least?.width ?? base.minWidth,
    minHeight: least?.height ?? base.minHeight,
    maxWidth: most?.width ?? base.maxWidth,
    maxHeight: most?.height ?? base.maxHeight,
  );
  if (fixed != null) {
    constraints = constraints.tighten(
      width: fixed.width.isFinite ? fixed.width : null,
      height: fixed.height.isFinite ? fixed.height : null,
    );
  }
  return constraints;
}

/// The same as [neumorphicSurfaceStyle].
@Deprecated(
  'Use neumorphicSurfaceStyle. This was deprecated in neumorphism_ui 4.1.0.',
)
NeumorphicStyle neumorphicFaceStyle(List<NeumorphicStyle?> layers) =>
    neumorphicSurfaceStyle(layers);

/// The surface slots of [layers], for the well or plate a part sets its content on: its fill, edge, outline, corners, space
/// and relief, without the part's sizes, text, cursor or motion (the part keeps those for itself).
NeumorphicStyle neumorphicSurfaceStyle(List<NeumorphicStyle?> layers) {
  final s = NeumorphicStyle.layered(layers);
  return NeumorphicStyle(
    backgroundColor: s.backgroundColor,
    sideColor: s.sideColor,
    side: s.side,
    shape: s.shape,
    borderRadius: s.borderRadius,
    corners: s.corners,
    padding: s.padding,
    depth: s.depth,
    shadows: s.shadows,
    slots: s.slots,
  );
}

/// The widest [look] lets a part stand that is at most [most] wide of its own: its fixed width, its most, or [most].
double neumorphicMostWidth(RawStyleOf look, double most) =>
    neumorphicSizeConstraints(look, BoxConstraints(maxWidth: most)).maxWidth;

/// [base] held to [look]'s sizes: its fixed size where it gives one, else [base] between its least and its most. For
/// a part that paints at a size of its own (a mark, a dial, a knob).
Size neumorphicSizeOf(RawStyleOf look, Size base) =>
    neumorphicSizeConstraints(look).normalize().constrain(base);

/// [style] without its sizes (`fixedSize`, `minimumSize`, `maximumSize`): for the row round a control that takes
/// them, so a radio's or a checkbox's size sets its mark and never squeezes the row its text stands in.
NeumorphicStyle? neumorphicUnsized(NeumorphicStyle? style) => style == null
    ? null
    : NeumorphicStyle(
        backgroundColor: style.backgroundColor,
        foregroundColor: style.foregroundColor,
        iconColor: style.iconColor,
        sideColor: style.sideColor,
        overlayColor: style.overlayColor,
        side: style.side,
        shape: style.shape,
        borderRadius: style.borderRadius,
        corners: style.corners,
        padding: style.padding,
        alignment: style.alignment,
        textStyle: style.textStyle,
        iconSize: style.iconSize,
        mouseCursor: style.mouseCursor,
        depth: style.depth,
        shadows: style.shadows,
        tapTargetSize: style.tapTargetSize,
        motion: style.motion,
        backgroundBuilder: style.backgroundBuilder,
        foregroundBuilder: style.foregroundBuilder,
        slots: style.slots,
      );

/// [look]'s sizes as constraints ([neumorphicSizeConstraints]), or null when the style gives none, so a part keeps its
/// own: for a part that lays out a size of its own (a bank's cells).
BoxConstraints? neumorphicGivenSize(RawStyleOf look) =>
    look.fixedSize == null &&
        look.minimumSize == null &&
        look.maximumSize == null
    ? null
    : neumorphicSizeConstraints(look);

/// [child] held to [look]'s sizes ([neumorphicSizeConstraints]); [child] itself when the style gives none.
Widget neumorphicSized(RawStyleOf look, Widget child) =>
    look.fixedSize == null &&
        look.minimumSize == null &&
        look.maximumSize == null
    ? child
    : ConstrainedBox(
        constraints: neumorphicSizeConstraints(look),
        child: child,
      );
