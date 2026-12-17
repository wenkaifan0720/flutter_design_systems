// A part's corners on ui_core's per-part override: its own step on all four,
// or the steps its style's `corners` name, drawn in the theme's corner scale,
// so they mirror in RTL and follow the theme.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'ornaments.dart';
import 'lists.dart' show LacquerListGroup;
import 'merge.dart';
import 'theme.dart';

/// The corners a part whose own step is [step] draws: [corners] (its
/// style's) over it, each corner as given.
RawCorners lacquerCorners(RawCorner step, RawCorners? corners) =>
    corners?.over(RawCorners.all(step)) ?? RawCorners.all(step);

/// A part's outline at [step] on [theme]'s scheme, [corners] its style's.
///
/// A style's [shape] draws as given (any outline, a pill, a circle, corners
/// that differ), with its own side unless the style gives [styleSide]. Else
/// [borderRadius] (each corner's radius, in the scheme's corner style), else
/// [corners], each a step of the scheme over the part's own [step]; their
/// edge is [styleSide], else the part's own [side].
OutlinedBorder lacquerShape(
  LacquerThemeData theme,
  RawCorner step, {
  BorderSide side = BorderSide.none,
  BorderSide? styleSide,
  RawCorners? corners,
  OutlinedBorder? shape,
  BorderRadiusGeometry? borderRadius,
}) {
  if (shape != null) {
    return styleSide == null ? shape : shape.copyWith(side: styleSide);
  }
  final edge = styleSide ?? side;
  if (borderRadius != null) {
    return RawCornerBorder(
      style: theme.shapeScheme.corners.style,
      borderRadius: borderRadius,
      side: edge,
    );
  }
  return theme.shapeScheme.corners.borderOf(
    lacquerCorners(step, corners),
    side: edge,
  );
}

/// Resolves the border of an error or disabled control. A plain app border
/// supplies its width. A state-specific colour takes precedence over the
/// native error or the app colour blended into the page like an idle border.
BorderSide? lacquerStateSide(
  RawStyleOf style,
  LacquerThemeData theme, {
  double fade = 0.14,
}) {
  final side = style.side;
  final error = style.states.contains(WidgetState.error);
  final disabled = style.states.contains(WidgetState.disabled);
  if (!error && !disabled) return side;
  final edge = style.sideColor;
  if (side == null && edge == null) return null;
  final rest = style.at(
    {...style.states}..removeAll({WidgetState.error, WidgetState.disabled}),
  );
  if (side != null && side != rest.side) return side;
  final rim = side ?? BorderSide(width: theme.stroke);
  if (edge != null && edge != rest.sideColor) return rim.copyWith(color: edge);
  final ordinary = side?.color ?? edge!;
  final color = error
      ? theme.colors.danger
      : Color.lerp(
          theme.colors.background,
          ordinary.withValues(alpha: 1),
          fade,
        )!.withValues(alpha: ordinary.a);
  return rim.copyWith(color: color);
}

/// A large part's Deco cut at [step] on [theme]'s scheme: the step's radius
/// is the cut's size.
double lacquerCut(LacquerThemeData theme, RawCorner step) =>
    theme.shapeScheme.corners.radius(step);

/// A large part's outline from its style: the style's [shape] as given;
/// else the Deco cut, each corner's depth the style's [borderRadius] or the
/// scheme's radius for each of [corners]' steps (over the part's own
/// [step]), cut as the theme's ornament says ([LacquerOrnament.step]).
/// [foot] false keeps the bottom corners square.
OutlinedBorder lacquerOutline(
  LacquerThemeData theme,
  RawCorner step, {
  RawCorners? corners,
  OutlinedBorder? shape,
  BorderRadiusGeometry? borderRadius,
  bool foot = true,
}) {
  if (shape != null) return shape;
  if (borderRadius != null) {
    return LacquerDecoBorder(
      corners: borderRadius,
      step: theme.ornament.step,
      foot: foot,
    );
  }
  final steps = lacquerCorners(step, corners);
  final scale = theme.shapeScheme.corners;
  double at(RawCorner? s) => scale.radius(s ?? step);
  final uniform =
      steps.topStart == steps.topEnd &&
      steps.topStart == steps.bottomStart &&
      steps.topStart == steps.bottomEnd;
  if (uniform) {
    return LacquerDecoBorder(
      cut: at(steps.topStart),
      step: theme.ornament.step,
      foot: foot,
    );
  }
  return LacquerDecoBorder(
    corners: BorderRadiusDirectional.only(
      topStart: Radius.circular(at(steps.topStart)),
      topEnd: Radius.circular(at(steps.topEnd)),
      bottomStart: Radius.circular(at(steps.bottomStart)),
      bottomEnd: Radius.circular(at(steps.bottomEnd)),
    ),
    step: theme.ornament.step,
    foot: foot,
  );
}

/// [style] over [themed]: each slot [style] gives, else [themed]'s, as
/// `ButtonStyle.merge`; null when both are.
LacquerStyle? lacquerStyleOver(LacquerStyle? style, LacquerStyle? themed) =>
    style?.merge(themed) ?? themed;

/// How tall a control [height] tall stands at the reader's text size: every
/// control grows by the body line, so a field, a select and a button side by
/// side stay one height and large text stays clear of their edges.
double lacquerGrownHeight(BuildContext context, double height) =>
    RawControlBox.grownHeight(
      context,
      height,
      LacquerTheme.of(context).textTheme.body,
    );

/// A part's box as [style] sizes it, as Material's `ButtonStyle` does: its
/// `fixedSize` in each direction it gives (a side it leaves infinite keeps
/// the part's), else at least its `minimumSize` (else [minWidth] and
/// [minHeight], the part's own) and at most its `maximumSize` (else
/// [maxWidth] and [maxHeight]).
///
/// ```dart
/// ConstrainedBox(constraints: lacquerConstraints(RawStyleOf([style], const {}), minHeight: 44), child: row)
/// ```
BoxConstraints lacquerConstraints(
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
  // The part's own least yields to a maximumSize under it, as Material's
  // parts cap at theirs.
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

/// [child] in [lacquerConstraints]; untouched by [style], [child] itself.
///
/// ```dart
/// lacquerSized(RawStyleOf([style], const {}), chart)
/// ```
Widget lacquerSized(RawStyleOf style, Widget child) =>
    style.fixedSize == null &&
        style.minimumSize == null &&
        style.maximumSize == null
    ? child
    : ConstrainedBox(constraints: lacquerConstraints(style), child: child);

/// A drawn surface's size ([own], a checkbox's plate, a switch's track) as
/// [style] gives it: its `fixedSize` in each direction it gives, then at
/// least its `minimumSize` and at most its `maximumSize`.
///
/// ```dart
/// lacquerSizeOf(RawStyleOf([style], const {}), const Size.square(22))
/// ```
Size lacquerSizeOf(RawStyleOf style, Size own) {
  final fixed = style.fixedSize;
  final least = style.minimumSize;
  final most = style.maximumSize;
  double side(double own, double? f, double? lo, double? hi) {
    var v = f != null && f.isFinite ? f : own;
    if (lo != null) v = math.max(v, lo);
    if (hi != null) v = math.min(v, hi);
    return v;
  }

  return Size(
    side(own.width, fixed?.width, least?.width, most?.width),
    side(own.height, fixed?.height, least?.height, most?.height),
  );
}

/// The surface [by] inside [outline] round [rect], concentric with it: a
/// round corner's radius less [by] (never below 0), a stadium still a
/// stadium. The border of a part drawn with [outline] is as wide round a
/// corner as along a side.
///
/// ```dart
/// lacquerInside(const StadiumBorder(), const Rect.fromLTWH(0, 0, 50, 28), 1.5)
/// ```
Path lacquerInside(
  ShapeBorder outline,
  Rect rect,
  double by, {
  TextDirection? textDirection,
}) {
  if (RawCornerBorder.maybeFrom(outline) case final round?) {
    return round
        .inset(EdgeInsets.all(by))
        .getOuterPath(rect.deflate(by), textDirection: textDirection);
  }
  if (outline is OutlinedBorder) {
    return outline
        .copyWith(side: BorderSide(width: by))
        .getInnerPath(rect, textDirection: textDirection);
  }
  return outline.getOuterPath(rect.deflate(by), textDirection: textDirection);
}

/// The shadows a part casts: its style's `shadows` as given, else [own]
/// with their reach (offset, blur and spread) scaled by the style's
/// `depth`: 1 the design, 0 none.
///
/// ```dart
/// lacquerShadows(RawStyleOf([style], const {}), const [BoxShadow(blurRadius: 18)])
/// ```
List<BoxShadow> lacquerShadows(RawStyleOf style, List<BoxShadow> own) {
  if (style.shadows case final given?) return given;
  final d = style.depth;
  if (d == null || d == 1) return own;
  if (d <= 0) return const [];
  return [for (final s in own) s.scale(d)];
}

/// [child], a control's surface, kept at least the minimum touch target to a finger
/// when [style] sizes it (its `fixedSize` or `maximumSize`): the typeface
/// draws as small as given, its target never under the minimum. Untouched by
/// [style], [child] itself.
///
/// ```dart
/// lacquerTarget(RawStyleOf([style], states), row)
/// ```
Widget lacquerTarget(RawStyleOf style, Widget child) =>
    style.fixedSize == null && style.maximumSize == null
    ? child
    : RawTapTargetPadding(child: child);

/// Where a part stands inside another's outline: a row in a group, a toggle
/// in its frame. The frame draws the outline, so a part inside draws none
/// of its kind's own (its theme style's `shape`, `borderRadius`, `corners`
/// and `side`); only an outline on the part's own `style` stands apart. A
/// fill at the frame's edge is clipped inside its border, so its corners run
/// concentric: the frame's radius less the border, never below 0.
///
/// Read it with [maybeOf] or [of]. An app's own container that draws its rows'
/// outline wraps them in one, and the rows inside draw none of their own, as
/// in a [LacquerListGroup]:
///
/// ```dart
/// LacquerNest(child: LacquerListTile(title: const Text('Ink'), onTap: () {}))
/// ```
///
/// A part chooses whether to leave its outline to the frame ([LacquerMerge],
/// [LacquerMergeScope], [LacquerThemeData.merges]).
class LacquerNest extends InheritedWidget {
  /// [child] inside a frame's outline.
  const LacquerNest({super.key, required super.child});

  /// The frame's outline round [context], or null outside one.
  static LacquerNest? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LacquerNest>();

  /// Whether [context] stands inside a frame's outline.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LacquerNest>() != null;

  @override
  bool updateShouldNotify(LacquerNest oldWidget) => false;
}

/// The style a part inside a [LacquerNest] draws its outline from: its own
/// style ([own]) alone there, else [layered] (its style over its theme's).
///
/// ```dart
/// lacquerOutlineStyle(context, layered, RawStyleOf([style], states))
/// ```
RawStyleOf lacquerOutlineStyle(
  BuildContext context,
  RawStyleOf layered,
  RawStyleOf own,
) => LacquerNest.of(context) ? own : layered;

/// Clips to [outline]'s surface [by] inside it, concentric with it
/// ([lacquerInside]): what stands inside a border [by] wide keeps clear of it.
class LacquerInsideClipper extends CustomClipper<Path> {
  /// Inside [outline] by [by].
  const LacquerInsideClipper(this.outline, this.by, this.direction);

  /// The frame's outline.
  final ShapeBorder outline;

  /// How far in: the border's width.
  final double by;

  /// The reading direction, for an outline given start and end.
  final TextDirection direction;

  @override
  Path getClip(Size size) =>
      lacquerInside(outline, Offset.zero & size, by, textDirection: direction);

  @override
  bool shouldReclip(LacquerInsideClipper oldClipper) =>
      oldClipper.outline != outline ||
      oldClipper.by != by ||
      oldClipper.direction != direction;
}
