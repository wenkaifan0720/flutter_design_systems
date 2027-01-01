import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/rendering.dart';
import 'package:ui_core/ui_core.dart' show RawMotion, rawReduceMotionOf;
import 'package:ui_core/ui_core.dart' show RawStyleWidgetBuilder;

import '../behavior.dart';
import '../merge.dart';
import '../component_themes.dart';
import '../glyphs.dart';
import '../theme.dart';
import '../pixels.dart';
import '../press.dart';
import '../row_ground.dart';
import '../shapes.dart';
import '../tokens.dart';
import 'box_step.dart';
import 'glyph.dart';
import 'shape_clip.dart';
import 'words.dart';
import 'face_bounds.dart';

/// What kind of surface it is; it decides the corners.
enum RetroDesktopSurfaceScale {
  /// A field, a checkbox or another small control.
  control,

  /// A button or a chip.
  button,

  /// A card or a panel.
  surface,

  /// A window.
  window,

  /// A small mark, such as the picture of a person.
  mark,
}

/// Gives rows the corners of what they are in, for a panel of your own with round corners.
///
/// The first and the last row then follow its corners. A [RetroDesktopMerge] turns that off for a row.
///
/// ```dart
/// RetroDesktopInnerOutline(
///   outline: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(6))),
///   child: RetroDesktopListTile(title: const Text('Inbox')),
/// )
/// ```
///
/// {@category Theme}
class RetroDesktopInnerOutline extends InheritedWidget {
  /// Gives [outline] to the rows in [child].
  const RetroDesktopInnerOutline({
    super.key,
    required this.outline,
    required super.child,
  });

  /// The outline inside the panel, without its border and its space.
  final OutlinedBorder outline;

  /// The nearest one, or null.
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

/// Tells a row whether it is the first or the last of its group, whose corners it then takes.
///
/// {@category Theme}
class RetroDesktopRowPlace extends InheritedWidget {
  /// Tells it to the rows below.
  const RetroDesktopRowPlace({
    super.key,
    required this.first,
    required this.last,
    required super.child,
  });

  /// Whether it is the first row.
  final bool first;

  /// Whether it is the last row.
  final bool last;

  /// The nearest one, or null.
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

/// The outline of a row in its group. One of the type [kind] is square if it doesn't adapt to its group.
OutlinedBorder retroDesktopRowShape(BuildContext context, {Type? kind}) {
  final place = RetroDesktopRowPlace.maybeOf(context);
  return retroDesktopEdgeShape(
    context,
    top: place?.first ?? true,
    bottom: place?.last ?? true,
    kind: kind,
  );
}

/// The outline of something that is [inset] inside a panel and touches its [top] or its [bottom].
OutlinedBorder retroDesktopEdgeShape(
  BuildContext context, {
  required bool top,
  required bool bottom,
  double inset = 0,
  Type? kind,
}) {
  final found =
      kind != null &&
          RetroDesktopMerge.resolve(context, kind: kind) ==
              RetroDesktopMerge.separate
      ? null
      : RetroDesktopInnerOutline.maybeOf(context);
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
  final family = inner ?? RetroDesktopTheme.of(context).shapes.medium;
  return family is RetroDesktopBorder
      ? const RetroDesktopBorder.square()
      : const RoundedRectangleBorder();
}

/// Draws the background, the outline and the edges of a component in the theme's appearance.
///
/// [openBottom] joins the open tab to its panel, which it reaches into by [openDepth]. [defaultRing] adds the ring of
/// the main button, inside its space with [ringInBox] and in [ringColor].
///
/// [style] doesn't use `tapTargetSize`.
Widget retroDesktopSurface({
  required Widget child,
  required Set<WidgetState> states,
  required RetroDesktopStyle component,
  RetroDesktopStyle? style,
  RetroDesktopSurfaceScale scale = RetroDesktopSurfaceScale.control,
  bool sunken = false,
  Color? line,
  bool bevel = true,
  bool dashed = false,
  bool openBottom = false,
  double openDepth = 0,
  bool openAtStart = false,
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
  line: line,
  bevel: bevel,
  dashed: dashed,
  openBottom: openBottom,
  openDepth: openDepth,
  openAtStart: openAtStart,
  ringInside: ringInside,
  defaultRing: defaultRing,
  ringInBox: ringInBox,
  bevelTint: bevelTint,
  gradient: gradient,
  flat: flat,
  shadows: shadows,
  child: child,
);

/// The text under a field: help, or an error with its icon.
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

/// The [error] under a control, with the space above it.
Widget retroDesktopErrorLine(BuildContext context, Widget error) => Padding(
  padding: const EdgeInsets.only(top: RetroDesktopSpacing.s6),
  child: retroDesktopFieldNote(
    retroDesktopThemeHere(context),
    error,
    error: true,
  ),
);

/// The heavier outline of a field that is wrong. It is drawn only while [on].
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

/// The background of a checkbox or a radio button that is held, in the Chisel appearance.
Color retroDesktopChiselHeldBox(RetroDesktopColors c) =>
    c.brightness == Brightness.dark ? c.platinumLight : c.platinum;

/// The colour in the middle of [gradient].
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

/// A button with only an icon inside a field, such as the one that shows a password.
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

/// The outline of a component with [style] and the style of the theme, or [own] if neither has one.
OutlinedBorder retroDesktopOutlineOf(
  BuildContext context, {
  required OutlinedBorder own,
  RetroDesktopStyle? style,
  RetroDesktopStyle? component,
  Set<WidgetState> states = const {},
}) {
  T? slot<T>(WidgetStateProperty<T?>? Function(RetroDesktopStyle) get) =>
      RetroDesktopStyle.first([style, component], get, states);
  return RetroDesktopTheme.of(context).shapes.styled(
    slot((s) => s.shape),
    own,
    radius: slot((s) => s.borderRadius),
    corners: slot((s) => s.corners),
    textDirection: Directionality.of(context),
  );
}

/// How wide the outline and the edges of a panel are together.
double retroDesktopEdgeWidth(RetroDesktopThemeData t) =>
    t.strokes.regular + retroDesktopBevelWidth(t);

/// How wide the edges of a raised component are.
double retroDesktopBevelWidth(RetroDesktopThemeData t) =>
    t.strokes.hairline * t.bevel.depth;

/// A focus ring inside a component that touches its neighbours, such as a tab.
Widget retroDesktopJoinedRing({
  required OutlinedBorder shape,
  required Widget child,
  bool? focused,
  double outlineWidth = 0,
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
    final inset = t.focus.inside ? 0.0 : (outlineWidth);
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

/// The height of a button, for everything that is in a row with one.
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

/// The height of a small button.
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

/// How far the ring of the main button is outside of it.
double retroDesktopDefaultRingExtent(RetroDesktopThemeData t) =>
    t.chisel ? t.strokes.hairline : 1 + 2 * t.strokes.regular;

/// Paints the two light and the two dark edges of a square box in the Chisel appearance.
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

/// The outline of an empty checkbox or radio button, where it would be hard to see without one; otherwise null.
Color? retroDesktopChoiceLine(BuildContext context, {bool round = false}) {
  final t = RetroDesktopTheme.of(context), c = t.colors;
  if (c.brightness == Brightness.dark) {
    return round ? Color.lerp(c.control, c.text, .5) : c.control;
  }
  final ground = t.chisel
      ? RetroDesktopRowGround.maybeOf(context)?.color
      : null;
  if (ground == null) return null;
  final light = c.bevelLight.computeLuminance() + .05;
  return light / (ground.computeLuminance() + .05) < 1.2 ? c.bevelDark : null;
}

/// The colours of the edges in the Chisel appearance: raised, set in or pressed.
({Color outerLight, Color outerShade, Color innerLight, Color innerShade})
retroDesktopChiselEdge(
  RetroDesktopColors c, {
  bool sunken = false,
  bool pressed = false,
  Color? line,
}) {
  // In dark mode hi sits barely above the grey, and a Chisel button read
  // as a flat slab; its light step leans halfway to the control line instead.
  final light =
      line ??
      (c.brightness == Brightness.dark
          ? Color.lerp(c.bevelLight, c.control, .5)!
          : c.bevelLight);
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
    this.line,
    required this.bevel,
    required this.dashed,
    required this.openBottom,
    required this.ringInside,
    required this.defaultRing,
    required this.ringInBox,
    this.openDepth = 0,
    this.openAtStart = false,
    this.style,
    this.gradient,
    this.flat,
    this.shadows,
    this.bevelTint,
    this.ringColor,
  });
  // The default ring's ink in place of the frame's (a quiet one in a window behind).
  final Color? ringColor;
  // The line round an empty box to choose with, in place of the theme's.
  final Color? line;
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
  final bool sunken, bevel, dashed, openBottom, openAtStart, ringInside;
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
    // With no fill of its own it lies on what is under it, and so do its words.
    final ink =
        slot((s) => s.foregroundColor) ??
        (selected
            ? c.onHighlight
            : fill.a == 0
            ? retroDesktopThemeHere(context).colors.text
            : c.text);
    final overlay = slot((s) => s.overlayColor);
    final edge = slot((s) => s.sideColor);
    final side =
        slot((s) => s.side) ??
        BorderSide(
          color: edge ?? line ?? c.control,
          width: theme.strokes.regular,
        );
    // A coloured edge (an error, an app's own) stands in for Chisel's outer step.
    final chiselEdge = !chisel
        ? null
        : retroDesktopChiselEdge(
            c,
            sunken: sunken,
            pressed: down && !sunken,
            line: line,
          );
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
    // What the ring needs beyond the padding, from the room over and under the words.
    var beyond = EdgeInsets.zero;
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
      beyond = EdgeInsets.only(
        top: math.max(0, inBox - g.top),
        bottom: math.max(0, inBox - g.bottom),
      );
    }
    final textStyle = theme.textTheme.body
        .merge(slot((s) => s.textStyle))
        .copyWith(color: ink);
    // Cache only while a decoration changes. Once it settles, paint on the
    // parent's current grid rather than retaining old snapped coordinates.
    // Chisel's raised bevel lights its top and leading rows white: a check
    // that reads a custom paint over white would start the face a row late.
    // A sunken one (a chosen chip) starts with its shade row, in dark mode barely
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
                openAtStart: openAtStart,
                chisel: bevel ? chiselEdge : null,
                keepSide: keepSide || !bevel,
                // In dark mode a raised part's line is lifted off the graphite on its lit sides only, the top and the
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
                child: RetroDesktopShapeClip(
                  shape: RetroDesktopShapes.inset(
                    outline.copyWith(side: BorderSide.none),
                    outline.dimensions
                            .resolve(Directionality.of(context))
                            .left +
                        (_bevelWidth(theme)),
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
                              child: inBox == 0
                                  ? _content(context, alignment, foreground)
                                  : _Under(
                                      beyond,
                                      child: _content(
                                        context,
                                        alignment,
                                        foreground,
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

// Its child, which reaches [by] past it: a line of words has room over and under
// its letters.
class _Under extends SingleChildRenderObjectWidget {
  const _Under(this.by, {required super.child});

  final EdgeInsets by;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderUnder(by);

  @override
  void updateRenderObject(BuildContext context, _RenderUnder renderObject) =>
      renderObject.by = by;
}

class _RenderUnder extends RenderShiftedBox {
  _RenderUnder(this._by) : super(null);

  EdgeInsets _by;
  set by(EdgeInsets value) {
    if (value == _by) return;
    _by = value;
    markNeedsLayout();
  }

  double _less(double height) => math.max(0, height - _by.vertical);

  @override
  double computeMinIntrinsicWidth(double height) =>
      child!.getMinIntrinsicWidth(height + _by.vertical);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      child!.getMaxIntrinsicWidth(height + _by.vertical);

  @override
  double computeMinIntrinsicHeight(double width) =>
      _less(child!.getMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _less(child!.getMaxIntrinsicHeight(width));

  BoxConstraints _room(BoxConstraints constraints) => constraints.copyWith(
    minHeight: constraints.minHeight + _by.vertical,
    maxHeight: constraints.maxHeight + _by.vertical,
  );

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final size = child!.getDryLayout(_room(constraints));
    return constraints.constrain(Size(size.width, _less(size.height)));
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => switch (child!.getDryBaseline(_room(constraints), baseline)) {
    final from? => from - _by.top,
    null => null,
  };

  @override
  void performLayout() {
    child!.layout(_room(constraints), parentUsesSize: true);
    size = constraints.constrain(
      Size(child!.size.width, _less(child!.size.height)),
    );
    (child!.parentData! as BoxParentData).offset = Offset(0, -_by.top);
  }
}

/// Paints the ring of the main button.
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

/// Paints the outline and the edges of a component.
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
    this.openAtStart = false,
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
  final bool dashed, openBottom, openAtStart, keepSide;
  final ({
    Color outerLight,
    Color outerShade,
    Color innerLight,
    Color innerShade,
  })?
  chisel;

  // One step of a bevel: the band from [from] to [to] inside [shape]'s edge in
  // [rect], light where it faces up and toward the start, shade where it faces
  // down and toward the end.
  void _step(
    RetroDesktopPixelGrid px,
    OutlinedBorder shape,
    Rect rect,
    double from,
    double to,
    Color light,
    Color shade,
  ) {
    if (retroDesktopIsBox(shape)) {
      retroDesktopBoxStep(
        px.canvas,
        rect.deflate(from),
        rect.deflate(to),
        litFromRight: px.litFromRight,
        light: light,
        shade: shade,
      );
      return;
    }
    Path at(double inset) => inset == 0
        ? shape.getOuterPath(rect, textDirection: direction)
        : (inset == shape.side.strokeInset
                  ? shape
                  : shape.copyWith(side: BorderSide(width: inset)))
              .getInnerPath(rect, textDirection: direction);
    retroDesktopBevelStep(
      px.canvas,
      at(from),
      at(to),
      px.fall(to - from, to - from),
      light,
      shade,
    );
  }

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
    // At the panel's own start the side is the panel's too, and goes on.
    void stopAt(double above) {
      canvas.save();
      final wide = Rect.fromLTRB(
        rect.left - size.width,
        rect.top - size.height,
        rect.right + size.width,
        rect.bottom - above,
      );
      if (!openAtStart) return canvas.clipRect(wide);
      final side = shape.side.strokeInset + width;
      canvas.clipPath(
        Path()
          ..addRect(wide)
          ..addRect(
            Rect.fromLTRB(
              direction == TextDirection.ltr ? wide.left : rect.right - side,
              wide.bottom,
              direction == TextDirection.ltr ? rect.left + side : wide.right,
              rect.bottom,
            ),
          ),
        doAntiAlias: false,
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
          shape,
          rect,
          0,
          shape.side.strokeInset,
          edge.outerLight,
          edge.outerShade,
        );
      } else if (outlineShade case final below?
          when shape.side.width > 0 && shape.side.style != BorderStyle.none) {
        _step(
          px,
          shape,
          rect,
          0,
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
        shape,
        rect,
        shape.side.strokeInset,
        shape.side.strokeInset + width,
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
      openAtStart != old.openAtStart ||
      chisel != old.chisel ||
      keepSide != old.keepSide ||
      outlineShade != old.outlineShade ||
      outlineIn != old.outlineIn;
}

/// Paints the arrow button of a field that opens a list, in the Chisel appearance.
class RetroDesktopArrowButtonPainter extends RetroDesktopPixelPainter {
  /// A button in [colors].
  const RetroDesktopArrowButtonPainter(
    this.colors,
    this.down,
    this.outer,
    this.inner,
  );

  /// The colours.
  final RetroDesktopColors colors;

  /// Whether it is held.
  final bool down;

  /// The width of the outer edge.
  final double outer;

  /// The width of the inner edge.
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

/// An offset away from the light: [down], and [across] to the end.
Offset retroDesktopFall(TextDirection direction, double across, double down) =>
    Offset(direction == TextDirection.rtl ? -across : across, down);

/// Paints one light and one dark edge between [outer] and [inner].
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

/// Applies a style to a component that has no background of its own.
///
/// [style] uses only `backgroundColor`, `foregroundColor`, `iconColor`, `side`, `shape`, `borderRadius`, `corners`,
/// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle` and `iconSize`. [sized] is false for one that uses
/// the sizes itself.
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

/// The least and the greatest size that the styles [layers] give, with [least] where none sets a minimum.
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

/// Whether one of the styles [layers] sets an outline.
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

/// The size of something that is usually [own], with the styles [layers].
///
/// ```dart
/// SizedBox.fromSize(size: retroDesktopStyleBox([style, theme.radioTheme], states, const Size.square(18)))
/// ```
Size retroDesktopStyleBox(
  List<RetroDesktopStyle?> layers,
  Set<WidgetState> states,
  Size own,
) => retroDesktopStyleSizes(layers, states).constrain(own);
