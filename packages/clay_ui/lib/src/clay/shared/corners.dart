/// A radius between Clay's corner steps, the radius a part draws, and the
/// corner of the slab a row stands on.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../merge.dart';
import '../surface.dart';
import '../theme.dart';

/// Scales a corner that sits between Clay's steps with the theme's control
/// step. [radius] is the corner at Clay's own control step (16); the result
/// keeps its proportion as an app's theme makes the steps rounder or
/// squarer: a link's focus well, a key cap, a table's rows and cells.
double clayCornerBetween(ClayThemeData theme, double radius) =>
    radius * theme.shapeScheme.corners.medium / 16;

/// The corner radius a part draws whose own corners are the step [base] (or
/// [own], a radius between the steps): a style's `shape` as given, as
/// Material's `ButtonStyle.shape` is; else a style's `borderRadius` when
/// it is one radius all round; else a style's `corners` when they
/// are one step on every corner (a surface takes one radius, so corners that
/// differ leave the part its own); else its own. A step is the theme's, so
/// it follows a rounder or a squarer scheme and its lerps.
double clayCornerRadius(
  ClayThemeData theme,
  RawStyleOf layered,
  RawCorner base, {
  double? own,
}) {
  final scale = theme.shapeScheme.corners;
  final mine = own ?? scale.radius(base);
  final shape = layered.shape;
  if (shape != null) return clayRadiusOf(shape, mine);
  final given = layered.borderRadius;
  if (given != null) return clayOneRadius(given) ?? mine;
  final corners = layered.corners;
  if (corners == null) return mine;
  final steps = {
    corners.topStart,
    corners.topEnd,
    corners.bottomStart,
    corners.bottomEnd,
  };
  if (steps.length != 1) return mine;
  final step = steps.single;
  return step == null || step == base ? mine : scale.radius(step);
}

/// The outline a part draws whose own corners are the step [base] (or
/// [own]), when one radius can't draw it: a style's `shape` that is not a
/// stadium or one continuous corner (a circular corner, a bevel, corners
/// that differ) as given; a style's `borderRadius` or `corners` that
/// differ corner to corner as a continuous corner of each radius or step. Null: Clay's own corner of
/// [clayCornerRadius].
OutlinedBorder? clayCornerShape(
  ClayThemeData theme,
  RawStyleOf layered,
  RawCorner base, {
  double? own,
}) {
  final shape = layered.shape;
  if (shape != null) return clayOwnCorner(shape) ? null : shape;
  final given = layered.borderRadius;
  if (given != null) {
    return clayOneRadius(given) == null
        ? RoundedSuperellipseBorder(borderRadius: given)
        : null;
  }
  final corners = layered.corners;
  if (corners == null) return null;
  final steps = {
    corners.topStart,
    corners.topEnd,
    corners.bottomStart,
    corners.bottomEnd,
  };
  if (steps.length == 1) return null;
  final scale = theme.shapeScheme.corners;
  final mine = own ?? scale.radius(base);
  Radius r(RawCorner? step) =>
      Radius.circular(step == null ? mine : scale.radius(step));
  return RoundedSuperellipseBorder(
    borderRadius: BorderRadiusDirectional.only(
      topStart: r(corners.topStart),
      topEnd: r(corners.topEnd),
      bottomStart: r(corners.bottomStart),
      bottomEnd: r(corners.bottomEnd),
    ),
  );
}

/// The one radius [radius] gives every corner, round both ways; null when
/// its corners differ.
double? clayOneRadius(BorderRadiusGeometry radius) {
  final r = radius.resolve(TextDirection.ltr);
  final one =
      r.topLeft.x == r.topLeft.y &&
      r.topLeft == r.topRight &&
      r.topLeft == r.bottomLeft &&
      r.topLeft == r.bottomRight;
  return one ? r.topLeft.x : null;
}

/// Whether Clay's own corner draws [shape]: a stadium, or a rounded
/// superellipse with one round corner all four ways (Clay's own outline).
/// Any other outline is drawn as given.
bool clayOwnCorner(OutlinedBorder shape) => switch (shape) {
  StadiumBorder() => true,
  RoundedSuperellipseBorder(:final borderRadius) => () {
    final r = borderRadius.resolve(TextDirection.ltr);
    return r.topLeft.x == r.topLeft.y &&
        r.topLeft == r.topRight &&
        r.topLeft == r.bottomLeft &&
        r.topLeft == r.bottomRight;
  }(),
  _ => false,
};

/// The line round a part: its style's `side`, else its style's shape's
/// own side when it has one; null leaves the theme's ([ClayThemeData.edge]).
BorderSide? claySideOf(RawStyleOf layered) {
  final side = layered.side;
  if (side != null) return side;
  final own = layered.shape?.side;
  return own == null || own.style == BorderStyle.none ? null : own;
}

/// The outline an app supplied for an error or disabled state.
BorderSide? claySignalSide(
  RawStyleOf style,
  ClayThemeData theme, {
  Color? background,
}) {
  final error = style.states.contains(WidgetState.error);
  final disabled = style.states.contains(WidgetState.disabled);
  if (!error && !disabled) return null;
  final side = claySideOf(style);
  final edge = style.sideColor;
  final global = theme.edge.style == BorderStyle.none ? null : theme.edge;
  if (side == null && edge == null && global == null) return null;
  final stroke = side ?? global ?? BorderSide(width: error ? 2 : 1);
  final rest = style.at(
    style.states.difference(const {WidgetState.error, WidgetState.disabled}),
  );
  if (side != null && side.color != claySideOf(rest)?.color) return side;
  if (edge != null && edge != rest.sideColor) {
    return stroke.copyWith(color: edge);
  }
  final ordinary = side?.color ?? edge ?? stroke.color;
  // A disabled well retains forty percent of its relief.
  if (error) return stroke.copyWith(color: theme.colors.danger);
  // A saturated slab uses the page ground for the mix, so its fill cannot
  // make the disabled action stronger than an enabled neighbour.
  final faint = background == null
      ? ordinary.withValues(alpha: ordinary.a * .4)
      : Color.lerp(
          background,
          ordinary.withValues(alpha: 1),
          .4,
        )!.withValues(alpha: ordinary.a);
  return stroke.copyWith(color: faint);
}

/// The signal on a nested key follows the key's own outline.
ClaySurfaceDecoration claySignalDecoration(
  ClaySurfaceDecoration decoration,
  ClayThemeData theme,
  RawStyleOf style, {
  Color? background,
}) {
  final side = claySignalSide(style, theme, background: background);
  return side == null ? decoration : decoration.copyWith(side: side);
}

/// [decoration] with the corners, the outline, the line, the depth and the
/// shadows a part's style gives it ([clayCornerRadius] from the surface's own
/// radius, or [own], [clayCornerShape], [claySideOf], [clayAtDepth], and
/// its `shadows` in place of the clay's own).
ClaySurfaceDecoration clayStyledDecoration(
  ClaySurfaceDecoration decoration,
  ClayThemeData theme,
  RawStyleOf layered,
  RawCorner base, {
  double? own,
}) {
  final mine = own ?? decoration.radius;
  final outlined =
      layered.shape != null ||
      layered.borderRadius != null ||
      layered.corners != null;
  final radius = outlined
      ? clayCornerRadius(theme, layered, base, own: mine)
      : decoration.radius;
  final shape = clayCornerShape(theme, layered, base, own: mine);
  final signal = claySignalSide(layered, theme);
  final side = signal ?? claySideOf(layered);
  final depth = layered.depth;
  final shadows = layered.shadows;
  if (shape == null &&
      side == null &&
      depth == null &&
      shadows == null &&
      radius == decoration.radius) {
    return decoration;
  }
  final styled = decoration.copyWith(
    radius: radius,
    shape: shape,
    side: side,
    // An app's error side stands for the error's band; focused, the band
    // is the focus's and stays.
    focusColor:
        signal != null &&
            layered.states.contains(WidgetState.error) &&
            !layered.states.contains(WidgetState.focused)
        ? const Color(0x00000000)
        : null,
    shadows: shadows,
  );
  return depth == null ? styled : clayAtDepth(styled, depth);
}

/// [decoration] standing [depth] times as far from the background as Clay draws it,
/// its light, shade and shadow as much stronger or fainter: 0 lies flat on
/// the background with none, 1 is as drawn, 2 stands twice as high; below 0 it
/// is pressed into the background, a well.
///
/// ```dart
/// clayAtDepth(ClaySurfaceDecoration.raised(ClayTheme.of(context).colors), 0.5)
/// ```
ClaySurfaceDecoration clayAtDepth(
  ClaySurfaceDecoration decoration,
  double depth,
) {
  final k = depth.abs();
  return decoration.copyWith(
    elevation: decoration.elevation * depth,
    lightOpacity: decoration.lightOpacity * k,
    shadeOpacity: decoration.shadeOpacity * k,
    shadowOpacity: decoration.shadowOpacity * k,
  );
}

/// The cursor a part's style layers ask for, state by state: null when no
/// layer sets one, so the part keeps its own (a hand over what presses).
MouseCursor? clayCursor(List<RawStyle?> layers) {
  if (layers.every((s) => s?.mouseCursor == null)) return null;
  return WidgetStateMouseCursor.resolveWith(
    (states) =>
        RawStyleOf(layers, states).mouseCursor ??
        (states.contains(WidgetState.disabled)
            ? MouseCursor.defer
            : SystemMouseCursors.click),
  );
}

/// A part's box from its style: at least [minimum] (the part's own minimum,
/// or the style's `minimumSize`), at most the style's `maximumSize`, and
/// its `fixedSize` on each axis that size gives, held within the style's own
/// `minimumSize` and `maximumSize` (the part's minimum gives way to it, so a
/// key may draw under a finger's size while its target stays 40).
BoxConstraints clayBox(RawStyleOf layered, Size minimum) {
  final most = layered.maximumSize ?? Size.infinite;
  var box = BoxConstraints(
    minWidth: minimum.width,
    minHeight: minimum.height,
    maxWidth: math.max(minimum.width, most.width),
    maxHeight: math.max(minimum.height, most.height),
  );
  final fixed = layered.fixedSize;
  if (fixed != null) {
    final least = layered.minimumSize ?? Size.zero;
    final size = BoxConstraints(
      minWidth: least.width,
      minHeight: least.height,
      maxWidth: math.max(least.width, most.width),
      maxHeight: math.max(least.height, most.height),
    ).constrain(fixed);
    if (fixed.width.isFinite) {
      box = box.copyWith(minWidth: size.width, maxWidth: size.width);
    }
    if (fixed.height.isFinite) {
      box = box.copyWith(minHeight: size.height, maxHeight: size.height);
    }
  }
  return box;
}

/// Whether [layered] gives a part an outline of its own (`shape`,
/// `borderRadius` or `corners`): where Clay's own nested wells keep a
/// corner of the scale, under such an outline they keep to the frame's
/// (family rule 8).
bool clayOutlines(RawStyleOf layered) =>
    layered.shape != null ||
    layered.borderRadius != null ||
    layered.corners != null;

/// [decoration] nested [inset] inside [outer] (family rule 8): its corners are
/// the outer's less the inset, never below 0, and an outline a style gives
/// [outer] is cut in by as much. An outline [decoration] has of its own stays.
ClaySurfaceDecoration clayNestedIn(
  ClaySurfaceDecoration decoration,
  ClaySurfaceDecoration outer,
  EdgeInsets inset,
) {
  final least = math.min(
    math.min(inset.left, inset.right),
    math.min(inset.top, inset.bottom),
  );
  final shape = outer.shape;
  return decoration.copyWith(
    radius: math.max(0.0, outer.radius - least),
    shape:
        decoration.shape ??
        (shape == null
            ? null
            : RawCornerBorder.maybeFrom(shape)?.inset(inset) ?? shape),
  );
}

/// [decoration] at the depth and with the shadows a part's style gives it, its
/// outline left as it is: a fill nested in a styled group (family rule 8).
ClaySurfaceDecoration clayReliefOf(
  ClaySurfaceDecoration decoration,
  RawStyleOf layered,
) {
  final depth = layered.depth;
  final shadows = layered.shadows;
  final shadowed = shadows == null
      ? decoration
      : decoration.copyWith(shadows: shadows);
  return depth == null ? shadowed : clayAtDepth(shadowed, depth);
}

/// How tall a control [height] tall stands at the reader's text size: every
/// control grows by the body line, so a field, a select and a button side by
/// side stay one height and large text stays clear of their edges.
double clayGrownHeight(BuildContext context, double height) =>
    RawControlBox.grownHeight(
      context,
      height,
      ClayTheme.of(context).textTheme.body,
    );

/// [child] in its tap target: the base for what reaches it (40 for a
/// finger, 24 for a pointer), raised to [layered]'s `tapTargetSize` where
/// that is larger. A style never takes it under the base.
Widget clayTapTarget(
  BuildContext context,
  RawStyleOf? layered, {
  AlignmentGeometry alignment = AlignmentDirectional.center,
  required Widget child,
}) {
  final asked = layered?.tapTargetSize;
  if (asked == null) {
    return RawTapTargetPadding(alignment: alignment, child: child);
  }
  final floor = RawTapTargets.of(context).sizeOn();
  return RawTapTargetPadding(
    minSize: Size(
      math.max(asked.width, floor.width),
      math.max(asked.height, floor.height),
    ),
    alignment: alignment,
    child: child,
  );
}

/// The sizes a part's style layers give it, as Material's buttons read
/// `minimumSize`, `maximumSize` and `fixedSize`.
extension ClayStyleSizes on RawStyleOf {
  /// A part's [base] size as these layers set it, as Material's buttons do:
  /// `fixedSize` (a side it leaves infinite keeps [base]'s), held within
  /// `minimumSize` and `maximumSize`. [base] itself when none is set.
  Size sizeOf(Size base) {
    final min = minimumSize;
    final max = maximumSize;
    final fixed = fixedSize;
    if (min == null && max == null && fixed == null) return base;
    double side(double base, double? fixed, double? min, double? max) {
      final v = fixed != null && fixed.isFinite ? fixed : base;
      final hi = max ?? double.infinity;
      final lo = math.min(min ?? 0, hi);
      return v.clamp(lo, hi);
    }

    return Size(
      side(base.width, fixed?.width, min?.width, max?.width),
      side(base.height, fixed?.height, min?.height, max?.height),
    );
  }

  /// A square part's [base] side as these layers set it: the shorter finite
  /// side of `fixedSize` (`Size.fromHeight(28)` gives 28), held within the
  /// longer side of `minimumSize` and the shorter of `maximumSize`.
  double squareOf(double base) {
    final min = minimumSize;
    final max = maximumSize;
    final fixed = fixedSize;
    if (min == null && max == null && fixed == null) return base;
    final asked = fixed == null
        ? double.infinity
        : math.min(
            fixed.width.isFinite ? fixed.width : double.infinity,
            fixed.height.isFinite ? fixed.height : double.infinity,
          );
    final hi = max == null ? double.infinity : max.shortestSide;
    final lo = math.min(min == null ? 0.0 : min.longestSide, hi);
    return (asked.isFinite ? asked : base).clamp(lo, hi);
  }

  /// A part's [base] constraints as these layers set them, as Material's
  /// buttons do: `minimumSize` and `maximumSize` replace the least and
  /// the most, and `fixedSize` fixes each side it gives as finite, held
  /// within the style's own `minimumSize` and `maximumSize` (the part's
  /// own least gives way to it). [base] itself when none is set.
  BoxConstraints boxOf(BoxConstraints base) {
    final min = minimumSize;
    final max = maximumSize;
    final fixed = fixedSize;
    if (min == null && max == null && fixed == null) return base;
    var box = BoxConstraints(
      minWidth: min?.width ?? base.minWidth,
      minHeight: min?.height ?? base.minHeight,
      maxWidth: max?.width ?? base.maxWidth,
      maxHeight: max?.height ?? base.maxHeight,
    ).normalize();
    if (fixed != null) {
      double held(double asked, double? lo, double? hi) {
        final least = lo ?? 0.0;
        return asked.clamp(least, math.max(least, hi ?? double.infinity));
      }

      if (fixed.width.isFinite) {
        final w = held(fixed.width, min?.width, max?.width);
        box = box.copyWith(minWidth: w, maxWidth: w);
      }
      if (fixed.height.isFinite) {
        final h = held(fixed.height, min?.height, max?.height);
        box = box.copyWith(minHeight: h, maxHeight: h);
      }
    }
    return box;
  }

  /// The constraints these layers' sizes give a part that has no size of
  /// its own (a badge, a plate round its content); null when none is set.
  BoxConstraints? get sizeConstraints =>
      minimumSize == null && maximumSize == null && fixedSize == null
      ? null
      : boxOf(const BoxConstraints());

  /// [child] held to these layers' sizes ([sizeConstraints]); [child]
  /// itself when none is set.
  Widget constrain(Widget child) => switch (sizeConstraints) {
    null => child,
    final box => ConstrainedBox(constraints: box, child: child),
  };
}

/// The slab a row stands on (a [ClayGroup]'s) and its corner, so what a row
/// draws inside it (its plate, an open swipe row's actions) keeps concentric
/// with it whatever corners the group's style gives it.
///
/// Read it with [maybeOf]: null off a slab. An app's own container publishes
/// itself with one round its content, so the rows inside keep to its corners
/// as they do on a [ClayGroup]'s slab:
///
/// ```dart
/// ClaySlabCorner(
///   radius: 28,
///   child: Column(children: [ClayListTile(title: Text('Wi-Fi'), onTap: () {})]),
/// )
/// ```
///
/// A part chooses whether to keep to it ([ClayMerge], [ClayMergeScope],
/// [ClayThemeData.merges]).
class ClaySlabCorner extends InheritedWidget {
  /// Gives [child] the slab's corner [radius], and its [shape] when a style
  /// gives the slab one.
  const ClaySlabCorner({
    super.key,
    required this.radius,
    this.shape,
    required super.child,
  });

  /// The slab's corner radius.
  final double radius;

  /// The slab's outline, when a style gives it one; null: Clay's own corner
  /// of [radius].
  final OutlinedBorder? shape;

  /// The slab round [context], or null off a slab.
  ///
  /// ```dart
  /// final corner = ClaySlabCorner.maybeOf(context)?.radius;
  /// ```
  static ClaySlabCorner? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ClaySlabCorner>();

  /// The corner of the slab round [context], or null off a slab.
  static double? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ClaySlabCorner>()?.radius;

  /// The outline of the slab round [context], or null off a slab or when it
  /// is Clay's own.
  static OutlinedBorder? shapeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ClaySlabCorner>()?.shape;

  @override
  bool updateShouldNotify(ClaySlabCorner old) =>
      old.radius != radius || old.shape != shape;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('radius', radius))
      ..add(
        DiagnosticsProperty<OutlinedBorder>('shape', shape, defaultValue: null),
      );
  }
}

/// The slab round [context] that a part of [kind] keeps to ([ClaySlabCorner]):
/// null off a slab, or when the part stands separate from it ([ClayMerge]).
ClaySlabCorner? claySlabFor(BuildContext context, Type kind) =>
    ClayMerge.resolve(context, kind: kind) == ClayMerge.separate
    ? null
    : ClaySlabCorner.maybeOf(context);
