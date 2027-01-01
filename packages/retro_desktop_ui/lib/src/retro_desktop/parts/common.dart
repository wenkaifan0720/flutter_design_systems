// Pieces several parts share: a raised panel, a lit row, a held segment, a bare editor and a sunken box. The parts
// library (retro_desktop_parts.dart) exports them, for an app's own parts and for a copied one.
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart'
    show GestureBinding, PointerDownEvent, PointerEvent, PointerHoverEvent;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart'
    show HardwareKeyboard, KeyDownEvent, KeyEvent;

import '../component_themes.dart';
import '../editing.dart';
import 'layout.dart' show RetroDesktopReach;
import '../pixels.dart';
import '../shapes.dart';
import '../theme.dart';
import 'box_step.dart';
import 'caps.dart';
import 'face.dart';
import '../tokens.dart';
import 'words.dart';
import '../row_ground.dart';

import 'package:ui_core/ui_core.dart';

/// Tells whether the last input came from the keyboard, so that a menu shows its focus only then.
abstract final class RetroDesktopLastInput {
  static bool _listening = false;
  static bool _byKey = false;

  /// Whether the last input was a key.
  static bool get byKey {
    listen();
    return _byKey;
  }

  /// Starts to follow the input. Calling it again does nothing.
  static void listen() {
    // The keyboard's handler goes in again each time, taken out first so it is never in twice: a test binding clears
    // the keyboard's handlers after each test, and a flag alone left every test after the first unheard.
    HardwareKeyboard.instance
      ..removeHandler(_onKey)
      ..addHandler(_onKey);
    if (_listening) return;
    _listening = true;
    GestureBinding.instance.pointerRouter.addGlobalRoute(_onPointer);
  }

  static bool _onKey(KeyEvent event) {
    if (event is KeyDownEvent) _byKey = true;
    return false;
  }

  static void _onPointer(PointerEvent event) {
    if (event is PointerDownEvent || event is PointerHoverEvent) {
      _byKey = false;
    }
  }
}

/// Whether a row of a menu is highlighted: the one with the focus after a key, and else the one under the mouse.
bool retroDesktopMenuRowHighlighted(
  Set<WidgetState> states, {
  required bool enabled,
}) =>
    enabled &&
    (RetroDesktopLastInput.byKey
        ? states.contains(WidgetState.focused)
        : states.contains(WidgetState.hovered));

/// The panel of a menu, a popover or a sheet. [style] doesn't use `tapTargetSize`.
Widget retroDesktopPanel(
  BuildContext context, {
  required Widget child,
  EdgeInsetsGeometry padding = const EdgeInsets.all(RetroDesktopSpacing.s4),
  RetroDesktopStyle? style,
  RetroDesktopStyle? component,
}) {
  final t = RetroDesktopTheme.of(context);
  return retroDesktopSurface(
    shadows: [
      BoxShadow(
        color: t.colors.shade.withValues(
          alpha: t.colors.brightness == Brightness.dark ? .95 : .8,
        ),
        offset: const Offset(2, 2),
      ),
    ],
    states: const {},
    component: (component ?? t.menuTheme).over(
      RetroDesktopStyle(
        backgroundColor: WidgetStatePropertyAll(t.colors.platinum),
      ),
    ),
    style: style,
    padding: padding,
    scale: RetroDesktopSurfaceScale.surface,
    child: child,
  );
}

/// The outline of a row in a panel.
OutlinedBorder retroDesktopItemShape(RetroDesktopThemeData t) =>
    RetroDesktopShapes.atLeast(
      RetroDesktopShapes.inset(
        t.shapes.medium,
        t.strokes.regular + t.strokes.hairline + 4 * t.density.horizontal,
      ),
      t.shapes.small,
    );

/// A row of a menu or a list, in the accent colour if [highlighted].
Widget retroDesktopHighlightRow(
  BuildContext context, {
  required Widget child,
  required bool highlighted,
  bool enabled = true,
  EdgeInsetsGeometry padding = const EdgeInsets.symmetric(
    horizontal: 12,
    vertical: 10,
  ),
  OutlinedBorder? shape,
}) {
  final t = RetroDesktopTheme.of(context);
  final c = t.colors;
  final ink = highlighted ? c.onHighlight : (enabled ? c.text : c.textTertiary);
  return DecoratedBox(
    decoration: ShapeDecoration(
      shape: shape ?? retroDesktopItemShape(t),
      color: highlighted ? c.highlight : null,
    ),
    child: DefaultTextStyle.merge(
      style: t.textTheme.body.copyWith(color: ink),
      child: IconTheme.merge(
        data: IconThemeData(color: ink, size: 16),
        // Under a finger a row reaches as far as a button does.
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: RetroDesktopReach.least(context),
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: 1,
            heightFactor: 1,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    ),
  );
}

/// The background of a segment that is held or chosen. Its label moves by a pixel, unless [sink] is false.
///
/// [outline] is that of the frame it is in, if the background must fit its corners.
Widget retroDesktopHeldWell(
  RetroDesktopThemeData t, {
  required bool held,
  required Widget child,
  double bleed = 0,
  OutlinedBorder? outline,
  EdgeInsets reach = EdgeInsets.zero,
  bool sink = true,
}) {
  final c = t.colors;
  if (!held) return child;
  final words = sink ? _Sink(child: child) : child;
  if (!t.chisel) {
    // On whole device pixels, as the frame round it is drawn: a ground at a fractional edge would leave a pale row
    // against the frame's bevel. Pressed in is in shadow, in dark mode too: dark mode's lighter grey sat within a
    // face's own top-to-bottom shading, so a held toggle read as not held. And its bevel turns in (the light from the
    // top start now falls on its bottom and end inner edges, the shade on its top and start): a darker ground alone
    // read as a tint, the chosen toggle the same as a held one beside a raised one. [bleed] carries it over the frame's
    // own bevel above and below, so the well meets the outline: inside that bevel the frame's light ran over the well's
    // shade (light, then dark, at its top).
    return RetroDesktopPixelPaint(
      foreground: true,
      painter: _TurnedInPainter(
        shade: c.bevelDarker,
        light: c.bevelLight,
        bleed: bleed,
        outline: outline,
        reach: reach,
      ),
      child: RetroDesktopPixelPaint(
        painter: _GroundPainter(
          // A palette whose shade is its words' own ink (one bit, in dark mode)
          // keeps the face's ground: the bevel turned in tells it, as in light mode,
          // and the words still read.
          switch (c.brightness == Brightness.dark
              ? c.bevelDark
              : c.platinumDark) {
            final shade when shade != c.text => shade,
            _ => c.platinumDark,
          },
          bleed: bleed,
          outline: outline,
          reach: reach,
        ),
        // The words sink a pixel with the face; the segment keeps its size.
        child: words,
      ),
    );
  }
  // The bevel on the grid the ground and the frame round it stand on: off it,
  // at a fractional height, a device pixel of ground showed between the
  // frame's rim and the bevel.
  return RetroDesktopPixelPaint(
    foreground: true,
    painter: _SunkenBevelPainter(c),
    child: RetroDesktopPixelPaint(
      painter: _GroundPainter(retroDesktopChiselHeldBox(c)),
      // The words sink a pixel; the segment keeps its size.
      child: words,
    ),
  );
}

/// Moves the focus to a row of a menu when the mouse moves over it.
class RetroDesktopPointerFocus extends StatelessWidget {
  /// Around the row [child].
  const RetroDesktopPointerFocus({
    super.key,
    required this.enabled,
    required this.child,
  });

  /// Whether the row can take the focus.
  final bool enabled;

  /// The row.
  final Widget child;

  @override
  Widget build(BuildContext context) => MouseRegion(
    opaque: false,
    // Not a finger's hover: the web sends one as a finger lifts, and no
    // exit follows it.
    onHover: enabled
        ? (event) {
            if (event.kind == PointerDeviceKind.touch) return;
            final node = Focus.maybeOf(context, createDependency: false);
            if (node != null && node.canRequestFocus && !node.hasFocus) {
              node.requestFocus();
            }
          }
        : null,
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      FlagProperty('enabled', value: enabled, ifFalse: 'disabled'),
    );
  }
}

class _GroundPainter extends RetroDesktopPixelPainter {
  const _GroundPainter(
    this.color, {
    this.bleed = 0,
    this.outline,
    this.reach = EdgeInsets.zero,
  });
  final Color color;
  final double bleed;
  final OutlinedBorder? outline;
  final EdgeInsets reach;
  @override
  void paint(RetroDesktopPixelGrid px, Size size) {
    final well = _wellOutline(px, outline);
    if (well == null) {
      px.fill(Rect.fromLTRB(0, -bleed, size.width, size.height + bleed), color);
      return;
    }
    px.canvas.drawPath(
      well.getOuterPath(px.snap(reach.inflateRect(Offset.zero & size))),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_GroundPainter old) =>
      old.color != color ||
      old.bleed != bleed ||
      old.outline != outline ||
      old.reach != reach;
}

/// The outline of a background that fits into the frame [outline].
OutlinedBorder? _wellOutline(
  RetroDesktopPixelGrid px,
  OutlinedBorder? outline,
) => outline == null
    ? null
    : RetroDesktopShapes.inset(outline, px.extent(outline.side.width));

/// Paints the edges of a segment that is held or chosen, in the Platinum appearance.
class _TurnedInPainter extends RetroDesktopPixelPainter {
  const _TurnedInPainter({
    required this.shade,
    required this.light,
    this.bleed = 0,
    this.outline,
    this.reach = EdgeInsets.zero,
  });
  final Color shade, light;
  final double bleed;
  final OutlinedBorder? outline;
  final EdgeInsets reach;
  @override
  void paint(RetroDesktopPixelGrid px, Size size) {
    final h = px.hair, w = px.hairX;
    final well = _wellOutline(px, outline);
    if (well != null) {
      // Concentric in a frame's corner: the band one pixel in, the shade along
      // its top and its start (round the corner between them), the light the
      // rest.
      final r = px.snap(reach.inflateRect(Offset.zero & size));
      final inner = Rect.fromLTRB(
        r.left + w,
        r.top + h,
        r.right - w,
        r.bottom - h,
      );
      if (retroDesktopIsBox(well)) {
        retroDesktopBoxStep(
          px.canvas,
          r,
          inner,
          litFromRight: px.litFromRight,
          light: shade,
          shade: light,
        );
        return;
      }
      retroDesktopBevelStep(
        px.canvas,
        well.getOuterPath(r),
        RetroDesktopShapes.inset(well, h).getOuterPath(inner),
        px.fall(w, h),
        shade,
        light,
      );
      return;
    }
    // Turned in: the shade along the top and the start, the light along the
    // bottom and the end.
    px.bevel(
      Rect.fromLTRB(0, -bleed, size.width, size.height + bleed),
      shade,
      light,
    );
  }

  @override
  bool shouldRepaint(_TurnedInPainter old) =>
      old.shade != shade ||
      old.light != light ||
      old.bleed != bleed ||
      old.outline != outline ||
      old.reach != reach;
}

class _SunkenBevelPainter extends RetroDesktopPixelPainter {
  const _SunkenBevelPainter(this.colors);
  final RetroDesktopColors colors;
  @override
  void paint(RetroDesktopPixelGrid px, Size size) =>
      retroDesktopPaintChiselRect(
        px.canvas,
        px.snap(Offset.zero & size),
        retroDesktopChiselEdge(colors, sunken: true),
        outer: px.hair,
        inner: px.hair,
        litFromRight: px.litFromRight,
      );
  @override
  bool shouldRepaint(_SunkenBevelPainter old) => old.colors != colors;
}

/// Paints the edges of something that is set in, in the Chisel appearance.
class RetroDesktopSunkenPainter extends CustomPainter {
  /// Edges in [colors].
  const RetroDesktopSunkenPainter(
    this.colors, {
    this.textDirection = TextDirection.ltr,
  });

  /// The colours.
  final RetroDesktopColors colors;

  /// Whether it is painted from left to right or from right to left.
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) => retroDesktopPaintChiselRect(
    canvas,
    Offset.zero & size,
    retroDesktopChiselEdge(colors, sunken: true),
    litFromRight: textDirection == TextDirection.rtl,
  );

  @override
  bool shouldRepaint(RetroDesktopSunkenPainter old) =>
      old.colors != colors || old.textDirection != textDirection;
}

/// The white box of a field, around [child]. [style] doesn't use `tapTargetSize`.
Widget retroDesktopSunkenBox(
  BuildContext context, {
  required Set<WidgetState> states,
  required Widget child,
  EdgeInsetsGeometry padding = const EdgeInsetsDirectional.fromSTEB(
    RetroDesktopSpacing.s8,
    0,
    RetroDesktopSpacing.s6,
    0,
  ),
  RetroDesktopStyle? style,
  RetroDesktopStyle? component,
}) {
  final t = RetroDesktopTheme.of(context);
  final box = t.textFieldTheme.over(
    RetroDesktopStyle(backgroundColor: WidgetStatePropertyAll(t.colors.paper)),
  );
  return retroDesktopSurface(
    states: states,
    component: component?.over(box) ?? box,
    style: style,
    sunken: true,
    padding: padding,
    // A list box's rows stand on its paper, not on the window's face.
    child: RetroDesktopRowGround(color: t.colors.paper, child: child),
  );
}

/// How high a line of a field is, for a finger or a mouse.
double retroDesktopEntryHeight(BuildContext context) {
  final style = RetroDesktopTheme.of(context).textTheme.body;
  final line =
      MediaQuery.textScalerOf(context).scale(style.fontSize ?? 14) *
      (style.height ?? 1.3);
  return RetroDesktopReach.isTall(context)
      ? math.max(line + 12, RetroDesktopReach.least(context))
      : line + 12;
}

/// A text field without a box, for a component that draws its own.
///
/// Give [onSubmitted] or [onEditingComplete], never both: in a browser, a field that keeps the focus after both takes
/// no more text.
Widget retroDesktopBareEditor(
  BuildContext context, {
  required TextEditingController controller,
  required FocusNode focusNode,
  String? hint,
  Widget? hintWidget,
  bool enabled = true,
  bool autofocus = false,
  bool obscure = false,
  ValueChanged<String>? onChanged,
  ValueChanged<String>? onSubmitted,
  VoidCallback? onEditingComplete,
  TextInputType? keyboardType,
  String? semanticLabel,
  String? semanticHint,
  bool? expanded,
}) {
  final t = RetroDesktopTheme.of(context);
  final c = t.colors;
  // The text field's type and height: what is typed and hinted is set as the
  // words around it are, and under a pointer the line stands 6 clear above and
  // below (a button's height), under a finger in the whole reach.
  final style = t.textTheme.body.copyWith(color: c.text);
  final line =
      MediaQuery.textScalerOf(context).scale(style.fontSize ?? 14) *
      (style.height ?? 1.3);
  final least = retroDesktopEntryHeight(context);
  // The decorator's minimum height alone grows the box under the line, so the
  // line takes the slack as padding above and below, the text field's way.
  final pad = math.max(0.0, (least - line) / 2);
  return MergeSemantics(
    // Its node, named, is the unmoved box's, so a clip around it never trims
    // its reach.
    child: Semantics(
      label: semanticLabel,
      // The field's error, else its help, read on the text field itself.
      hint: semanticHint,
      // Whether a list it searches shows under it.
      expanded: expanded,
      // Its capitals on the box's middle, typed or hinted.
      child: RetroDesktopCaps(
        RawTextField(
          controller: controller,
          focusNode: focusNode,
          enabled: enabled,
          autofocus: autofocus,
          obscureText: obscure,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          onEditingComplete: onEditingComplete,
          keyboardType: keyboardType,
          style: style,
          selectionControls: RetroDesktopTextSelectionControls.of(
            RawPlatformScope.of(context),
          ),
          contextMenuBuilder: RetroDesktopTextContextMenu.editable,
          magnifierConfiguration: RetroDesktopTextSelectionControls.magnifier(
            context,
          ),
          keyboardAppearance: t.page.brightness,
          cursorColor: c.text,
          cursorWidth: t.strokes.regular == 0 ? 1 : t.strokes.regular,
          cursorRadius: Radius.zero,
          cursorOpacityAnimates: false,
          hintText: hintWidget == null
              ? hint
              : retroDesktopPlainWords(hintWidget),
          builder: (context, field) {
            final dim = style.copyWith(color: c.textTertiary);
            final Widget? shown = hintWidget != null
                ? RetroDesktopSlotText(
                    hintWidget,
                    style: dim,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  )
                : hint != null
                ? Text(
                    hint,
                    style: dim,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  )
                : null;
            return ConstrainedBox(
              constraints: BoxConstraints(minHeight: least),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: pad),
                child: shown == null
                    ? field.editableText
                    : RawTextFieldHint(field: field, hint: shown),
              ),
            );
          },
        ),
      ),
    ),
  );
}

/// The text of a [Text], or null for another widget.
String? retroDesktopPlainWords(Widget text) => switch (text) {
  Text(:final data?) => data,
  Text(:final textSpan?) => textSpan.toPlainText(),
  _ => null,
};

/// Puts [child] further to the start by [start], so that the label of a button without a border is in line with the
/// text above it.
Widget retroDesktopOutdent({required double start, required Widget child}) =>
    start <= 0 ? child : _Outdent(start: start, child: child);

class _Outdent extends SingleChildRenderObjectWidget {
  const _Outdent({required this.start, super.child});
  final double start;
  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderOutdent(start, Directionality.of(context));
  @override
  void updateRenderObject(BuildContext context, _RenderOutdent render) => render
    ..start = start
    ..textDirection = Directionality.of(context);
}

class _RenderOutdent extends RenderShiftedBox {
  _RenderOutdent(this._start, this._textDirection) : super(null);
  double _start;
  set start(double v) {
    if (v == _start) return;
    _start = v;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection v) {
    if (v == _textDirection) return;
    _textDirection = v;
    markNeedsLayout();
  }

  double _less(double w) => math.max(0, w - _start);
  @override
  double computeMinIntrinsicWidth(double height) =>
      _less(child?.getMinIntrinsicWidth(height) ?? 0);
  @override
  double computeMaxIntrinsicWidth(double height) =>
      _less(child?.getMaxIntrinsicWidth(height) ?? 0);
  @override
  double computeMinIntrinsicHeight(double width) =>
      child?.getMinIntrinsicHeight(width + _start) ?? 0;
  @override
  double computeMaxIntrinsicHeight(double width) =>
      child?.getMaxIntrinsicHeight(width + _start) ?? 0;
  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      child?.getDistanceToActualBaseline(baseline);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final c = child;
    if (c == null) return constraints.smallest;
    final s = c.getDryLayout(_wider(constraints));
    return constraints.constrain(Size(_less(s.width), s.height));
  }

  BoxConstraints _wider(BoxConstraints c) => BoxConstraints(
    minWidth: c.minWidth + _start,
    maxWidth: c.maxWidth + _start,
    minHeight: c.minHeight,
    maxHeight: c.maxHeight,
  );

  @override
  void performLayout() {
    final c = child;
    if (c == null) {
      size = constraints.smallest;
      return;
    }
    c.layout(_wider(constraints), parentUsesSize: true);
    size = constraints.constrain(Size(_less(c.size.width), c.size.height));
    (c.parentData! as BoxParentData).offset = Offset(
      _textDirection == TextDirection.rtl ? 0 : -_start,
      0,
    );
  }

  // A screen reader outlines the box, which is what a tap reaches: past the edge the column's own bounds stop a tap
  // (hit testing reaches a child only inside its parent), so the face hung over it is drawn, not reached.
  @override
  Rect? describeSemanticsClip(RenderObject? child) => Offset.zero & size;

  // The child is hit where it is painted, as far as the parent lets a press reach.
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final c = child;
    if (c == null) return false;
    final offset = (c.parentData! as BoxParentData).offset;
    final hit = result.addWithPaintOffset(
      offset: offset,
      position: position,
      hitTest: (result, p) => c.hitTest(result, position: p),
    );
    if (hit) result.add(BoxHitTestEntry(this, position));
    return hit;
  }
}

// Held words sink a pixel away from the light: down and toward the end.
class _Sink extends StatelessWidget {
  const _Sink({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Transform.translate(
    offset: retroDesktopFall(
      Directionality.maybeOf(context) ?? TextDirection.ltr,
      1,
      1,
    ),
    child: child,
  );
}
