import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/rendering.dart';
import 'package:ui_core/ui_core.dart' show RawMotion, rawReduceMotionOf;
import 'package:ui_core/ui_core.dart' show RawStyleWidgetBuilder;

import '../behavior.dart';
import '../component_themes.dart';
import '../glyphs.dart';
import '../theme.dart';
import '../pixels.dart';
import '../press.dart';
import '../shapes.dart';
import '../tokens.dart';
import 'glyph.dart';
import 'words.dart';
import 'face_bounds.dart';

/// The scale a surface is drawn at: its corners and outline follow it; public shape slots remain [OutlinedBorder]
/// values.
// ignore: deprecated_member_use_from_same_package
typedef RetroDesktopSurfaceScale = RetroDesktopFaceScale;

/// The same as [RetroDesktopSurfaceScale].
@Deprecated(
  'Use RetroDesktopSurfaceScale. This was deprecated in retro_desktop_ui 4.1.0.',
)
enum RetroDesktopFaceScale {
  /// A compact interactive control surface: a field, a checkbox, a stepper.
  control,

  /// A push button, popup or chip: the appearance's button outline.
  button,

  /// A content surface with the look's edge.
  surface,

  /// A desktop window surface.
  window,

  /// A small identifying mark or avatar surface.
  mark,
}

/// The outline that content flush inside the nearest surface meets, so a row's
/// fill and highlight take the group's corners on its first and last rows.
class RetroDesktopInnerOutline extends InheritedWidget {
  /// Provides [outline] to the surface's content.
  const RetroDesktopInnerOutline({
    super.key,
    required this.outline,
    required super.child,
  });

  /// The surface's outline, inset by its edge and padding.
  final OutlinedBorder outline;

  /// The nearest surface's inner outline, if any.
  static OutlinedBorder? maybeOf(BuildContext context) => context
      .getInheritedWidgetOfExactType<RetroDesktopInnerOutline>()
      ?.outline;
  @override
  bool updateShouldNotify(RetroDesktopInnerOutline old) =>
      old.outline != outline;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<OutlinedBorder>('outline', outline));
  }
}

/// Where a row stands in its group: first and last rows take the group's
/// corners, rows between are square.
class RetroDesktopRowPlace extends InheritedWidget {
  /// Places the rows below.
  const RetroDesktopRowPlace({
    super.key,
    required this.first,
    required this.last,
    required super.child,
  });

  /// Whether the row meets the group's top edge.
  final bool first;

  /// Whether the row meets the group's bottom edge.
  final bool last;

  /// The nearest place, if any.
  static RetroDesktopRowPlace? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<RetroDesktopRowPlace>();
  @override
  bool updateShouldNotify(RetroDesktopRowPlace old) =>
      old.first != first || old.last != last;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('first', value: first, ifTrue: 'first'))
      ..add(FlagProperty('last', value: last, ifTrue: 'last'));
  }
}

/// A row's outline in its group: the group's inner corners on the edges it
/// meets, square elsewhere, so its fill and highlight never cross the group.
OutlinedBorder retroDesktopRowShape(BuildContext context) {
  final place = RetroDesktopRowPlace.maybeOf(context);
  return retroDesktopEdgeShape(
    context,
    top: place?.first ?? true,
    bottom: place?.last ?? true,
  );
}

/// The outline of content flush inside the nearest surface, [inset] further in:
/// the surface's inner corners on the [top] and [bottom] edges it meets, square
/// on the others (concentric with the surface where they meet it).
OutlinedBorder retroDesktopEdgeShape(
  BuildContext context, {
  required bool top,
  required bool bottom,
  double inset = 0,
}) {
  final found = RetroDesktopInnerOutline.maybeOf(context);
  final inner = found == null || inset == 0
      ? found
      : RetroDesktopShapes.inset(found, inset);
  if (inner is RoundedRectangleBorder && (top || bottom)) {
    final r = inner.borderRadius.resolve(Directionality.of(context));
    return RoundedRectangleBorder(
      borderRadius: BorderRadius.only(
        topLeft: top ? r.topLeft : Radius.zero,
        topRight: top ? r.topRight : Radius.zero,
        bottomLeft: bottom ? r.bottomLeft : Radius.zero,
        bottomRight: bottom ? r.bottomRight : Radius.zero,
      ),
    );
  }
  if (inner is RetroDesktopBorder && inner.cut > 0 && top && bottom) {
    return inner;
  }
  // Square, in the kind of outline the family draws: outside any face, the
  // theme's own steps say which.
  final kind = inner ?? RetroDesktopTheme.of(context).shapes.medium;
  return kind is RetroDesktopBorder
      ? const RetroDesktopBorder.square()
      : const RoundedRectangleBorder();
}

/// The same as [retroDesktopSurface].
@Deprecated(
  'Use retroDesktopSurface. This was deprecated in retro_desktop_ui 4.1.0.',
)
Widget retroDesktopFace({
  required Widget child,
  required Set<WidgetState> states,
  required RetroDesktopStyle component,
  RetroDesktopStyle? style,
  RetroDesktopFaceScale scale = RetroDesktopFaceScale.control,
  bool sunken = false,
  bool bevel = true,
  bool dashed = false,
  bool openBottom = false,
  double openDepth = 0,
  bool ringInside = false,
  bool defaultRing = false,
  bool ringInBox = false,
  Color? ringColor,
  ({Color light, Color shade})? bevelTint,
  Gradient? gradient,
  Color? flat,
  List<BoxShadow>? shadows,
  EdgeInsetsGeometry padding = const EdgeInsets.symmetric(
    horizontal: 12,
    vertical: 8,
  ),
}) => retroDesktopSurface(
  child: child,
  states: states,
  component: component,
  style: style,
  scale: scale,
  sunken: sunken,
  bevel: bevel,
  dashed: dashed,
  openBottom: openBottom,
  openDepth: openDepth,
  ringInside: ringInside,
  defaultRing: defaultRing,
  ringInBox: ringInBox,
  ringColor: ringColor,
  bevelTint: bevelTint,
  gradient: gradient,
  flat: flat,
  shadows: shadows,
  padding: padding,
);

/// Draws the shared state-resolved surface for a control or surface, in the
/// theme's appearance: Platinum's outline and soft one-step bevel (a [gradient]
/// surface, darkened when pressed), or Chisel's hard two-step bevel on a [flat]
/// surface whose label moves a pixel down and toward the end (away from the
/// light, at the top start) when pressed.
/// [openBottom] joins a selected folder tab to its panel without covering content;
/// [openDepth] is how far the tab's foot reaches into the panel below the
/// panel's outline, where the tab's sides stop (its outline at the panel's
/// rule, its bevel a row lower, meeting the panel's).
/// [defaultRing] draws the appearance's default-button ring outside the surface;
/// with [ringInBox] the ring stands inside the part's box, the surface giving it
/// its space, so the part shows the size of every button beside it. [ringColor]
/// text colours the ring in place of the frame's.
///
/// [style] reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`,
/// `side`, `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
/// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
/// `mouseCursor`, `depth`, `shadows`, `motion`, `backgroundBuilder` and
/// `foregroundBuilder`.
Widget retroDesktopSurface({
  required Widget child,
  required Set<WidgetState> states,
  required RetroDesktopStyle component,
  RetroDesktopStyle? style,
  RetroDesktopSurfaceScale scale = RetroDesktopSurfaceScale.control,
  bool sunken = false,
  bool bevel = true,
  bool dashed = false,
  bool openBottom = false,
  double openDepth = 0,
  bool ringInside = false,
  bool defaultRing = false,
  bool ringInBox = false,
  Color? ringColor,
  ({Color light, Color shade})? bevelTint,
  Gradient? gradient,
  Color? flat,
  List<BoxShadow>? shadows,
  EdgeInsetsGeometry padding = const EdgeInsets.symmetric(
    horizontal: 12,
    vertical: 8,
  ),
}) => _Face(
  ringColor: ringColor,
  states: states,
  component: component,
  style: style,
  scale: scale,
  padding: padding,
  sunken: sunken,
  bevel: bevel,
  dashed: dashed,
  openBottom: openBottom,
  openDepth: openDepth,
  ringInside: ringInside,
  defaultRing: defaultRing,
  ringInBox: ringInBox,
  bevelTint: bevelTint,
  gradient: gradient,
  flat: flat,
  shadows: shadows,
  child: child,
);

/// A field's note under it: its helper in the meta grey, or its error in the text colour
/// after the warning sign. The look has no red; the sign and the darker text
/// is how an error reads as one, in both appearances.
Widget retroDesktopFieldNote(
  RetroDesktopThemeData t,
  Widget child, {
  required bool error,
}) {
  if (!error) return RetroDesktopSlotText(child, style: t.textTheme.meta);
  final style = t.textTheme.meta.copyWith(color: t.colors.text);
  final size = (style.fontSize ?? 12) + 2;
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: EdgeInsets.only(
          top: ((style.fontSize ?? 12) * (style.height ?? 1.3) - size) / 2,
        ),
        child: Icon(RetroDesktopGlyphs.warning, size: size, color: style.color),
      ),
      const SizedBox(width: RetroDesktopSpacing.s4 + RetroDesktopSpacing.px),
      Expanded(child: RetroDesktopSlotText(child, style: style)),
    ],
  );
}

/// A field's box while its value is wrong: a 2 lp line in the text colour round it, over its sunk edge, as the note
/// under it gains the warning sign. The look has no red; the heavier edge is how the box itself reads as wrong, in light
/// and dark mode, and it stays inside the box, so the focus ring outside it still shows. It stands round the box with or
/// without an error, drawing only while [on], so an error that turns up leaves the box's editor, its text and its
/// focus where they are.
Widget retroDesktopErrorEdge(
  RetroDesktopThemeData t,
  OutlinedBorder shape, {
  required bool on,
  required Widget child,
}) => DecoratedBox(
  position: DecorationPosition.foreground,
  decoration: on
      ? ShapeDecoration(
          shape: shape.copyWith(
            side: BorderSide(color: t.colors.text, width: 2),
          ),
        )
      : const BoxDecoration(),
  child: child,
);

/// The fill of a Chisel checkbox or radio while the pointer holds it: the PC
/// greyed the white box until the button came up. In dark mode the box is darker
/// than the surface, so it lifts to the lighter grey.
Color retroDesktopChiselHeldBox(RetroDesktopColors c) =>
    c.brightness == Brightness.dark ? c.platinumLight : c.platinum;

/// The one flat tone a part's [gradient] stands for: its colour half way along. No part fades (the material law); a
/// part keeps its tones as a gradient so a pressed surface and a default surface read as they did, and paints this one.
Color retroDesktopMiddleTone(Gradient gradient) {
  final colors = gradient.colors;
  if (colors.length == 1) return colors.single;
  final stops =
      gradient.stops ??
      [for (var i = 0; i < colors.length; i++) i / (colors.length - 1)];
  for (var i = 1; i < colors.length; i++) {
    if (stops[i] >= .5) {
      final span = stops[i] - stops[i - 1];
      final t = span <= 0 ? 0.0 : (.5 - stops[i - 1]) / span;
      return Color.lerp(colors[i - 1], colors[i], t.clamp(0.0, 1.0))!;
    }
  }
  return colors.last;
}

/// A plain glyph that presses, inside a field's box at its end: a password's
/// eye, a search's clear. It has no surface of its own (the field is its surface),
/// its glyph in the field's secondary text colour, the text colour itself while held;
/// on a desk its reach is the pointer's minimum, which the field's line holds,
/// its glyph on the field's end inset.
Widget retroDesktopFieldButton(
  BuildContext context, {
  required Widget icon,
  required String label,
  VoidCallback? onPressed,
}) {
  final t = RetroDesktopTheme.of(context);
  return RetroDesktopPressable(
    onPressed: onPressed,
    label: label,
    inside: true,
    alignment: AlignmentDirectional.centerEnd,
    builder: (context, states) => Padding(
      padding: const EdgeInsets.all(RetroDesktopSpacing.s2),
      child: retroDesktopGlyph(
        icon,
        size: 15,
        color: states.contains(WidgetState.pressed)
            ? t.colors.text
            : t.colors.textSecondary,
      ),
    ),
  );
}

/// The same as [retroDesktopEdgeWidth].
@Deprecated(
  'Use retroDesktopEdgeWidth. This was deprecated in retro_desktop_ui 4.1.0.',
)
double retroDesktopFaceRim(RetroDesktopThemeData t) => retroDesktopEdgeWidth(t);

/// The edge a surface draws around its content: its outline and its bevel.
double retroDesktopEdgeWidth(RetroDesktopThemeData t) =>
    t.strokes.regular + retroDesktopBevelWidth(t);

/// How wide a raised part's bevel is drawn: the theme's hairline times its bevel's depth.
double retroDesktopBevelWidth(RetroDesktopThemeData t) =>
    t.strokes.hairline * t.bevel.depth;

/// The focus ring of a part joined to its neighbours (a folder tab, a place on the menu bar, a stepper's value): inside
/// the part, as a segmented button's cell draws it, so it crosses no neighbour and no outline it shares. Platinum's
/// ring, outside a part that stands alone, here takes its gap inside [outlineWidth] (the part's own outline and bevel; none for
/// a part that draws neither); Chisel's dotted rectangle stands inside every surface already and keeps its place. With no
/// [focused], the ring follows the press above and takes its feedback ahead of the surface in [child], which then draws
/// none: build it in the press's builder, as a surface is, so it reads the press's states as they change.
Widget retroDesktopJoinedRing({
  required OutlinedBorder shape,
  required Widget child,
  bool? focused,
  double outlineWidth = 0,
  @Deprecated(
    'Use outlineWidth. This was deprecated in retro_desktop_ui 4.1.0.',
  )
  double? rim,
  Color? insideColor,
}) => Builder(
  builder: (context) {
    final t = RetroDesktopTheme.of(context);
    var on = focused;
    if (on == null) {
      final claim = RetroDesktopHighlightClaim.maybeOf(context);
      if (claim == null || !claim.claim(context, claim.states)) return child;
      on = claim.states.contains(WidgetState.focused);
    }
    final inset = t.focus.inside ? 0.0 : (rim ?? outlineWidth);
    return Stack(
      fit: StackFit.passthrough,
      children: [
        child,
        Positioned.fill(
          child: IgnorePointer(
            child: Padding(
              padding: EdgeInsets.all(inset),
              child: RetroDesktopHighlight(
                shape: RetroDesktopShapes.inset(
                  shape,
                  inset,
                  textDirection: Directionality.of(context),
                ),
                focused: on,
                inside: true,
                insideColor: insideColor,
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
      ],
    );
  },
);

/// The same as [retroDesktopButtonSurfaceHeight].
@Deprecated(
  'Use retroDesktopButtonSurfaceHeight. This was deprecated in retro_desktop_ui 4.1.0.',
)
double retroDesktopButtonFaceHeight(BuildContext context) =>
    retroDesktopButtonSurfaceHeight(context);

/// The height a button's surface shows, a line button's: one line of its text,
/// its padding at the theme's density, and its edge. Every control that stands
/// in a row with buttons (a popup, an icon button, a joined strip) shows it,
/// so a row has one top and one bottom.
double retroDesktopButtonSurfaceHeight(BuildContext context) {
  final t = RetroDesktopTheme.of(context);
  final style = t.textTheme.chrome;
  final line =
      MediaQuery.textScalerOf(context).scale(style.fontSize ?? 14) *
      (style.height ?? 1.2);
  final pad = t.density
      .apply(
        const EdgeInsets.symmetric(
          vertical: RetroDesktopSpacing.s6 + RetroDesktopSpacing.px,
        ),
        TextDirection.ltr,
      )
      .top;
  return line + 2 * pad + 2 * retroDesktopEdgeWidth(t);
}

/// The same as [retroDesktopSmallButtonSurfaceHeight].
@Deprecated(
  'Use retroDesktopSmallButtonSurfaceHeight. This was deprecated in retro_desktop_ui 4.1.0.',
)
double retroDesktopSmallButtonFaceHeight(BuildContext context) =>
    retroDesktopSmallButtonSurfaceHeight(context);

/// The height a small line button's surface shows: one line of its text, its
/// small padding at the theme's density, and its edge. A small icon button that
/// stands beside one (a month head's arrows beside its Today) shows it too.
double retroDesktopSmallButtonSurfaceHeight(BuildContext context) {
  final t = RetroDesktopTheme.of(context);
  final style = t.textTheme.chrome;
  final line =
      MediaQuery.textScalerOf(context).scale(style.fontSize ?? 14) *
      (style.height ?? 1.2);
  final pad = t.density
      .apply(
        const EdgeInsets.symmetric(
          vertical: RetroDesktopSpacing.s2 + RetroDesktopSpacing.px,
        ),
        TextDirection.ltr,
      )
      .top;
  return line + 2 * pad + 2 * retroDesktopEdgeWidth(t);
}

/// How far outside a default button's surface the appearance's ring reaches:
/// Chisel's one more black line, Platinum's heavier ring a pixel away.
double retroDesktopDefaultRingExtent(RetroDesktopThemeData t) =>
    t.chisel ? t.strokes.hairline : 1 + 2 * t.strokes.regular;

/// Paints a Chisel bevel on the square [rect]: an [outer] step, then an
/// [inner] one, each light along the top and the start and shade along the
/// bottom and the end, as [edge] gives them ([litFromRight]: the start is the
/// right). For square parts drawn by hand: a caption button, a scroll arrow, a
/// progress trough.
void retroDesktopPaintChiselRect(
  Canvas canvas,
  Rect rect,
  ({Color outerLight, Color outerShade, Color innerLight, Color innerShade})
  edge, {
  double outer = 1,
  double inner = 1,
  bool litFromRight = false,
}) {
  // Light along the top and the start, shade along the bottom and the end; the
  // light's top-start corner, the shade's bottom-end one. [litFromRight]: right
  // to left, the mirror.
  void step(Rect r, double w, Color light, Color shade) {
    if (w <= 0 || r.isEmpty) return;
    final paint = Paint()..isAntiAlias = false;
    paint.color = shade;
    canvas.drawRect(
      Rect.fromLTRB(r.left, r.bottom - w, r.right, r.bottom),
      paint,
    );
    canvas.drawRect(
      litFromRight
          ? Rect.fromLTRB(r.left, r.top, r.left + w, r.bottom)
          : Rect.fromLTRB(r.right - w, r.top, r.right, r.bottom),
      paint,
    );
    paint.color = light;
    canvas.drawRect(
      litFromRight
          ? Rect.fromLTRB(r.left + w, r.top, r.right, r.top + w)
          : Rect.fromLTRB(r.left, r.top, r.right - w, r.top + w),
      paint,
    );
    canvas.drawRect(
      litFromRight
          ? Rect.fromLTRB(r.right - w, r.top, r.right, r.bottom - w)
          : Rect.fromLTRB(r.left, r.top, r.left + w, r.bottom - w),
      paint,
    );
  }

  step(rect, outer, edge.outerLight, edge.outerShade);
  step(rect.deflate(outer), inner, edge.innerLight, edge.innerShade);
}

/// The two colours of each step of a Chisel bevel, outer step first:
/// raised (light above and toward the start), sunken (a field) or pressed
/// (inverted).
({Color outerLight, Color outerShade, Color innerLight, Color innerShade})
retroDesktopChiselEdge(
  RetroDesktopColors c, {
  bool sunken = false,
  bool pressed = false,
}) {
  // By night hi sits barely above the grey, and a Chisel button read
  // as a flat slab; its light step leans halfway to the control line instead.
  final light = c.brightness == Brightness.dark
      ? Color.lerp(c.bevelLight, c.control, .5)!
      : c.bevelLight;
  return sunken
      ? (
          outerLight: c.bevelDark,
          outerShade: light,
          innerLight: c.outline,
          innerShade: c.platinumLight,
        )
      : pressed
      ? (
          outerLight: c.outline,
          outerShade: light,
          innerLight: c.bevelDark,
          innerShade: c.platinumLight,
        )
      : (
          outerLight: light,
          outerShade: c.outline,
          innerLight: c.platinumLight,
          innerShade: c.bevelDark,
        );
}

class _Face extends StatelessWidget {
  const _Face({
    required this.child,
    required this.states,
    required this.component,
    required this.scale,
    required this.padding,
    required this.sunken,
    required this.bevel,
    required this.dashed,
    required this.openBottom,
    required this.ringInside,
    required this.defaultRing,
    required this.ringInBox,
    this.openDepth = 0,
    this.style,
    this.gradient,
    this.flat,
    this.shadows,
    this.bevelTint,
    this.ringColor,
  });
  // The default ring's ink in place of the frame's (a quiet one in a window behind).
  final Color? ringColor;
  final Gradient? gradient;
  // Platinum's bevel in a coloured face's own light and shade, so the colour
  // runs to the outline instead of stopping at a grey line inside it.
  final ({Color light, Color shade})? bevelTint;
  // The face a Chisel part takes in place of [gradient]: flat, as the PC drew.
  final Color? flat;
  final bool defaultRing;
  // The ring stands inside the box (a default button beside its others).
  final bool ringInBox;
  // Drop shadows cast by the face's own outline, never by its bounding box.
  final List<BoxShadow>? shadows;
  // A row flush in a group rings its focus inside its outline: outside, the
  // ring would cross the next row and the group's edge.
  final bool sunken, bevel, dashed, openBottom, ringInside;
  final double openDepth;
  final Widget child;
  final Set<WidgetState> states;
  final RetroDesktopStyle component;
  final RetroDesktopStyle? style;
  final RetroDesktopSurfaceScale scale;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = RetroDesktopTheme.of(context);
    final c = theme.colors;
    final motion = RetroDesktopMotion.of(context);
    T? slot<T>(WidgetStateProperty<T?>? Function(RetroDesktopStyle) get) =>
        RetroDesktopStyle.first([style, component], get, states);
    final down = states.contains(WidgetState.pressed);
    final selected = states.contains(WidgetState.selected);
    final chisel = theme.chisel;
    // A disabled well on the PC took the window's grey, not the paper: an
    // empty one then reads as off by its fill, not only by a flatter bevel.
    // A fill the caller's own style sets still wins.
    final greyWell =
        chisel &&
        sunken &&
        states.contains(WidgetState.disabled) &&
        RetroDesktopStyle.first([style], (s) => s.backgroundColor, states) ==
            null;
    // No face fades (the material law): a face given its tones as a gradient
    // is painted flat in their middle, its bevel doing the modelling.
    final fill =
        (greyWell ? c.platinum : null) ??
        slot((s) => s.backgroundColor) ??
        (!chisel && gradient != null
            ? retroDesktopMiddleTone(gradient!)
            : null) ??
        (selected
            ? c.highlight
            : chisel
            ? (flat ?? c.platinum)
            : down
            ? c.platinumDark
            : c.platinumLight);
    final ink =
        slot((s) => s.foregroundColor) ?? (selected ? c.onHighlight : c.text);
    final overlay = slot((s) => s.overlayColor);
    final edge = slot((s) => s.sideColor);
    final side =
        slot((s) => s.side) ??
        BorderSide(color: edge ?? c.control, width: theme.strokes.regular);
    // A coloured edge (an error, an app's own) stands in for Chisel's outer step.
    final chiselEdge = !chisel
        ? null
        : retroDesktopChiselEdge(c, sunken: sunken, pressed: down && !sunken);
    final keepSide =
        slot((s) => s.side) != null || (edge != null && edge != c.control);
    final shape = theme.shapes
        .styled(
          slot((s) => s.shape),
          switch (scale) {
            RetroDesktopSurfaceScale.control => theme.shapes.small,
            RetroDesktopSurfaceScale.button => theme.shapes.button,
            RetroDesktopSurfaceScale.surface => theme.shapes.medium,
            RetroDesktopSurfaceScale.window => theme.shapes.large,
            RetroDesktopSurfaceScale.mark => theme.shapes.full,
          },
          radius: slot((s) => s.borderRadius),
          corners: slot((s) => s.corners),
          textDirection: Directionality.of(context),
        )
        .copyWith(side: side);
    // Chisel's label moves a pixel down and toward the end while its button is held.
    final moves = theme.bevel.insetOnPress && down && !sunken && bevel;
    // A ring inside the box takes its room from the face: the least size and
    // the padding, so the box shows what a button without one shows.
    final inBox = defaultRing && ringInBox
        ? retroDesktopDefaultRingExtent(theme)
        : 0.0;
    final least = slot((s) => s.minimumSize) ?? Size.zero;
    final minimum = Size(
      (least.width - 2 * inBox).clamp(0.0, double.infinity),
      (least.height - 2 * inBox).clamp(0.0, double.infinity),
    );
    // The most and the fixed size, as ButtonStyle holds them: a fixed side is the size on that side, held between the
    // least and the most. A ring in the box takes its room from them too.
    double ringLess(double v) =>
        v.isFinite ? (v - 2 * inBox).clamp(0.0, double.infinity) : v;
    final most = slot((s) => s.maximumSize) ?? Size.infinite;
    var sizes = BoxConstraints(
      minWidth: minimum.width,
      minHeight: minimum.height,
      maxWidth: math.max(minimum.width, ringLess(most.width)),
      maxHeight: math.max(minimum.height, ringLess(most.height)),
    );
    final fixed = slot((s) => s.fixedSize);
    if (fixed != null) {
      final held = sizes.constrain(
        Size(ringLess(fixed.width), ringLess(fixed.height)),
      );
      if (fixed.width.isFinite) {
        sizes = sizes.copyWith(minWidth: held.width, maxWidth: held.width);
      }
      if (fixed.height.isFinite) {
        sizes = sizes.copyWith(minHeight: held.height, maxHeight: held.height);
      }
    }
    // The style's own motion between states, else the look's.
    final own = style?.motion ?? component.motion;
    final reduced = rawReduceMotionOf(context);
    final stateTime = own == null
        ? motion.state
        : reduced
        ? Duration.zero
        : RawMotion.durationOf(own, effects: true);
    final stateCurve = own == null
        ? motion.stateCurve
        : RawMotion.curveOf(own, effects: true);
    final alignment = style?.alignment ?? component.alignment;
    final background = style?.backgroundBuilder ?? component.backgroundBuilder;
    final foreground = style?.foregroundBuilder ?? component.foregroundBuilder;
    final given =
        slot((s) => s.padding) ??
        theme.density.apply(padding, Directionality.of(context));
    final EdgeInsetsGeometry spacing;
    if (inBox == 0) {
      spacing = given;
    } else {
      final g = given.resolve(Directionality.of(context));
      double less(double v) => (v - inBox).clamp(0.0, double.infinity);
      spacing = EdgeInsets.fromLTRB(
        less(g.left),
        less(g.top),
        less(g.right),
        less(g.bottom),
      );
    }
    final textStyle = theme.textTheme.body
        .merge(slot((s) => s.textStyle))
        .copyWith(color: ink);
    // Cache only while a decoration changes. Once it settles, paint on the
    // parent's current grid rather than retaining old snapped coordinates.
    // Chisel's raised bevel lights its top and leading rows white: a check
    // that reads a custom paint over white would start the face a row late.
    // A sunken one (a chosen chip) starts with its shade row, by night barely
    // off the window's grey: read from its pixels it started a row late too.
    // The box is the face, as the eye sees it on the grey ground. Buttons
    // only: a raised surface or window holds items the checks read inside it.
    final raisedChisel =
        chisel && bevel && scale == RetroDesktopSurfaceScale.button;
    final face = TweenAnimationBuilder<OutlinedBorder>(
      tween: _OutlineTween(begin: shape, end: shape),
      duration: stateTime,
      curve: stateCurve,
      builder: (context, outline, _) => _decorate(
        context,
        outline,
        overlay,
        fill,
        ink,
        ConstrainedBox(
          constraints: sizes,
          child: TweenAnimationBuilder<Decoration?>(
            duration: stateTime,
            curve: stateCurve,
            tween: DecorationTween(
              end: ShapeDecoration(
                color: fill,
                shape: outline.copyWith(side: BorderSide.none),
              ),
            ),
            builder: (context, decoration, child) =>
                TweenAnimationBuilder<Decoration?>(
                  duration: stateTime,
                  curve: stateCurve,
                  tween: DecorationTween(
                    end: ShapeDecoration(
                      color: overlay ?? const Color(0x00000000),
                      shape: outline.copyWith(side: BorderSide.none),
                    ),
                  ),
                  builder: (context, foreground, child) => _MotionPaintBoundary(
                    active:
                        outline != shape ||
                        decoration !=
                            ShapeDecoration(
                              color: fill,
                              shape: outline.copyWith(side: BorderSide.none),
                            ) ||
                        foreground !=
                            ShapeDecoration(
                              color: overlay ?? const Color(0x00000000),
                              shape: outline.copyWith(side: BorderSide.none),
                            ),
                    child: RetroDesktopPixelPaint(
                      painter: _SurfacePainter(
                        decoration! as ShapeDecoration,
                        Directionality.of(context),
                      ),
                      child: RetroDesktopPixelPaint(
                        foreground: true,
                        painter: _SurfacePainter(
                          foreground! as ShapeDecoration,
                          Directionality.of(context),
                        ),
                        child: child,
                      ),
                    ),
                  ),
                  child: child,
                ),
            child: RetroDesktopPixelPaint(
              foreground: true,
              painter: _BevelPainter(
                outline,
                _bevelWidth(theme),
                down || sunken
                    ? (bevelTint?.shade ?? c.bevelDark)
                    : (bevelTint?.light ?? c.bevelLight),
                down || sunken
                    ? (bevelTint?.light ?? c.bevelLight)
                    : (bevelTint?.shade ?? c.bevelDark),
                Directionality.of(context),
                dashed,
                openBottom: openBottom,
                openDepth: openDepth,
                chisel: bevel ? chiselEdge : null,
                keepSide: keepSide || !bevel,
                // By night a raised part's line is lifted off the graphite on its lit sides only, the top and the
                // start, and falls to the frame's black below and toward the end: a light line all round read as a
                // glow, not a part lit from the top start. Pressed, it turns in with the bevel: black above and toward
                // the start, lit below and toward the end (a light line all round read as the plate going flat, not
                // in).
                outlineShade:
                    c.brightness == Brightness.dark &&
                        !chisel &&
                        bevel &&
                        !sunken &&
                        !keepSide
                    ? c.outline
                    : null,
                outlineIn: down,
              ),
              child: Padding(
                padding: outline.dimensions.add(
                  EdgeInsets.all(_bevelWidth(theme)),
                ),
                // Content is clipped inside the rim, concentric with the
                // outline: a fill flush with it (a header, a selected row)
                // takes the face's inner corners rather than square ones.
                child: ClipPath(
                  clipper: ShapeBorderClipper(
                    shape: RetroDesktopShapes.inset(
                      outline.copyWith(side: BorderSide.none),
                      outline.dimensions
                              .resolve(Directionality.of(context))
                              .left +
                          (_bevelWidth(theme)),
                      textDirection: Directionality.of(context),
                    ),
                    textDirection: Directionality.of(context),
                  ),
                  child: _behind(
                    context,
                    background,
                    Padding(
                      padding: spacing,
                      child: Transform.translate(
                        // Away from the light: down and toward the end.
                        offset: moves
                            ? retroDesktopFall(Directionality.of(context), 1, 1)
                            : Offset.zero,
                        child: DefaultTextStyle.merge(
                          style: textStyle,
                          child: IconTheme.merge(
                            data: IconThemeData(
                              color: slot((s) => s.iconColor) ?? ink,
                              size: slot((s) => s.iconSize) ?? 18,
                            ),
                            child: RetroDesktopInnerOutline(
                              outline: _inner(context, outline, spacing),
                              child: _content(context, alignment, foreground),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final drawn = raisedChisel ? RetroDesktopFaceBounds(child: face) : face;
    // A style's cursor stands over the press's own.
    final cursor = slot((s) => s.mouseCursor);
    return cursor == null ? drawn : MouseRegion(cursor: cursor, child: drawn);
  }

  // The bevel's width: the look's, times a style's depth (0 flat), on whole pixels.
  double _bevelWidth(RetroDesktopThemeData theme) {
    if (!bevel) return 0;
    final width = retroDesktopBevelWidth(theme);
    final depth = RetroDesktopStyle.first(
      [style, component],
      (s) => s.depth,
      states,
    );
    return depth == null ? width : (width * depth).roundToDouble();
  }

  // The content: a style's foreground builder round it, at a style's alignment.
  Widget _content(
    BuildContext context,
    AlignmentGeometry? alignment,
    RawStyleWidgetBuilder? foreground,
  ) {
    final content = foreground == null
        ? child
        : foreground(context, states, child);
    return alignment == null
        ? content
        : Align(
            alignment: alignment,
            widthFactor: 1,
            heightFactor: 1,
            child: content,
          );
  }

  // [inside] with a style's background builder under it, in the face's clip.
  Widget _behind(
    BuildContext context,
    RawStyleWidgetBuilder? background,
    Widget inside,
  ) => background == null ? inside : background(context, states, inside);

  // The outline that content flush with this face's padding meets: the face's
  // own, inset by its rim, bevel and the least of its padding (concentric).
  OutlinedBorder _inner(
    BuildContext context,
    OutlinedBorder outline,
    EdgeInsetsGeometry spacing,
  ) {
    final pad = spacing.resolve(Directionality.of(context));
    final least = [
      pad.left,
      pad.top,
      pad.right,
      pad.bottom,
    ].reduce((a, b) => a < b ? a : b);
    return RetroDesktopShapes.inset(
      outline,
      outline.side.strokeInset +
          _bevelWidth(RetroDesktopTheme.of(context)) +
          least,
      textDirection: Directionality.of(context),
    );
  }

  // The face's shadow, its default ring and its focus ring all take the
  // resolved outline, concentric: the default ring outside the face, the
  // focus ring outside that (or, in Chisel, dotted inside the face). Hover
  // draws nothing unless a component theme gives the hovered state an overlay.
  Widget _decorate(
    BuildContext context,
    OutlinedBorder outline,
    Color? overlay,
    Color fill,
    Color ink,
    Widget face,
  ) {
    final theme = RetroDesktopTheme.of(context);
    final plain = outline.copyWith(side: BorderSide.none);
    final claim = RetroDesktopHighlightClaim.maybeOf(context);
    final owns = claim?.claim(context, states) ?? false;
    // The PC drew no soft shadows: Chisel's raised parts stand on their bevel.
    // A shadow falls away from the light: to the end, down and to the left
    // right to left.
    // A style's shadows draw as given, in either appearance, in place of the face's own.
    final given = RetroDesktopStyle.first(
      [style, component],
      (s) => s.shadows,
      states,
    );
    if (given != null) {
      if (given.isNotEmpty) {
        face = DecoratedBox(
          decoration: ShapeDecoration(shape: plain, shadows: given),
          child: face,
        );
      }
    } else if (shadows != null && shadows!.isNotEmpty && !theme.chisel) {
      final direction = Directionality.of(context);
      face = DecoratedBox(
        decoration: ShapeDecoration(
          shape: plain,
          shadows: [
            for (final s in shadows!)
              BoxShadow(
                color: s.color,
                offset: retroDesktopFall(direction, s.offset.dx, s.offset.dy),
                blurRadius: s.blurRadius,
                spreadRadius: s.spreadRadius,
                blurStyle: s.blurStyle,
              ),
          ],
        ),
        child: face,
      );
    }
    final ring = defaultRing ? retroDesktopDefaultRingExtent(theme) : 0.0;
    if (ring > 0) {
      face = RetroDesktopPixelPaint(
        foreground: true,
        painter: _DefaultRingPainter(
          plain,
          ring,
          theme.chisel ? 0 : 1,
          ringColor ??
              (theme.colors.brightness == Brightness.dark
                  ? theme.colors.control
                  : theme.colors.outline),
          Directionality.of(context),
        ),
        child: face,
      );
      // In the box: the ring's outer edge is the box's.
      if (ringInBox) {
        face = Padding(padding: EdgeInsets.all(ring), child: face);
      }
    }
    if (!owns) return face;
    return RetroDesktopHighlight(
      shape: plain,
      focused: states.contains(WidgetState.focused),
      inside: ringInside,
      beyond: ringInBox ? 0 : ring,
      // Chisel's dots, and a ring inside a face of its own colour, take the
      // label's colour so they show.
      insideColor: theme.focus.dotted || fill == theme.focus.color ? ink : null,
      child: face,
    );
  }
}

/// The default button's ring, [extent] outside its surface: [gap] clear, then the
/// ring, concentric with the surface (its radius the surface's plus the distance).
/// On the device's grid like the surface, so both its sides are as crisp.
class _DefaultRingPainter extends RetroDesktopPixelPainter {
  const _DefaultRingPainter(
    this.shape,
    this.extent,
    this.gap,
    this.color,
    this.direction,
  );
  final OutlinedBorder shape;
  final double extent, gap;
  final Color color;
  final TextDirection direction;
  @override
  void paint(RetroDesktopPixelGrid px, Size size) {
    final rect = px.snap(Offset.zero & size);
    final clear = px.extent(gap);
    RetroDesktopShapes.outset(shape, clear, textDirection: direction)
        .copyWith(
          side: BorderSide(
            color: color,
            width: px.extent(extent) - clear,
            strokeAlign: BorderSide.strokeAlignOutside,
          ),
        )
        .paint(px.canvas, rect.inflate(clear), textDirection: direction);
  }

  @override
  bool shouldRepaint(_DefaultRingPainter old) =>
      shape != old.shape ||
      extent != old.extent ||
      gap != old.gap ||
      color != old.color ||
      direction != old.direction;
}

// Toggling a render property keeps fields/focus alive while releasing a cached
// face after its animation. A moving settled face then repaints on the new grid.
class _MotionPaintBoundary extends SingleChildRenderObjectWidget {
  const _MotionPaintBoundary({required this.active, required super.child});
  final bool active;
  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMotionPaintBoundary(active);
  @override
  void updateRenderObject(
    BuildContext context,
    _RenderMotionPaintBoundary renderObject,
  ) {
    renderObject.active = active;
  }
}

class _RenderMotionPaintBoundary extends RenderProxyBox {
  _RenderMotionPaintBoundary(this._active);
  bool _active;
  set active(bool value) {
    if (_active == value) return;
    _active = value;
    markNeedsCompositingBitsUpdate();
    markNeedsPaint();
  }

  @override
  bool get isRepaintBoundary => _active;
}

class _OutlineTween extends Tween<OutlinedBorder> {
  _OutlineTween({required super.begin, required super.end});
  @override
  OutlinedBorder lerp(double t) => OutlinedBorder.lerp(begin, end, t)!;
}

OutlinedBorder _pixelOutline(OutlinedBorder outline, RetroDesktopPixelGrid px) {
  final side = outline.side.copyWith(width: px.extent(outline.side.width));
  return outline is RetroDesktopBorder
      ? outline.copyWith(side: side, cut: px.extent(outline.cut))
      : outline.copyWith(side: side);
}

class _SurfacePainter extends RetroDesktopPixelPainter {
  const _SurfacePainter(this.decoration, this.direction);
  final ShapeDecoration decoration;
  final TextDirection direction;
  @override
  void paint(RetroDesktopPixelGrid px, Size size) {
    final rect = px.snap(Offset.zero & size);
    final outline = _pixelOutline(decoration.shape as OutlinedBorder, px);
    final paint = Paint()..color = decoration.color ?? const Color(0xFFFFFFFF);
    if (decoration.gradient != null) {
      paint.shader = decoration.gradient!.createShader(
        rect,
        textDirection: direction,
      );
    }
    px.canvas.drawPath(
      outline.getOuterPath(rect, textDirection: direction),
      paint,
    );
  }

  @override
  bool shouldRepaint(_SurfacePainter old) =>
      decoration != old.decoration || direction != old.direction;
}

/// Both the outer edge and the inset bevel follow the supplied outline at the
/// current size. Platinum: the outline's own edge, then a one-step bevel.
/// Chisel ([chisel] set): two steps, the edge's width then the bevel's, each
/// light above and toward the start and dark below and toward the end; a coloured edge
/// ([keepSide]) stands in for the outer step.
class _BevelPainter extends RetroDesktopPixelPainter {
  const _BevelPainter(
    this.shape,
    this.width,
    this.light,
    this.shade,
    this.direction,
    this.dashed, {
    this.openBottom = false,
    this.openDepth = 0,
    this.chisel,
    this.keepSide = true,
    this.outlineShade,
    this.outlineIn = false,
  });
  final double openDepth;
  final OutlinedBorder shape;

  // The outline's colour where it faces down and toward the end; null: its own all round.
  final Color? outlineShade;

  // Turned in, as the part is pressed: [outlineShade] where the outline faces up and toward the start, its own colour
  // down and toward the end.
  final bool outlineIn;
  final double width;
  final Color light, shade;
  final TextDirection direction;
  final bool dashed, openBottom, keepSide;
  final ({
    Color outerLight,
    Color outerShade,
    Color innerLight,
    Color innerShade,
  })?
  chisel;

  // One step of a bevel: the band between [outer] and [inner], light where it
  // faces up and toward the start, shade where it faces down and toward the end.
  void _step(
    RetroDesktopPixelGrid px,
    Path outer,
    Path inner,
    double width,
    Color light,
    Color shade,
  ) => retroDesktopBevelStep(
    px.canvas,
    outer,
    inner,
    px.fall(width, width),
    light,
    shade,
  );

  @override
  void paint(RetroDesktopPixelGrid px, Size size) {
    final canvas = px.canvas;
    final rect = px.snap(Offset.zero & size);
    final shape = _pixelOutline(this.shape, px);
    final width = px.extent(this.width);
    if (rect.isEmpty) return;
    if (openBottom) {
      canvas.save();
      final outer = rect.inflate(shape.side.strokeOutset);
      final inset = shape.side.strokeInset;
      final notch = Rect.fromLTRB(
        rect.left + inset,
        (rect.bottom - inset - width).clamp(rect.top, rect.bottom),
        rect.right - inset,
        outer.bottom,
      );
      // Explicit contours preserve the CanvasKit path-hole repair.
      canvas.clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(outer)
          ..addRect(notch),
        doAntiAlias: false,
      );
    }
    // Below the panel's rule the open tab's sides stop: its outline at the
    // rule, its bevel one row lower, where it meets the panel's own (they had
    // run on past both, a dark stub at one corner, a broken light at the other).
    void stopAt(double above) {
      canvas.save();
      canvas.clipRect(
        Rect.fromLTRB(
          rect.left - size.width,
          rect.top - size.height,
          rect.right + size.width,
          rect.bottom - above,
        ),
      );
    }

    final stopping = openBottom && openDepth > 0;
    try {
      final edge = chisel;
      if (stopping) stopAt(openDepth);
      if (dashed && shape.side.style != BorderStyle.none) {
        final line = Paint()
          ..color = shape.side.color
          ..strokeWidth = shape.side.width
          ..style = PaintingStyle.stroke
          ..isAntiAlias = false;
        final path = shape.getOuterPath(
          rect.deflate(shape.side.width / 2),
          textDirection: direction,
        );
        for (final contour in path.computeMetrics()) {
          for (var from = 2.0; from < contour.length; from += 4) {
            canvas.drawPath(
              contour.extractPath(from, (from + 2).clamp(0, contour.length)),
              line,
            );
          }
        }
      } else if (edge != null && !keepSide && shape.side.width > 0) {
        _step(
          px,
          shape.getOuterPath(rect, textDirection: direction),
          shape.getInnerPath(rect, textDirection: direction),
          shape.side.strokeInset,
          edge.outerLight,
          edge.outerShade,
        );
      } else if (outlineShade case final below?
          when shape.side.width > 0 && shape.side.style != BorderStyle.none) {
        _step(
          px,
          shape.getOuterPath(rect, textDirection: direction),
          shape.getInnerPath(rect, textDirection: direction),
          shape.side.strokeInset,
          outlineIn ? below : shape.side.color,
          outlineIn ? shape.side.color : below,
        );
      } else {
        shape.paint(canvas, rect, textDirection: direction);
      }
      if (stopping) canvas.restore();
      if (width <= 0) return;
      if (stopping) stopAt(openDepth > width ? openDepth - width : 0);
      _step(
        px,
        shape.getInnerPath(rect, textDirection: direction),
        shape
            .copyWith(side: BorderSide(width: shape.side.strokeInset + width))
            .getInnerPath(rect, textDirection: direction),
        width,
        edge?.innerLight ?? light,
        edge?.innerShade ?? shade,
      );
      if (stopping) canvas.restore();
    } finally {
      if (openBottom) canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_BevelPainter old) =>
      shape != old.shape ||
      width != old.width ||
      light != old.light ||
      shade != old.shade ||
      direction != old.direction ||
      dashed != old.dashed ||
      openBottom != old.openBottom ||
      openDepth != old.openDepth ||
      chisel != old.chisel ||
      keepSide != old.keepSide ||
      outlineShade != old.outlineShade ||
      outlineIn != old.outlineIn;
}

/// Chisel's drop button at the end of a field with a list behind it (the
/// select's, the combo box's): a bevelled grey square holding a down arrow,
/// pushed in while [down].
class RetroDesktopArrowButtonPainter extends RetroDesktopPixelPainter {
  /// Creates a [RetroDesktopArrowButtonPainter].
  const RetroDesktopArrowButtonPainter(
    this.colors,
    this.down,
    this.outer,
    this.inner,
  );

  /// The theme's colours.
  final RetroDesktopColors colors;

  /// Whether the button is held.
  final bool down;

  /// The bevel's outer stroke.
  final double outer;

  /// The bevel's inner stroke.
  final double inner;
  @override
  void paint(RetroDesktopPixelGrid px, Size size) {
    final rect = px.snap(Offset.zero & size);
    if (rect.isEmpty) return;
    px.canvas.drawRect(rect, Paint()..color = colors.platinum);
    retroDesktopPaintChiselRect(
      px.canvas,
      rect,
      retroDesktopChiselEdge(colors, pressed: down),
      outer: px.extent(outer),
      inner: px.extent(inner),
      litFromRight: px.litFromRight,
    );
    // Held, the arrow sinks a pixel away from the light, as a held button's
    // words do. Right to left it is drawn as the mirror, its odd width's
    // middle pixel too.
    px.lit(rect, () {
      final shift = down ? px.fall(1, 1) : Offset.zero;
      final w = 7.0, h = 4.0;
      final x = (rect.center.dx - w / 2).roundToDouble() + shift.dx;
      final y = (rect.center.dy - h / 2).roundToDouble() + shift.dy;
      px.canvas.drawPath(
        Path()..addPolygon([
          Offset(x, y),
          Offset(x + w, y),
          Offset(x + w / 2, y + h),
        ], true),
        Paint()..color = colors.text,
      );
    });
  }

  @override
  bool shouldRepaint(RetroDesktopArrowButtonPainter old) =>
      colors != old.colors ||
      down != old.down ||
      outer != old.outer ||
      inner != old.inner;
}

/// A step [across] and [down] away from a light at the top start of [direction]:
/// down and toward the end. A held surface's text sinks by (1, 1), a raised part's
/// shadow falls by (2, 2): to the right left to right, to the left right to left.
Offset retroDesktopFall(TextDirection direction, double across, double down) =>
    Offset(direction == TextDirection.rtl ? -across : across, down);

/// One step of a bevel: the band between [outer] and [inner], [light] where it
/// faces the light (the band less [outer] moved by [width]), [shade] where it
/// faces away. [width] steps away from the light: down and toward the end, as
/// [RetroDesktopPixelGrid.fall] or [retroDesktopFall] gives it (to the right
/// left to right, to the left right to left). A turned-in well passes [light]
/// and [shade] the other way round.
void retroDesktopBevelStep(
  Canvas canvas,
  Path outer,
  Path inner,
  Offset width,
  Color light,
  Color shade,
) {
  // Keep the hole explicit. CanvasKit's path-operation result can carry a
  // different winding rule; restoring the input rule fills that hole and
  // paints the foreground bevel over the entire child on the web.
  final band = Path()
    ..fillType = PathFillType.evenOdd
    ..addPath(outer, Offset.zero)
    ..addPath(inner, Offset.zero);
  canvas.save();
  canvas.clipPath(band);
  canvas.drawPath(
    band,
    Paint()
      ..color = shade
      ..isAntiAlias = false,
  );
  canvas.drawPath(
    // This difference has no hole, so it keeps the input winding rule.
    // Preserve its exact edge coverage at fractional layout positions.
    Path.combine(PathOperation.difference, outer, outer.shift(width)),
    Paint()
      ..color = light
      ..isAntiAlias = false,
  );
  canvas.restore();
}

/// A part with no surface of its own, styled: [style] over [component] (its part theme), resolved for [states]. The fill
/// and the side draw behind it in the shape given (the small shape when none is), the padding stands round it, its box
/// takes the minimum, maximum and fixed sizes as a button's does ([retroDesktopStyleSizes]), and its text and glyphs
/// that set no colour of their own take the foreground, the text style and the icon size. A part that sizes its own marks
/// by the style (a rating's stars, a step bar's steps) passes [sized] false, and its box is left to them. Untouched
/// (every slot null) it is [child] as it was.
///
/// [style] reads only `fill`, `foreground`, `iconColor`, `side`, `shape`,
/// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
/// `fixedSize`, `textStyle` and `iconSize`.
///
/// ```dart
/// retroDesktopPartStyled(context, component: RetroDesktopTheme.of(context).ratingTheme, child: const Text('5'))
/// ```
Widget retroDesktopPartStyled(
  BuildContext context, {
  required RetroDesktopStyle component,
  RetroDesktopStyle? style,
  Set<WidgetState> states = const {},
  bool sized = true,
  required Widget child,
}) {
  T? slot<T>(WidgetStateProperty<T?>? Function(RetroDesktopStyle) get) =>
      RetroDesktopStyle.first([style, component], get, states);
  final fill = slot((s) => s.backgroundColor);
  final side = slot((s) => s.side);
  final ink = slot((s) => s.foregroundColor);
  final iconInk = slot((s) => s.iconColor) ?? ink;
  final text = slot((s) => s.textStyle);
  final iconSize = slot((s) => s.iconSize);
  final padding = slot((s) => s.padding);
  final sizes = sized
      ? retroDesktopStyleSizes([style, component], states)
      : const BoxConstraints();
  var out = child;
  if (text != null || ink != null) {
    out = DefaultTextStyle.merge(
      style: (text ?? const TextStyle()).copyWith(color: ink),
      child: out,
    );
  }
  if (iconInk != null || iconSize != null) {
    out = IconTheme.merge(
      data: IconThemeData(color: iconInk, size: iconSize),
      child: out,
    );
  }
  if (padding != null) out = Padding(padding: padding, child: out);
  if (sizes != const BoxConstraints()) {
    out = ConstrainedBox(constraints: sizes, child: out);
  }
  if (fill != null || side != null) {
    final t = RetroDesktopTheme.of(context);
    final shape = t.shapes.styled(
      slot((s) => s.shape),
      t.shapes.small,
      radius: slot((s) => s.borderRadius),
      corners: slot((s) => s.corners),
      textDirection: Directionality.of(context),
    );
    out = DecoratedBox(
      decoration: ShapeDecoration(
        color: fill,
        shape: shape.copyWith(side: side ?? shape.side),
      ),
      child: out,
    );
  }
  return out;
}

/// The box [layers]' sizes give a part, as ButtonStyle holds them: at least the minimum size ([least] where no layer
/// sets one), at most the maximum size, and a fixed side exactly that size, held between the two. A side a size leaves
/// infinite stays free (`Size.fromHeight(32)` fixes the height alone).
///
/// ```dart
/// ConstrainedBox(constraints: retroDesktopStyleSizes([style, theme.tagTheme], const {}), child: face)
/// ```
BoxConstraints retroDesktopStyleSizes(
  List<RetroDesktopStyle?> layers,
  Set<WidgetState> states, {
  Size least = Size.zero,
}) {
  final minimum =
      RetroDesktopStyle.first(layers, (s) => s.minimumSize, states) ?? least;
  final most =
      RetroDesktopStyle.first(layers, (s) => s.maximumSize, states) ??
      Size.infinite;
  var sizes = BoxConstraints(
    minWidth: minimum.width,
    minHeight: minimum.height,
    maxWidth: math.max(minimum.width, most.width),
    maxHeight: math.max(minimum.height, most.height),
  );
  final fixed = RetroDesktopStyle.first(layers, (s) => s.fixedSize, states);
  if (fixed != null) {
    final held = sizes.constrain(fixed);
    if (fixed.width.isFinite) {
      sizes = sizes.copyWith(minWidth: held.width, maxWidth: held.width);
    }
    if (fixed.height.isFinite) {
      sizes = sizes.copyWith(minHeight: held.height, maxHeight: held.height);
    }
  }
  return sizes;
}

/// Whether [layers] set a shape of their own (a shape, a radius or corners). A mark the look draws round (a radio's dot)
/// then follows the surface's own outline inward, concentric with it.
///
/// ```dart
/// retroDesktopShapeSet([style, theme.radioTheme], states)
/// ```
bool retroDesktopShapeSet(
  List<RetroDesktopStyle?> layers,
  Set<WidgetState> states,
) =>
    RetroDesktopStyle.first(layers, (s) => s.shape, states) != null ||
    RetroDesktopStyle.first(layers, (s) => s.borderRadius, states) != null ||
    RetroDesktopStyle.first(layers, (s) => s.corners, states) != null;

/// The size a part the look draws at [own] takes under [layers]' sizes: a fixed side that size, a free one [own], each
/// held between the minimum and the maximum size. With no size set it is [own].
///
/// ```dart
/// SizedBox.fromSize(size: retroDesktopStyleBox([style, theme.radioTheme], states, const Size.square(18)))
/// ```
Size retroDesktopStyleBox(
  List<RetroDesktopStyle?> layers,
  Set<WidgetState> states,
  Size own,
) => retroDesktopStyleSizes(layers, states).constrain(own);
