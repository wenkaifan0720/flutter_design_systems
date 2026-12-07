import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../shapes.dart';
import '../theme.dart';

/// The states a part resolves its style for.
Set<WidgetState> minimalStates({
  bool enabled = true,
  bool pressed = false,
  bool hovered = false,
  bool focused = false,
  bool selected = false,
  bool error = false,
}) => <WidgetState>{
  if (!enabled) WidgetState.disabled,
  if (pressed) WidgetState.pressed,
  if (hovered) WidgetState.hovered,
  if (focused) WidgetState.focused,
  if (selected) WidgetState.selected,
  if (error) WidgetState.error,
};

/// What Minimal's parts read from their layers beyond ui_core's getters.
extension MinimalStyleReading on RawStyleOf {
  /// The first layer's overlay colour in these states.
  Color? get resolvedOverlayColor =>
      RawStyle.first(layers, (s) => s.overlayColor, states);

  /// The same as [resolvedOverlayColor].
  @Deprecated(
    'Use resolvedOverlayColor. This was deprecated in minimal_ui 4.1.0.',
  )
  Color? get wash => resolvedOverlayColor;

  /// The first layer's padding, for [context]'s direction.
  EdgeInsets? paddingIn(BuildContext context) =>
      padding(Directionality.of(context));

  /// Whether a layer names an outline: a `shape`, `borderRadius` or
  /// `corners`.
  bool get shaped => shape != null || borderRadius != null || corners != null;

  /// A layer's outline ([outline] at [corner]) when one is named, else the
  /// part's [own] as it was.
  OutlinedBorder outlineOr(
    MinimalThemeData t,
    RawCorner corner,
    OutlinedBorder own,
  ) => shaped ? outline(t, corner) : own;

  /// The border: a [side] wins; else an [sideColor] (or the part's [own] colour) at
  /// [width]; none when neither says a colour. In the error state a side or
  /// edge the layers give alike with and without the error takes [own], the
  /// part's error colour ([sideIn], [edgeIn]).
  BorderSide borderSide(Color? own, double width) {
    final whole = sideIn(own);
    if (whole != null) return whole;
    final colour = edgeIn ?? own;
    // A width of 0 is no rim (a BorderSide of 0 would paint a hairline).
    return colour == null || width <= 0
        ? BorderSide.none
        : BorderSide(color: colour, width: width);
  }

  /// A layer's [side] in these states. In the error state a side the layers
  /// give alike with and without the error (an app's plain side) keeps its
  /// width and style but takes [own], the part's error colour, as Material's
  /// InputDecorator draws a plain border with no error border; a side given
  /// for the error state itself is drawn as given.
  BorderSide? sideIn(Color? own) {
    final whole = side;
    return whole != null && own != null && _plainInError((l) => l.side)
        ? whole.copyWith(color: own)
        : whole;
  }

  /// A layer's [sideColor] in these states; null in the error state when the
  /// layers give it alike with and without the error, so the part's error
  /// colour shows.
  Color? get edgeIn =>
      sideColor != null && _plainInError((l) => l.sideColor) ? null : sideColor;

  /// Whether these states hold an error and [slot] resolves through the
  /// layers to the same value without it.
  bool _plainInError<T>(WidgetStateProperty<T?>? Function(RawStyle l) slot) {
    if (!states.contains(WidgetState.error)) return false;
    final calm = {...states}..remove(WidgetState.error);
    return RawStyle.first(layers, slot, states) ==
        RawStyle.first(layers, slot, calm);
  }

  /// A one-sided rule (a bar's foot, a rail's end): a layer's [side] as
  /// given, else [own] in a layer's [sideColor] colour, else [own].
  BorderSide rule(BorderSide own) =>
      side ?? (sideColor == null ? own : own.copyWith(color: sideColor));

  /// The text's style: the look's [own], with a layer's text style merged
  /// over it and [colour] last.
  TextStyle text(TextStyle own, Color colour) {
    final layered = textStyle;
    return (layered == null ? own : own.merge(layered)).copyWith(color: colour);
  }

  /// The overlay, the outline and the tap target of every layer as one style,
  /// each state falling through the layers as the part's own slots do: what
  /// its `MinimalPressable` reads. Null when no layer is set.
  RawStyle? get press {
    if (layers.every((l) => l == null)) return null;
    return RawStyle(
      overlayColor: WidgetStateProperty.resolveWith(
        (s) => RawStyle.first(layers, (l) => l.overlayColor, s),
      ),
      shape: WidgetStateProperty.resolveWith(
        (s) => RawStyle.first(layers, (l) => l.shape, s),
      ),
      tapTargetSize: tapTargetSize,
    );
  }

  /// [press] without the outline: the overlay and the tap target of every
  /// layer, for a part whose cells take their outline from a frame (an
  /// action sheet's rows). Null when no layer is set.
  RawStyle? get pressStyle {
    if (layers.every((l) => l == null)) return null;
    return RawStyle(
      overlayColor: WidgetStateProperty.resolveWith(
        (s) => RawStyle.first(layers, (l) => l.overlayColor, s),
      ),
      tapTargetSize: tapTargetSize,
    );
  }

  /// The surface's size: the part's [own], each side a layer's `fixedSize`
  /// gives taking it (an infinite side keeps [own]'s), then held between
  /// `minimumSize` and `maximumSize`. A surface this sizes keeps its tap
  /// target: the press round it grows to the minimum tap target whatever the surface.
  Size boxSize(Size own) {
    final fixed = fixedSize;
    var w = fixed != null && fixed.width.isFinite ? fixed.width : own.width;
    var h = fixed != null && fixed.height.isFinite ? fixed.height : own.height;
    if (maximumSize case final most?) {
      w = math.min(w, most.width);
      h = math.min(h, most.height);
    }
    if (minimumSize case final least?) {
      w = math.max(w, least.width);
      h = math.max(h, least.height);
    }
    return Size(w, h);
  }

  /// [own], the part's constraints on its surface, with the layers' sizes laid
  /// over: `minimumSize` raises the least, `maximumSize` lowers the most,
  /// and each finite side of `fixedSize` holds the surface to it. As given
  /// when no layer names a size.
  BoxConstraints boxConstraints([BoxConstraints? own]) {
    final least = minimumSize, most = maximumSize, fixed = fixedSize;
    final given = own ?? const BoxConstraints();
    if (least == null && most == null && fixed == null) return given;
    var c = given;
    if (least != null) {
      c = c.copyWith(
        minWidth: least.width,
        minHeight: least.height,
        maxWidth: math.max(c.maxWidth, least.width),
        maxHeight: math.max(c.maxHeight, least.height),
      );
    }
    if (most != null) {
      c = c.copyWith(
        maxWidth: most.width,
        maxHeight: most.height,
        minWidth: math.min(c.minWidth, most.width),
        minHeight: math.min(c.minHeight, most.height),
      );
    }
    if (fixed != null) {
      if (fixed.width.isFinite) {
        c = c.copyWith(minWidth: fixed.width, maxWidth: fixed.width);
      }
      if (fixed.height.isFinite) {
        c = c.copyWith(minHeight: fixed.height, maxHeight: fixed.height);
      }
    }
    return c;
  }

  /// [child] held to the widths a layer names (`minimumSize`,
  /// `maximumSize` and `fixedSize` across), for a part whose height is its
  /// own band; [child] itself when no layer names a width.
  Widget sizedAcross(Widget child) {
    final box = boxConstraints();
    final widths = BoxConstraints(
      minWidth: box.minWidth,
      maxWidth: box.maxWidth,
    );
    return widths == const BoxConstraints()
        ? child
        : ConstrainedBox(constraints: widths, child: child);
  }

  /// [child] held to [boxConstraints] over [own]; [child] itself when no layer
  /// names a size and [own] is unbounded.
  Widget sized(Widget child, [BoxConstraints? own]) {
    final box = boxConstraints(own);
    return box == const BoxConstraints()
        ? child
        : ConstrainedBox(constraints: box, child: child);
  }

  /// [rows] under a rule ([own], or a layer's `side` or `edge`; none when
  /// [own] is null) with a layer's `padding` round them: with
  /// [ruleTakesRoom] the rule stands above the rows, as a `Container`'s
  /// border does, else it is painted over the first row's top edge; or,
  /// when a layer names a `fill` or an
  /// outline (`shape`, `borderRadius`, `corners`), framed as one group at
  /// [corner]: the surface, its border (`side` or `edge`) and its lift
  /// (`shadows` or `depth`), the rows clipped to its outline so their
  /// overlays keep inside its corners.
  Widget group(
    BuildContext context,
    MinimalThemeData t,
    Widget rows, {
    required BorderSide? own,
    bool ruleTakesRoom = false,
    RawCorner corner = RawCorner.medium,
  }) {
    final room = paddingIn(context);
    final inner = room == null ? rows : Padding(padding: room, child: rows);
    if (!shaped && backgroundColor == null) {
      if (own == null) return inner;
      final ruled = BoxDecoration(border: Border(top: rule(own)));
      return ruleTakesRoom
          ? Container(decoration: ruled, child: inner)
          : DecoratedBox(decoration: ruled, child: inner);
    }
    final frame = outline(t, corner);
    return DecoratedBox(
      decoration: minimalFrame(
        frame,
        fill: backgroundColor,
        side: borderSide(null, t.hairline),
        shadows: lift(t, null),
      ),
      child: minimalClip(frame, child: inner),
    );
  }

  /// The shadows a part casts: a layer's `shadows` as given; else at a
  /// layer's `depth`, the part's [own] scaled by it (0 casts none; a part
  /// that lies flat, [own] null, takes the theme's small elevation at that
  /// depth); else [own].
  List<BoxShadow>? lift(MinimalThemeData t, List<BoxShadow>? own) {
    if (shadows case final given?) return given;
    final d = depth;
    if (d == null) return own;
    if (d <= 0) return null;
    return [for (final s in own ?? t.shadowSm) s.scale(d)];
  }

  /// The same as [borderSide].
  @Deprecated('Use borderSide. This was deprecated in minimal_ui 4.1.0.')
  BorderSide rim(Color? own, double width) => borderSide(own, width);

  /// The same as [pressStyle].
  @Deprecated('Use pressStyle. This was deprecated in minimal_ui 4.1.0.')
  RawStyle? get pressWash => pressStyle;

  /// The same as [boxSize].
  @Deprecated('Use boxSize. This was deprecated in minimal_ui 4.1.0.')
  Size faceSize(Size own) => boxSize(own);

  /// The same as [boxConstraints].
  @Deprecated('Use boxConstraints. This was deprecated in minimal_ui 4.1.0.')
  BoxConstraints faceBox([BoxConstraints? own]) => boxConstraints(own);
}

/// What Minimal's parts read of their corners.
extension MinimalCornerReading on RawStyleOf {
  /// The outline a part whose own step is [own] draws: a layer's `shape`
  /// as given (it wins); else a layer's `corners`, each held to Minimal's
  /// steps over the part's own and drawn in [t]'s scale, start and end as
  /// the part reads; else [t]'s own outline at [own].
  OutlinedBorder outline(MinimalThemeData t, RawCorner own) =>
      shape ?? radiusOutline(t) ?? minimalCornersOutline(t, corners, own);

  /// A layer's `borderRadius`, each corner drawn in [t]'s corner style (a
  /// bevel's cut, a squircle's curve); null when no layer gives one. A
  /// layer's `shape` wins over it, and it wins over `corners`.
  OutlinedBorder? radiusOutline(MinimalThemeData t) {
    final radius = borderRadius;
    return radius == null ? null : minimalRadiusOutline(t, radius);
  }

  /// The corners a layer names, laid over the part's
  /// own [own]; null when a layer's `shape` wins or none names corners
  /// (the part draws its own outline).
  RawCorners? heldCorners(MinimalThemeData t, RawCorner own) =>
      shape != null || borderRadius != null
      ? null
      : minimalHeldCorners(t, corners, own);
}

// A capsule role squares with a square scheme.
RawCorner _ownStep(MinimalThemeData t, RawCorner own) =>
    own == RawCorner.full && t.shapes.square ? RawCorner.none : own;

/// The tap target a part's `tapTargetSize` asks for in [context]: [want]
/// raised to the minimum tap target where it is smaller (a target never falls under the
/// minimum tap target); null, the minimum tap target itself.
Size? minimalRaisedTarget(BuildContext context, Size? want) {
  if (want == null) return null;
  final floor = RawTapTargets.of(context).sizeOn();
  return Size(
    math.max(want.width, floor.width),
    math.max(want.height, floor.height),
  );
}

/// [radius], each corner drawn in [t]'s corner style: a rounded
/// rectangle in the look's own round style (the frame it paints pixel for
/// pixel), a [RawCornerBorder] in any other.
OutlinedBorder minimalRadiusOutline(
  MinimalThemeData t,
  BorderRadiusGeometry radius,
) {
  final style = t.shapeScheme.corners.style;
  return style == RawCornerStyle.round
      ? RoundedRectangleBorder(borderRadius: radius)
      : RawCornerBorder(style: style, borderRadius: radius);
}

/// [corners] laid over a part's own [own]; null when
/// [corners] names none.
RawCorners? minimalHeldCorners(
  MinimalThemeData t,
  RawCorners? corners,
  RawCorner own,
) {
  if (corners == null || corners.isEmpty) return null;
  return corners.over(RawCorners.all(_ownStep(t, own)));
}

/// The outline a part whose own step is [own] draws for [corners]: its own
/// ([MinimalShapes.at]) when [corners] names none, else each corner at its
/// held step in [t]'s scale.
OutlinedBorder minimalCornersOutline(
  MinimalThemeData t,
  RawCorners? corners,
  RawCorner own,
) {
  final held = minimalHeldCorners(t, corners, own);
  return held == null ? t.shapes.at(own) : t.shapeScheme.corners.borderOf(held);
}

/// Cell [index] of [count] laid edge to edge along [axis] inside a frame
/// whose corners are [held] (a part's own, [MinimalCornerReading.heldCorners]),
/// [inset] px within it: the first cell takes the frame's start (or top)
/// corners, the last its end (or bottom) corners, each shrunk by [inset] so
/// the outlines stay concentric; every corner that faces a neighbour is
/// square.
OutlinedBorder minimalHeldCell(
  MinimalThemeData t,
  RawCorners held, {
  required int index,
  required int count,
  double inset = 0,
  Axis axis = Axis.horizontal,
}) {
  final first = index == 0, last = index == count - 1;
  final cell = axis == Axis.horizontal
      ? RawCorners(
          topStart: first ? held.topStart : null,
          bottomStart: first ? held.bottomStart : null,
          topEnd: last ? held.topEnd : null,
          bottomEnd: last ? held.bottomEnd : null,
        )
      : RawCorners(
          topStart: first ? held.topStart : null,
          topEnd: first ? held.topEnd : null,
          bottomStart: last ? held.bottomStart : null,
          bottomEnd: last ? held.bottomEnd : null,
        );
  final border = t.shapeScheme.corners.borderOf(cell);
  return inset == 0 ? border : border.inset(EdgeInsets.all(inset));
}

/// Key [index] of [count] standing apart inside a frame whose corners are
/// [held] ([MinimalCornerReading.heldCorners]), [inset] px within it (a
/// segmented control's thumb, a menu bar's item): a key at either end takes
/// the frame's corners on that end, every other corner the part's own
/// [own], each shrunk by [inset] so the key stays concentric with the
/// frame.
OutlinedBorder minimalHeldKey(
  MinimalThemeData t,
  RawCorners held,
  RawCorner own, {
  required int index,
  required int count,
  double inset = 0,
}) {
  final first = index == 0, last = index == count - 1;
  final key = RawCorners(
    topStart: first ? held.topStart : own,
    bottomStart: first ? held.bottomStart : own,
    topEnd: last ? held.topEnd : own,
    bottomEnd: last ? held.bottomEnd : own,
  );
  final border = t.shapeScheme.corners.borderOf(key);
  return inset == 0 ? border : border.inset(EdgeInsets.all(inset));
}

/// [layers] as one style, every slot falling through them state by state
/// as a part's own reading does: for a part that hands its style on to
/// another (a list section to its card). Null when no layer is set.
MinimalStyle? minimalLayered(List<MinimalStyle?> layers) {
  final set = [for (final l in layers) ?l];
  if (set.isEmpty) return null;
  if (set.length == 1) return set.single;
  WidgetStateProperty<T?> each<T>(
    WidgetStateProperty<T?>? Function(MinimalStyle s) slot,
  ) => WidgetStateProperty.resolveWith((s) => MinimalStyle.first(set, slot, s));
  T? given<T>(T? Function(MinimalStyle s) slot) {
    for (final l in set) {
      if (slot(l) case final value?) return value;
    }
    return null;
  }

  return MinimalStyle(
    backgroundColor: each((s) => s.backgroundColor),
    foregroundColor: each((s) => s.foregroundColor),
    iconColor: each((s) => s.iconColor),
    sideColor: each((s) => s.sideColor),
    overlayColor: each((s) => s.overlayColor),
    side: each((s) => s.side),
    shape: each((s) => s.shape),
    borderRadius: each((s) => s.borderRadius),
    corners: each((s) => s.corners),
    padding: each((s) => s.padding),
    minimumSize: each((s) => s.minimumSize),
    maximumSize: each((s) => s.maximumSize),
    fixedSize: each((s) => s.fixedSize),
    alignment: given((s) => s.alignment),
    textStyle: each((s) => s.textStyle),
    iconSize: each((s) => s.iconSize),
    mouseCursor: each((s) => s.mouseCursor),
    depth: each((s) => s.depth),
    shadows: each((s) => s.shadows),
    tapTargetSize: given((s) => s.tapTargetSize),
    motion: given((s) => s.motion),
    backgroundBuilder: given((s) => s.backgroundBuilder),
    foregroundBuilder: given((s) => s.foregroundBuilder),
    slots: {
      for (final key in {for (final l in set) ...l.slots.keys})
        key: WidgetStateProperty.resolveWith(
          (s) => MinimalStyle.first(set, (l) => l.slots[key], s),
        ),
    },
  );
}

/// A line [width] wide in [color], or none at all at 0: a theme's hairline,
/// border or focus ring set to 0 draws nothing (a [BorderSide] of width 0 would
/// paint a device hairline).
BorderSide minimalLineSide(Color color, double width) =>
    width <= 0 ? BorderSide.none : BorderSide(color: color, width: width);

/// What a framed part paints on [shape]: its [fill], its border ([side]) and
/// [shadows]. A rounded rectangle paints as a [BoxDecoration], the look's
/// own path pixel for pixel; any other outline as a [ShapeDecoration].
/// A [side] that is [BorderSide.none] keeps the shape's own.
Decoration minimalFrame(
  OutlinedBorder shape, {
  Color? fill,
  BorderSide side = BorderSide.none,
  List<BoxShadow>? shadows,
}) {
  final rim = side == BorderSide.none ? shape.side : side;
  if (shape is RoundedRectangleBorder) {
    return BoxDecoration(
      color: fill,
      borderRadius: shape.borderRadius,
      border: rim == BorderSide.none ? null : Border.fromBorderSide(rim),
      boxShadow: shadows,
    );
  }
  return ShapeDecoration(
    color: fill,
    shape: shape.copyWith(side: rim),
    shadows: shadows,
  );
}

/// [shape] grown or shrunk by [factor] (a 20 px check on a 16 px scale):
/// its corners and border; as given at 1, or when it does not scale to an
/// outline.
OutlinedBorder minimalScaled(OutlinedBorder shape, double factor) {
  if (factor == 1) return shape;
  final scaled = shape.scale(factor);
  return scaled is OutlinedBorder ? scaled : shape;
}

/// Cell [index] of [count] laid edge to edge along [axis] inside [frame],
/// [inset] px within it: the first cell keeps the frame's start (or top)
/// corners, the last its end (or bottom) corners, each shrunk by [inset] so
/// the two outlines stay concentric, and every corner that faces a
/// neighbour is square. The frame's kind carries over (a bevel's cut, a
/// squircle's curve); a capsule's ends stay round.
OutlinedBorder minimalCell(
  OutlinedBorder frame, {
  required int index,
  required int count,
  double inset = 0,
  Axis axis = Axis.horizontal,
}) {
  final whole = MinimalShapes.radiusOf(frame);
  final r = Radius.circular(
    whole >= MinimalShapes.fullRadius
        ? MinimalShapes.fullRadius
        : (whole - inset).clamp(0.0, double.infinity),
  );
  final first = index == 0;
  final last = index == count - 1;
  final BorderRadiusGeometry radius = axis == Axis.horizontal
      ? BorderRadiusDirectional.horizontal(
          start: first ? r : Radius.zero,
          end: last ? r : Radius.zero,
        )
      : BorderRadius.vertical(
          top: first ? r : Radius.zero,
          bottom: last ? r : Radius.zero,
        );
  return switch (frame) {
    final BeveledRectangleBorder s => s.copyWith(borderRadius: radius),
    final ContinuousRectangleBorder s => s.copyWith(borderRadius: radius),
    final RoundedSuperellipseBorder s => s.copyWith(borderRadius: radius),
    _ => RoundedRectangleBorder(borderRadius: radius),
  };
}

/// [child] clipped to [shape]: a rounded rectangle by its radii, any other
/// outline by its path.
Widget minimalClip(OutlinedBorder shape, {required Widget child}) =>
    switch (shape) {
      RoundedRectangleBorder(:final borderRadius) => ClipRRect(
        borderRadius: borderRadius,
        child: child,
      ),
      _ => Builder(
        builder: (context) => ClipPath(
          clipper: ShapeBorderClipper(
            shape: shape,
            textDirection: Directionality.maybeOf(context),
          ),
          child: child,
        ),
      ),
    };
