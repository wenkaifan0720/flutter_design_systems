import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';
import 'corners.dart';
import 'glyph_slot.dart';
import 'paint.dart';
import 'spring.dart';
import 'style_slots.dart';

/// The face a choice wears (a toggle, a segment, a chip, a day): Civic's
/// button material with its state read from [states]. Chosen, it is solid
/// in the action colour with its words in the face's own colour and a
/// tick before them, so the choice reads without colour; not chosen, the
/// action's tint with its words in the action colour. A pointer over it
/// deepens it, a press sinks it onto its solid edge (or, with no edge,
/// deepens it a step more), a keyboard focus floods it yellow over the ink
/// bar; a face that cannot be used greys. Plumbing of the choice parts.
class CivicChoiceFace extends StatelessWidget {
  /// A choice's face.
  const CivicChoiceFace({
    super.key,
    required this.states,
    required this.child,
    this.styles = const [],
    this.edge = true,
    this.tick = true,
    this.tickRoom = false,
    this.corner = RawCorner.small,
    this.nested = false,
    this.padding,
    this.minHeight,
    this.textStyle,
    this.leading,
    this.alignment = AlignmentDirectional.center,
  });

  /// The face's states: selected, hovered, pressed, focused, disabled.
  final Set<WidgetState> states;

  /// The words.
  final Widget child;

  /// The styles it reads, first first; fill, foreground and edge by state,
  /// side, depth (the solid edge under it), shadows, shape, borderRadius and
  /// corners, fixedSize, minimumSize and maximumSize, padding, textStyle and
  /// iconSize (the tick and the glyph).
  final List<RawStyle?> styles;

  /// Whether it stands on a solid edge a press sinks onto (a toggle's, a
  /// segment's); a chip's and a day's faces have none.
  final bool edge;

  /// Whether a chosen face shows a tick before its words.
  final bool tick;

  /// Whether a face not chosen measures as wide as it would with its tick,
  /// so a band of faces stands the same whatever is chosen (a segmented
  /// control's, a toggle group's): it neither stacks nor moves its faces as
  /// a choice changes. The words stand centred in the room.
  final bool tickRoom;

  /// Its own corners' step, an app's `corners` over it; null, square (a
  /// segment inside its band).
  final RawCorner? corner;

  /// Whether it stands in a frame that clips it (a segment in its band): the
  /// frame's corners are its corners, concentric, and its styles' outline
  /// is not drawn on it.
  final bool nested;

  /// Room round the words; null: 16 across, 8 over and under.
  final EdgeInsetsGeometry? padding;

  /// Its least height, the edge included; null: the theme's
  /// [CivicThemeData.controlHeight].
  final double? minHeight;

  /// Its words' style; null: the button's.
  final TextStyle? textStyle;

  /// A glyph before the words (after the tick).
  final Widget? leading;

  /// Where the words stand on the face.
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final so = RawStyleOf(styles, states);
    final selected = states.contains(WidgetState.selected);
    final disabled = states.contains(WidgetState.disabled);
    final (restFill, restInk, restEdge) = disabled
        ? (t.disabledFill, t.textDisabled, t.rule)
        : selected
        ? (t.action, t.onAction, t.actionEdge)
        : (t.secondaryFill, t.onSecondary, t.secondaryEdge);
    final fill = so.backgroundColor ?? restFill;
    final ink = so.foregroundColor ?? restInk;
    final under = so.sideColor ?? restEdge;
    final hovered = !disabled && states.contains(WidgetState.hovered);
    final pressed = !disabled && states.contains(WidgetState.pressed);
    final focused = states.contains(WidgetState.focused);
    final edgeHeight = so.depth ?? (edge ? CivicMetrics.bar : 0.0);
    final glyph = so.iconSize ?? 20;
    final outline = switch (corner) {
      _ when nested => null,
      final step? => civicShape(t, so, step),
      null when civicGivesOutline(so) => civicShape(t, so, RawCorner.none),
      null => null,
    };
    final words = (textStyle ?? context.civicText.button).merge(so.textStyle);
    return CivicSpringValue(
      value: pressed ? 2 : (hovered ? 1 : 0),
      role: CivicMotionRole.press,
      effects: true,
      builder: (context, touch, _) => CivicSpringValue(
        value: pressed && edge ? 1 : 0,
        role: CivicMotionRole.press,
        builder: (context, press, _) => CivicSpringValue(
          value: focused ? 1 : 0,
          role: CivicMotionRole.focus,
          effects: true,
          builder: (context, focus, _) {
            // A pointer deepens the face as a button's: a solid one a clear
            // step darker (by night, lighter), a tint a step toward its
            // edge; a press with no edge to sink onto deepens it again.
            final over = selected
                ? (t.isDark
                      ? Color.lerp(fill, const Color(0xFFFFFFFF), 0.25)!
                      : Color.lerp(fill, const Color(0xFF000000), 0.35)!)
                : Color.lerp(fill, under, 0.45)!;
            final deeper = selected ? over : Color.lerp(fill, under, 0.8)!;
            final face = disabled
                ? fill
                : touch <= 1
                ? Color.lerp(fill, over, touch.clamp(0, 1))!
                : Color.lerp(over, edge ? over : deeper, touch - 1)!;
            final fg = Color.lerp(ink, t.onFocus, focus)!;
            final room =
                CivicSpacing.s8 *
                MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.5);
            // The tick's size, as its icon scales it with the text.
            final tickSize = MediaQuery.textScalerOf(context).scale(glyph);
            final content = Row(
              mainAxisSize: MainAxisSize.min,
              spacing: CivicSpacing.s8,
              children: [
                if (selected && tick)
                  CivicGlyph(
                    RawGlyph.check,
                    size: glyph,
                    color: fg,
                    applyTextScaling: true,
                  ),
                if (leading case final leading?)
                  IconTheme.merge(
                    data: IconThemeData(color: fg, size: glyph),
                    child: leading,
                  ),
                Flexible(
                  child: RawCapCenter(
                    capHeightFactor: context.civicText.capHeight,
                    child: IconTheme.merge(
                      data: IconThemeData(color: fg, size: 22),
                      child: DefaultTextStyle(
                        style: words.copyWith(color: fg),
                        textAlign: TextAlign.center,
                        child: child,
                      ),
                    ),
                  ),
                ),
              ],
            );
            final least = minHeight ?? context.civicTheme.controlHeight;
            return civicCast(
              so.shadows,
              outline ?? const RoundedRectangleBorder(),
              CustomPaint(
                painter: CivicFacePainter(
                  fill: face,
                  edgeColor: disabled ? t.rule : under,
                  edgeHeight: edgeHeight,
                  press: press,
                  focus: focus,
                  focusColor: t.focus,
                  barColor: t.focusBar,
                  side: civicSignalSide(t, so) ?? so.side,
                  shape: outline,
                  textDirection: Directionality.of(context),
                ),
                child: ConstrainedBox(
                  constraints: civicAsksSize(so)
                      ? civicAskedBox(so, own: Size(0, least))
                      : BoxConstraints(minHeight: least),
                  child: Padding(
                    padding: EdgeInsets.only(
                      top: edgeHeight * press,
                      bottom: edgeHeight * (1 - press),
                    ),
                    child: Padding(
                      padding:
                          so.padding(Directionality.of(context)) ??
                          padding?.resolve(Directionality.of(context)) ??
                          EdgeInsets.symmetric(
                            horizontal: CivicSpacing.s16,
                            vertical: room,
                          ),
                      child: Align(
                        alignment: alignment,
                        widthFactor: 1,
                        heightFactor: 1,
                        child: tickRoom && tick && !selected
                            ? _WiderBy(
                                extra: tickSize + CivicSpacing.s8,
                                child: content,
                              )
                            : content,
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// [child], measured [extra] wider than it is (its intrinsic widths), laid
/// out and painted as it is: room kept for what another state adds.
class _WiderBy extends SingleChildRenderObjectWidget {
  const _WiderBy({required this.extra, required Widget super.child});

  final double extra;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderWiderBy(extra);

  @override
  void updateRenderObject(BuildContext context, _RenderWiderBy renderObject) =>
      renderObject.extra = extra;
}

class _RenderWiderBy extends RenderProxyBox {
  _RenderWiderBy(this._extra);

  double _extra;
  set extra(double value) {
    if (value == _extra) return;
    _extra = value;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      super.computeMinIntrinsicWidth(height) + _extra;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      super.computeMaxIntrinsicWidth(height) + _extra;

  @override
  double computeMinIntrinsicHeight(double width) =>
      super.computeMinIntrinsicHeight(math.max(0, width - _extra));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      super.computeMaxIntrinsicHeight(math.max(0, width - _extra));
}
