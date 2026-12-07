// How a part reads the RawStyle slots that size and shape it, as Material's
// ButtonStyle does: the part's style, then its theme style, then Terminal's
// own drawing. Nothing set: the part draws exactly as Terminal does.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../style.dart';

/// The same as [termControlSize].
@Deprecated('Use termControlSize. This was deprecated in terminal_ui 4.1.0.')
Size termFaceSize(RawStyleOf own, Size fallback) =>
    termControlSize(own, fallback);

/// The size of a part's surface: [fallback] (Terminal's cells), each finite
/// side of [own]'s `fixedSize` in its place, then held between
/// `minimumSize` and `maximumSize`.
Size termControlSize(RawStyleOf own, Size fallback) {
  var w = fallback.width;
  var h = fallback.height;
  final fixed = own.fixedSize;
  if (fixed != null) {
    if (fixed.width.isFinite) w = fixed.width;
    if (fixed.height.isFinite) h = fixed.height;
  }
  final min = own.minimumSize;
  if (min != null) {
    w = math.max(w, min.width);
    h = math.max(h, min.height);
  }
  final max = own.maximumSize;
  if (max != null) {
    w = math.min(w, max.width);
    h = math.min(h, max.height);
  }
  return Size(w, h);
}

/// [child] inside [own]'s `padding`, where it sets one.
Widget termPadded(RawStyleOf own, TextDirection direction, Widget child) {
  final padding = own.padding(direction);
  return padding == null ? child : Padding(padding: padding, child: child);
}

/// [child] on [color], within [outline] where an app gives one.
Widget termFill(OutlinedBorder? outline, Color color, Widget child) =>
    outline == null
    ? ColoredBox(color: color, child: child)
    : DecoratedBox(
        decoration: ShapeDecoration(color: color, shape: outline),
        child: child,
      );

/// The slots of [style] that draw a surface round rows: its outline, its
/// line and its shadows. A menu's fill, padding and text is its rows'.
RawStyle? termSurfaceOf(RawStyle? style) => style == null
    ? null
    : RawStyle(
        shape: style.shape,
        borderRadius: style.borderRadius,
        corners: style.corners,
        side: style.side,
        shadows: style.shadows,
      );

/// Whether [own] sets any of the size slots.
bool termSizes(RawStyleOf own) =>
    own.fixedSize != null || own.minimumSize != null || own.maximumSize != null;

/// [child] held to [own]'s size slots, as Material's ButtonStyle holds a
/// button: `minimumSize` and `maximumSize` bound it, and each finite side
/// of `fixedSize` (within them) is fixed. [child] stands at [own]'s
/// `alignment`, else [alignment], in a box larger than it. No size slot
/// set: [child] as it is.
Widget termSized(
  RawStyleOf own,
  Widget child, {
  AlignmentGeometry alignment = AlignmentDirectional.centerStart,
}) {
  if (!termSizes(own)) return child;
  return ConstrainedBox(
    constraints: termConstraintsOf(own),
    child: Align(
      alignment: own.alignment ?? alignment,
      widthFactor: 1,
      heightFactor: 1,
      child: child,
    ),
  );
}

/// A painted surface (a button's, a chip's) held to [own]'s size slots: the
/// surface fills the box, its text centred in it as its own layout puts them.
/// No size slot set: [child] as it is.
Widget termConstrained(RawStyleOf own, Widget child) => termSizes(own)
    ? ConstrainedBox(constraints: termConstraintsOf(own), child: child)
    : child;

/// The box [own]'s size slots ask for, as Material's ButtonStyle reads
/// them.
BoxConstraints termConstraintsOf(RawStyleOf own) {
  final min = own.minimumSize;
  final max = own.maximumSize;
  var c = BoxConstraints(
    minWidth: min?.width ?? 0,
    minHeight: min?.height ?? 0,
    maxWidth: max?.width ?? double.infinity,
    maxHeight: max?.height ?? double.infinity,
  );
  final fixed = own.fixedSize;
  if (fixed != null) {
    if (fixed.width.isFinite) {
      final w = fixed.width.clamp(c.minWidth, c.maxWidth);
      c = c.copyWith(minWidth: w, maxWidth: w);
    }
    if (fixed.height.isFinite) {
      final h = fixed.height.clamp(c.minHeight, c.maxHeight);
      c = c.copyWith(minHeight: h, maxHeight: h);
    }
  }
  return c;
}

/// [child] clipped to [own]'s outline, with its line drawn over it: a part
/// whose background is a plain box (a page's cell, a row, a banner) in an app's
/// shape. Neither set: [child] as it is.
Widget termShaped(RawStyleOf own, TextDirection direction, Widget child) =>
    termShapedAs(termOutlineOf(own), termSideGiven(own), direction, child);

/// [child] clipped to [outline] with [side] drawn round it: [termShaped]
/// with the outline and line given, as a nested part takes them
/// ([termOutlineIn]).
Widget termShapedAs(
  OutlinedBorder? outline,
  BorderSide? side,
  TextDirection direction,
  Widget child,
) {
  if (outline == null && side == null) return child;
  final shape = outline ?? const RoundedRectangleBorder();
  var out = outline == null
      ? child
      : ClipPath(
          clipper: ShapeBorderClipper(shape: shape, textDirection: direction),
          child: child,
        );
  if (side != null && side.style != BorderStyle.none && side.width > 0) {
    out = DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: ShapeDecoration(shape: shape.copyWith(side: side)),
      child: out,
    );
  }
  return out;
}

/// A frame an app gave an outline, round the fills nested in it: rows in a
/// pane or a menu, a well in a pane. A nested fill takes the frame's corners
/// less [inset] ([termNested]), so the two curves keep one centre, unless
/// the nested part's own `style:` gives it a shape.
class TermNest extends InheritedWidget {
  /// The frame's [outline], [inset] from its line to what it holds.
  const TermNest({
    super.key,
    required this.outline,
    required this.inset,
    this.controls = false,
    required super.child,
  });

  /// The frame's outline; null where it has none (Terminal's own box cells),
  /// so a fill inside keeps its own.
  final OutlinedBorder? outline;

  /// From the frame's line to the edges of the fills inside it.
  final double inset;

  /// Whether the controls it holds follow it (a button group's buttons),
  /// rather than its rows and wells (a pane's): a button in a pane keeps
  /// its own shape.
  final bool controls;

  /// The nearest frame round [context], or null.
  static TermNest? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TermNest>();

  @override
  bool updateShouldNotify(TermNest oldWidget) =>
      oldWidget.outline != outline ||
      oldWidget.inset != inset ||
      oldWidget.controls != controls;
}

/// [frame]'s outline for a fill [inset] inside its line: each corner the
/// frame's less the inset, never below 0.
OutlinedBorder termNested(OutlinedBorder frame, double inset) {
  final shrunk = termConcentric(frame, -inset);
  return shrunk is OutlinedBorder ? shrunk : frame;
}

/// The frame a part nested in it follows ([TermNest]): null where [param]
/// (the part's own `style:`) gives a shape, or where no frame round it has
/// an outline.
TermNest? termNestOf(
  BuildContext context,
  RawStyle? param, [
  Set<WidgetState> states = const {},
  bool control = false,
]) {
  if (param != null && termOutlineOf(RawStyleOf([param], states)) != null) {
    return null;
  }
  final nest = TermNest.maybeOf(context);
  return nest?.outline == null || nest!.controls != control ? null : nest;
}

/// The outline of a part that may sit nested in a frame: inside one
/// ([termNestOf]), the frame's corners less the inset to the part's line,
/// [within] inside the part's edge; else [own]'s ([termOutlineOf]). A
/// [control] follows a frame for controls only (a button group's).
OutlinedBorder? termOutlineIn(
  BuildContext context,
  RawStyleOf own,
  RawStyle? param, {
  Set<WidgetState> states = const {},
  double within = 0,
  bool control = false,
}) {
  final nest = termNestOf(context, param, states, control);
  if (nest == null) return termOutlineOf(own);
  return termNested(nest.outline!, nest.inset + within);
}

/// The outline an app gives a part through [own]: its `shape`, else a
/// rounded rectangle of its `borderRadius`, else its `corners` on ui_core's
/// corner scale. Null when it gives none: Terminal draws its own frame or
/// brackets.
OutlinedBorder? termOutlineOf(RawStyleOf own) {
  final shape = own.shape;
  if (shape != null) return shape.copyWith(side: BorderSide.none);
  final radius = own.borderRadius;
  if (radius != null) return RoundedRectangleBorder(borderRadius: radius);
  final corners = own.corners;
  if (corners != null) return const RawCornerScale().borderOf(corners);
  return null;
}

/// The line a part draws its outline with: [own]'s `side` (or its
/// `shape`'s side) when it gives one, else [color] at [width]. A side of
/// [BorderStyle.none] draws no line (width 0). In an error or turned off,
/// a plain side gives the width only and the line keeps [color], the part's
/// own text colour for the state ([termKeepsStateColor]).
({Color color, double width}) termSideOf(
  RawStyleOf own,
  Color color,
  double width,
) {
  final shapeSide = own.shape?.side;
  final side =
      own.side ??
      (shapeSide == null || shapeSide == BorderSide.none ? null : shapeSide);
  if (side == null) return (color: color, width: width);
  if (side.style == BorderStyle.none) return (color: color, width: 0);
  return (
    color: termKeepsStateColor(own) ? color : side.color,
    width: side.width,
  );
}

const Set<WidgetState> _signals = {WidgetState.error, WidgetState.disabled};

/// The same as [termKeepsStateColor].
@Deprecated(
  'Use termKeepsStateColor. This was deprecated in terminal_ui 4.1.0.',
)
bool termKeepsStateInk(RawStyleOf own) => termKeepsStateColor(own);

/// Whether a part in an error or turned off keeps its own text colour on the line
/// [own] gives it: when the app's side and edge colours are the same with
/// and without those states (a plain side), the app gives the line's width
/// and shape and the state keeps its signal, as Material's InputDecorator
/// keeps its error colour under a plain `border`. A side or edge that
/// answers the state itself (a WidgetStateProperty) is the app's colour for it.
bool termKeepsStateColor(RawStyleOf own) {
  if (!own.states.any(_signals.contains)) return false;
  final calm = own.at(own.states.difference(_signals));
  return termSideGiven(own)?.color == termSideGiven(calm)?.color &&
      own.sideColor == calm.sideColor;
}

/// [own]'s `edge`, or null where the part's state keeps its own text colour
/// ([termKeepsStateColor]): the colour a part's brackets or frame take from
/// the app: `termSideOf(own, termEdgeOf(own) ?? brackets, stroke)`.
Color? termEdgeOf(RawStyleOf own) =>
    termKeepsStateColor(own) ? null : own.sideColor;

/// [shape] grown by [by] on every side (shrunk when [by] is negative) with
/// its corners kept concentric: a double line's two lines, a fill out to the
/// line's outer edge.
ShapeBorder termConcentric(ShapeBorder shape, double by) {
  if (by == 0) return shape;
  BorderRadiusGeometry grow(BorderRadiusGeometry r) {
    Radius g(Radius x) =>
        Radius.elliptical(math.max(0, x.x + by), math.max(0, x.y + by));
    return switch (r) {
      final BorderRadius b => BorderRadius.only(
        topLeft: g(b.topLeft),
        topRight: g(b.topRight),
        bottomLeft: g(b.bottomLeft),
        bottomRight: g(b.bottomRight),
      ),
      final BorderRadiusDirectional b => BorderRadiusDirectional.only(
        topStart: g(b.topStart),
        topEnd: g(b.topEnd),
        bottomStart: g(b.bottomStart),
        bottomEnd: g(b.bottomEnd),
      ),
      _ => r,
    };
  }

  return switch (shape) {
    final RawCornerBorder s =>
      by > 0 ? s.outset(EdgeInsets.all(by)) : s.inset(EdgeInsets.all(-by)),
    final RoundedRectangleBorder s => s.copyWith(
      borderRadius: grow(s.borderRadius),
    ),
    final ContinuousRectangleBorder s => s.copyWith(
      borderRadius: grow(s.borderRadius),
    ),
    final BeveledRectangleBorder s => s.copyWith(
      borderRadius: grow(s.borderRadius),
    ),
    _ => shape,
  };
}

/// [shape]'s path round [rect] grown by [by], concentric.
Path termOutlinePath(
  ShapeBorder shape,
  Rect rect,
  TextDirection textDirection, {
  double by = 0,
}) => termConcentric(
  shape,
  by,
).getOuterPath(rect.inflate(by), textDirection: textDirection);

/// Paints [shadows] under [path], as a [BoxShadow] falls under its box, and
/// outside it only: a frame of cells with no fill of its own shows the
/// background through it, not its shade.
void termPaintShadows(Canvas canvas, Path path, List<BoxShadow> shadows) {
  if (shadows.isEmpty) return;
  var reach = 0.0;
  for (final s in shadows) {
    reach = math.max(
      reach,
      s.offset.distance + s.blurRadius * 2 + s.spreadRadius.abs(),
    );
  }
  final outside = Path()
    ..fillType = PathFillType.evenOdd
    ..addRect(path.getBounds().inflate(reach + 1))
    ..addPath(path, Offset.zero);
  canvas
    ..save()
    ..clipPath(outside);
  for (final s in shadows) {
    canvas.drawPath(path.shift(s.offset), s.toPaint());
  }
  canvas.restore();
}

/// The same as [termBackground].
@Deprecated('Use termBackground. This was deprecated in terminal_ui 4.1.0.')
Widget termGround(RawStyleOf own, Color color, Widget child) =>
    termBackground(own, color, child);

/// [child] on a background of [color]: Terminal's square cells, or [own]'s
/// outline (its `shape`, `borderRadius` or `corners`) with its `side`
/// drawn round it, as a Material chip's shape holds its fill.
Widget termBackground(RawStyleOf own, Color color, Widget child) {
  final shapeSide = own.shape?.side;
  final side =
      own.side ??
      (shapeSide == null || shapeSide == BorderSide.none ? null : shapeSide);
  return termBackgroundAs(termOutlineOf(own), side, color, child);
}

/// [child] on [color] within [outline], [side] drawn round it:
/// [termBackground] with the outline and line given, as a nested part takes
/// them ([termOutlineIn]).
Widget termBackgroundAs(
  OutlinedBorder? outline,
  BorderSide? side,
  Color color,
  Widget child,
) {
  if (outline == null && side == null) {
    return ColoredBox(color: color, child: child);
  }
  return DecoratedBox(
    decoration: ShapeDecoration(
      color: color,
      shape: (outline ?? const RoundedRectangleBorder()).copyWith(
        side: side ?? BorderSide.none,
      ),
    ),
    child: child,
  );
}

/// The same as [termBackgroundAs].
@Deprecated('Use termBackgroundAs. This was deprecated in terminal_ui 4.1.0.')
Widget termGroundAs(
  OutlinedBorder? outline,
  BorderSide? side,
  Color color,
  Widget child,
) => termBackgroundAs(outline, side, color, child);

/// Whether [own] gives an outline or a line: the part draws [termBackground].
bool termOutlined(RawStyleOf own) =>
    own.shape != null ||
    own.borderRadius != null ||
    own.corners != null ||
    own.side != null;

/// The line [own] gives (its `side`, else its `shape`'s side), or null:
/// the part draws its own.
BorderSide? termSideGiven(RawStyleOf own) {
  final shapeSide = own.shape?.side;
  return own.side ??
      (shapeSide == null || shapeSide == BorderSide.none ? null : shapeSide);
}

/// The pointer's cursor over an interactive part: the `mouseCursor` of the
/// first of [layers] that sets one (the part's `style:`, then its slot in the
/// theme), read at the part's state (`disabled` when it takes no press),
/// else Terminal's own, [standard]: a click where the part takes a press, the
/// arrow where it takes none.
MouseCursor termMouseCursor(
  List<TermStyle?> layers, {
  bool enabled = true,
  MouseCursor? standard,
}) =>
    RawStyleOf(layers, {if (!enabled) WidgetState.disabled}).mouseCursor ??
    standard ??
    (enabled ? SystemMouseCursors.click : SystemMouseCursors.basic);

/// [termMouseCursor] for a part that takes its cursor by state (a radio): the
/// `mouseCursor` of the first of [layers] that sets one at each state, else
/// a click, the arrow disabled.
WidgetStateProperty<MouseCursor> termMouseCursorByState(
  List<TermStyle?> layers,
) => WidgetStateProperty.resolveWith(
  (states) =>
      RawStyleOf(layers, states).mouseCursor ??
      WidgetStateMouseCursor.clickable.resolve(states),
);

/// The cursor a ui_core part takes over its rows, items or field: null (the
/// part's own) unless one of [layers] (the part's `style:`, then its slot in
/// the theme) sets a `mouseCursor`; then that, read at each state, else
/// [standard] (a click over what presses, by default).
MouseCursor? termStateCursor(
  List<TermStyle?> layers, {
  MouseCursor? standard,
}) => layers.every((s) => s?.mouseCursor == null)
    ? null
    : _StyleCursor(layers, standard ?? WidgetStateMouseCursor.clickable);

class _StyleCursor extends WidgetStateMouseCursor {
  const _StyleCursor(this.layers, this.standard);

  final List<TermStyle?> layers;
  final MouseCursor standard;

  @override
  MouseCursor resolve(Set<WidgetState> states) {
    final cursor = RawStyleOf(layers, states).mouseCursor ?? standard;
    return cursor is WidgetStateMouseCursor ? cursor.resolve(states) : cursor;
  }

  @override
  String get debugDescription => 'TermStyleCursor';
}

/// [child], a surface a ui_core part builds (a tree's row, a split button's
/// half, a rating's mark, a slider's thumb), under the `mouseCursor` the
/// first of [layers] gives at [states]; as it is when none gives one, so the
/// part's own cursor shows.
Widget termCursorOver(
  List<TermStyle?> layers,
  Set<WidgetState> states,
  Widget child,
) {
  if (layers.every((s) => s?.mouseCursor == null)) return child;
  final cursor = RawStyleOf(layers, states).mouseCursor;
  return cursor == null ? child : MouseRegion(cursor: cursor, child: child);
}
