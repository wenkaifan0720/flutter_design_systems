/// How Civic's parts take an app's size, outline, edge, space, words and
/// glyph slots, as Material's do: the part's `style:`, then its theme
/// style, then Civic's own. With none given each helper hands back the part
/// as Civic draws it.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';
import 'corners.dart';
import 'paint.dart';

/// The app's edge when the control signals an error or a disabled state.
/// Explicit state text colour wins. A plain edge keeps its width and takes Civic's
/// danger text colour or the app colour faded toward the page like Civic's quiet rule.
BorderSide? civicSignalSide(CivicThemeData t, RawStyleOf so) {
  const signals = {WidgetState.error, WidgetState.disabled};
  if (!so.states.any(signals.contains)) return null;
  final side = so.side, edge = so.sideColor;
  if (side == null && edge == null) return null;
  final rest = so.at(so.states.difference(signals));
  final rim = side ?? BorderSide(width: civicFieldEdge(t));
  if (side != null && side.color != rest.side?.color) return side;
  if (edge != null && edge != rest.sideColor) return rim.copyWith(color: edge);
  if (so.states.contains(WidgetState.error)) {
    return rim.copyWith(color: t.danger);
  }
  final app = side?.color ?? edge!;
  final color = Color.lerp(
    t.background,
    app.withValues(alpha: 1),
    t.isDark ? .24 : .30,
  )!;
  return rim.copyWith(color: color.withValues(alpha: app.a));
}

/// Whether [so] asks for a size: a `fixedSize`, a `minimumSize` or a
/// `maximumSize`.
bool civicAsksSize(RawStyleOf so) =>
    so.fixedSize != null || so.minimumSize != null || so.maximumSize != null;

/// The box [so]'s size slots ask of a body whose own least size is [own]:
/// its `minimumSize` in place of [own], at most its `maximumSize`, and its
/// `fixedSize` on each finite side within those. A fixed size wins over
/// [own], as an app's size is drawn as given.
BoxConstraints civicAskedBox(RawStyleOf so, {Size own = Size.zero}) {
  final fixed = so.fixedSize;
  final least = so.minimumSize ?? (fixed == null ? own : Size.zero);
  final most = so.maximumSize ?? Size.infinite;
  var minWidth = least.width, minHeight = least.height;
  var maxWidth = math.max(minWidth, most.width);
  var maxHeight = math.max(minHeight, most.height);
  if (fixed != null && fixed.width.isFinite) {
    minWidth = maxWidth = fixed.width.clamp(minWidth, maxWidth);
  }
  if (fixed != null && fixed.height.isFinite) {
    minHeight = maxHeight = fixed.height.clamp(minHeight, maxHeight);
  }
  return BoxConstraints(
    minWidth: minWidth,
    minHeight: minHeight,
    maxWidth: maxWidth,
    maxHeight: maxHeight,
  );
}

/// A body's size: [own] (Civic's) unless [so] asks for one, then its
/// `fixedSize` within its `minimumSize` and `maximumSize`.
Size civicAskedSize(RawStyleOf so, Size own) {
  if (!civicAsksSize(so)) return own;
  return civicAskedBox(so, own: own).constrain(so.fixedSize ?? own);
}

/// [child] in the box [so]'s size slots ask; [child] as it is when none is
/// given.
Widget civicSized(RawStyleOf so, Widget child) => civicAsksSize(so)
    ? ConstrainedBox(constraints: civicAskedBox(so), child: child)
    : child;

/// Whether [so] gives an outline: a `shape`, a `borderRadius` or `corners`.
bool civicGivesOutline(RawStyleOf so) =>
    so.shape != null || so.borderRadius != null || so.corners != null;

/// [child] in the outline [so] gives over Civic's [step] (or the part's
/// [own] outline, a circle say): clipped to it, its `side` stroked round it
/// and its `shadows` cast under it. With no outline, side or shadows given,
/// [child] as Civic draws it.
Widget civicOutlined(
  BuildContext context,
  RawStyleOf so,
  Widget child, {
  RawCorner step = RawCorner.none,
  OutlinedBorder? own,
  Color? fill,
}) {
  final side = civicSignalSide(context.civicTheme, so) ?? so.side;
  final shadows = so.shadows;
  final outline = civicGivesOutline(so);
  if (!outline && side == null && (shadows == null || shadows.isEmpty)) {
    return child;
  }
  final shape = outline || own == null
      ? civicShape(context.civicTheme, so, step)
      : own;
  final direction = Directionality.of(context);
  Widget out = child;
  if (outline || own != null) {
    out = ClipPath(
      clipper: ShapeBorderClipper(shape: shape, textDirection: direction),
      child: out,
    );
  }
  if (fill != null) {
    out = DecoratedBox(
      decoration: ShapeDecoration(color: fill, shape: shape),
      child: out,
    );
  }
  if (side != null) {
    out = DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: ShapeDecoration(shape: shape.copyWith(side: side)),
      child: out,
    );
  }
  return civicCast(shadows, shape, out);
}

/// [outer]'s outline drawn [by] inside it, concentric: each corner's
/// radius less [by] (never under 0), a stadium and a circle as they are. An
/// inner line (a knob in its track, a well inside a frame) takes it, so it
/// follows an app's outline.
OutlinedBorder civicInset(
  OutlinedBorder outer,
  double by,
  TextDirection direction,
) {
  BorderRadius less(BorderRadiusGeometry r) {
    final c = r.resolve(direction);
    Radius cut(Radius x) =>
        Radius.elliptical(math.max(0, x.x - by), math.max(0, x.y - by));
    return BorderRadius.only(
      topLeft: cut(c.topLeft),
      topRight: cut(c.topRight),
      bottomLeft: cut(c.bottomLeft),
      bottomRight: cut(c.bottomRight),
    );
  }

  final bare = outer.copyWith(side: BorderSide.none);
  return switch (bare) {
    RoundedRectangleBorder(:final borderRadius) => RoundedRectangleBorder(
      borderRadius: less(borderRadius),
    ),
    BeveledRectangleBorder(:final borderRadius) => BeveledRectangleBorder(
      borderRadius: less(borderRadius),
    ),
    ContinuousRectangleBorder(:final borderRadius) => ContinuousRectangleBorder(
      borderRadius: less(borderRadius),
    ),
    RoundedSuperellipseBorder(:final borderRadius) => RoundedSuperellipseBorder(
      borderRadius: less(borderRadius),
    ),
    RawCornerBorder(full: false, :final borderRadius) => bare.copyWith(
      borderRadius: less(borderRadius),
    ),
    _ => bare,
  };
}

/// The outline of a part nested in a frame that clips it (a row in a group,
/// a segment in its band): its own style's ([own], the part's `style:`),
/// never its theme slot's, so its corners stay the frame's, concentric;
/// null when [own] gives none.
OutlinedBorder? civicNestedOutline(
  CivicThemeData t,
  CivicStyle? own,
  Set<WidgetState> states, {
  RawCorner step = RawCorner.none,
}) {
  final so = RawStyleOf([own], states);
  return civicGivesOutline(so) ? civicShape(t, so, step) : null;
}

/// The outline [so] gives over Civic's square, its side not stroked; null
/// when it gives none.
OutlinedBorder? civicGivenOutlineOnly(CivicThemeData t, RawStyleOf so) =>
    civicGivesOutline(so) ? civicShape(t, so, RawCorner.none) : null;

/// [child] clipped [inset] inside [frame], concentric with it: each corner's
/// radius [frame]'s less [inset], never under 0 ([civicInset]). The rows of
/// a menu take it, so an app's corners on the menu round its rows' surfaces.
Widget civicClipInside(
  BuildContext context,
  OutlinedBorder frame,
  double inset,
  Widget child,
) {
  final direction = Directionality.of(context);
  return ClipPath(
    clipper: ShapeBorderClipper(
      shape: civicInset(frame, inset, direction),
      textDirection: direction,
    ),
    child: child,
  );
}

/// A control's height in [so] (a field's, a select's): its finite
/// `fixedSize` height, else its `minimumSize` height, else [t]'s
/// [CivicThemeData.controlHeight]; at most its `maximumSize` height. The
/// height at the theme's own text size: [civicGrownControlHeightOf] also
/// grows it with the reader's text.
double civicControlHeightOf(CivicThemeData t, RawStyleOf so) {
  final fixed = so.fixedSize?.height;
  final asked = fixed != null && fixed.isFinite
      ? fixed
      : so.minimumSize?.height ?? t.controlHeight;
  final most = so.maximumSize?.height;
  return most != null && most.isFinite ? math.min(asked, most) : asked;
}

/// A control's height in [so] (a field's, a select's): its finite
/// `fixedSize` height, else its `minimumSize` height, else the theme's
/// [CivicThemeData.controlHeight], the last two taller as the body line grows
/// with the reader's text; at most its `maximumSize` height.
double civicGrownControlHeightOf(BuildContext context, RawStyleOf so) {
  final fixed = so.fixedSize?.height;
  final asked = fixed != null && fixed.isFinite
      ? fixed
      : RawControlBox.grownHeight(
          context,
          so.minimumSize?.height ?? context.civicTheme.controlHeight,
          context.civicText.body,
        );
  final most = so.maximumSize?.height;
  return most != null && most.isFinite ? math.min(asked, most) : asked;
}

/// A field's edge width in [so]: its `side`'s, else [t]'s ([civicFieldEdge]).
double civicFieldEdgeOf(CivicThemeData t, RawStyleOf so) =>
    so.side?.width ?? civicFieldEdge(t);

/// A field's edge colour at rest in [so]: its `side`'s, else [t]'s
/// ([civicFieldEdgeColor]).
Color civicFieldEdgeColorOf(CivicThemeData t, RawStyleOf so) =>
    so.side?.color ?? civicFieldEdgeColor(t);

/// [child] in the widths [so]'s size slots ask (a `fixedSize`, `minimumSize`
/// or `maximumSize` width); [child] as it is when none is given.
Widget civicWidthOf(RawStyleOf so, Widget child) {
  final fixed = so.fixedSize?.width;
  final least = so.minimumSize?.width;
  final most = so.maximumSize?.width;
  if ((fixed == null || !fixed.isFinite) && least == null && most == null) {
    return child;
  }
  final minWidth = least ?? 0.0;
  final maxWidth = math.max(minWidth, most ?? double.infinity);
  final box = fixed != null && fixed.isFinite
      ? BoxConstraints.tightFor(width: fixed.clamp(minWidth, maxWidth))
      : BoxConstraints(minWidth: minWidth, maxWidth: maxWidth);
  return ConstrainedBox(constraints: box, child: child);
}

/// The outline [so] gives over Civic's [step], its `side` stroked; null
/// when it gives neither an outline nor a side (the part keeps Civic's
/// square surface).
OutlinedBorder? civicGivenOutline(
  CivicThemeData t,
  RawStyleOf so, {
  RawCorner step = RawCorner.none,
}) => civicGivesOutline(so) || so.side != null
    ? civicShape(t, so, step, side: so.side ?? BorderSide.none)
    : null;

/// [child] on [fill] in [outline]; Civic's square fill when [outline] is
/// null.
Widget civicFilled(Color fill, OutlinedBorder? outline, Widget child) =>
    outline == null
    ? ColoredBox(color: fill, child: child)
    : DecoratedBox(
        decoration: ShapeDecoration(color: fill, shape: outline),
        child: child,
      );

/// [child] with [so]'s `iconSize` over its glyphs; [child] as it is when
/// none is given.
Widget civicIconSized(RawStyleOf so, Widget child) => switch (so.iconSize) {
  final size? => IconTheme.merge(
    data: IconThemeData(size: size),
    child: child,
  ),
  null => child,
};

/// [child] with [so]'s `textStyle` over its text; [child] as it is when
/// none is given.
Widget civicTextStyled(RawStyleOf so, Widget child) => switch (so.textStyle) {
  final style? => DefaultTextStyle.merge(style: style, child: child),
  null => child,
};

/// [child] in [so]'s `padding` when it gives one; [child] as it is
/// otherwise.
Widget civicPadded(BuildContext context, RawStyleOf so, Widget child) =>
    switch (so.padding(Directionality.of(context))) {
      final room? => Padding(padding: room, child: child),
      null => child,
    };

/// A glyph's size: [so]'s `iconSize`, else Civic's [own].
double civicIconSize(RawStyleOf so, double own) => so.iconSize ?? own;

/// The least target an app's [RawStyleOf.tapTargetSize] asks, never under
/// the platform's minimum tap target where the part stands: it can raise the base,
/// not lower it. Null when the style asks none, so the target keeps the
/// minimum.
Size? civicTapTarget(BuildContext context, RawStyleOf so) {
  final asked = so.tapTargetSize;
  if (asked == null) return null;
  final floor = RawTapTargets.of(context).sizeOn();
  return Size(
    math.max(asked.width, floor.width),
    math.max(asked.height, floor.height),
  );
}
