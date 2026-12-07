import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';
import 'corners.dart';
import 'paint.dart';
import 'spinner_arc.dart';
import 'spring.dart';
import 'glyph_slot.dart';
import 'style_slots.dart';

/// Which of Civic's buttons a [CivicButtonSurface] paints.
enum CivicButtonKind {
  /// The page's one action, solid in the action colour.
  primary,

  /// An action beside it, the action's tint.
  secondary,

  /// The start of a service, larger, with its arrow.
  start,
}

/// A Civic button's surface in [states]: its fill on the solid edge a press
/// sinks onto, deeper under a pointer, the yellow flood over the text colour bar
/// for the keyboard, every change on Civic's springs. [CivicButton] and
/// each half of [CivicSplitButton] paint with it. Plumbing; pages never
/// place one.
typedef CivicButtonSurface = CivicButtonFace;

/// The same as [CivicButtonSurface], under its old name.
@Deprecated('Use CivicButtonSurface. This was deprecated in civic_ui 4.1.0.')
class CivicButtonFace extends StatelessWidget {
  /// A surface of [kind] round [child].
  const CivicButtonFace({
    super.key,
    required this.states,
    required this.kind,
    required this.child,
    this.destructive = false,
    this.icon,
    this.style,
    this.contentPadding,
    this.busy = false,
    this.busyLabel,
    this.outerStart = true,
    this.outerEnd = true,
  });

  /// The pressable's states.
  final Set<WidgetState> states;

  /// Which button it is.
  final CivicButtonKind kind;

  /// The text (or a glyph, which takes their colour).
  final Widget child;

  /// Whether it confirms a loss: the error colour.
  final bool destructive;

  /// A glyph after the text.
  final Widget? icon;

  /// The part's own style, over its kind's theme.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize` and `depth`.
  final CivicStyle? style;

  /// The space round [child] where the style gives none; null: the kind's.
  final EdgeInsets? contentPadding;

  /// Whether its press is being sent: the text cross to a turning arc and
  /// [busyLabel], said to a screen reader, and a pointer neither deepens
  /// nor sinks it.
  final bool busy;

  /// The text while [busy]; null: "Loading". Given, the surface holds the
  /// width of the wider of its two words, busy or not.
  final String? busyLabel;

  /// Whether an app's corners reach the surface's start corners: false where
  /// it joins another surface there (a split button's chevron).
  final bool outerStart;

  /// Whether an app's corners reach the surface's end corners: false where it
  /// joins another surface there (a split button's action).
  final bool outerEnd;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final start = kind == CivicButtonKind.start;
    final height = start ? t.density.height(56) : t.controlHeight;
    final kindStyle = civicButtonKindStyle(t, kind, destructive: destructive);
    final so = RawStyleOf([style, kindStyle], states);
    final disabled = states.contains(WidgetState.disabled);
    final secondary = kind == CivicButtonKind.secondary;
    // A secondary button is a tint of its words' colour (the
    // action's, or the error's when it destroys) on a deeper tint's
    // edge, with no stroke round it.
    Color tint(Color c, double a) =>
        Color.alphaBlend(c.withValues(alpha: a), t.background);
    final (fill, ink, edge) = disabled
        ? (t.disabledFill, t.textDisabled, t.rule)
        : secondary && destructive
        ? (
            tint(t.danger, t.isDark ? 0.2 : 0.12),
            t.danger,
            tint(t.danger, t.isDark ? 0.45 : 0.4),
          )
        : destructive
        ? (t.destructiveFill, t.onDestructiveFill, t.destructiveEdge)
        : secondary
        ? (t.secondaryFill, t.onSecondary, t.secondaryEdge)
        : (t.buttonFill, t.onButtonFill, t.buttonEdge);
    // The edge the face stands on: the style's depth, else the theme's.
    final depth = so.depth ?? t.edge.depth;
    final pressed = !busy && states.contains(WidgetState.pressed) ? 1.0 : 0.0;
    final focused = states.contains(WidgetState.focused) ? 1.0 : 0.0;
    final hovered = !busy && states.contains(WidgetState.hovered) ? 1.0 : 0.0;
    final scaler = MediaQuery.textScalerOf(context);
    final busyWords =
        busyLabel ?? RawWidgetsLocalizations.of(context).loadingLabel;
    final words = (start ? text.headingM : text.button).merge(so.textStyle);
    final padding =
        so.padding(Directionality.of(context)) ??
        contentPadding ??
        EdgeInsets.symmetric(
          horizontal:
              (start ? CivicSpacing.s24 : CivicSpacing.s20) +
              t.density.paddingDelta,
        ).clamp(EdgeInsets.zero, EdgeInsetsGeometry.infinity).resolve(null);
    // The face's room over and under the words grows with them, so
    // large words never run edge to edge.
    final room = CivicSpacing.s8 * scaler.scale(1).clamp(1.0, 1.75);
    final asked = so.minimumSize;
    final box = civicSizeBox(
      so,
      Size(asked?.width ?? 0, math.max(asked?.height ?? 0, height)),
    );
    return CivicSpringValue(
      value: hovered,
      role: CivicMotionRole.press,
      effects: true,
      builder: (context, hover, _) => CivicSpringValue(
        value: pressed,
        role: CivicMotionRole.press,
        builder: (context, press, _) => CivicSpringValue(
          value: focused,
          role: CivicMotionRole.focus,
          effects: true,
          builder: (context, focus, _) {
            // A press sinks the face onto its edge, when the edge lets it.
            final sink = t.edge.sinks ? press : 0.0;
            // A pointer over it deepens its face (by night, lifts it):
            // a solid face a clear step darker, a tinted one a step
            // toward its edge.
            final rest = so.backgroundColor ?? fill;
            // A face under light words deepens; one under dark words (a
            // light face an app chose) lifts, so the words keep their
            // contrast either way.
            final deepens =
                (so.foregroundColor ?? ink).computeLuminance() > 0.5;
            final over = secondary
                ? Color.lerp(
                    rest,
                    so.sideColor ?? t.edge.color ?? edge,
                    _hoverStep(t.isDark, destructive),
                  )!
                : deepens
                ? Color.lerp(
                    rest,
                    const Color(0xFF000000),
                    t.isDark ? 0.25 : 0.35,
                  )!
                : Color.lerp(rest, const Color(0xFFFFFFFF), 0.25)!;
            final face = disabled ? rest : Color.lerp(rest, over, hover)!;
            // A deepening face's edge deepens with it, so the deeper face
            // still stands on a darker edge.
            final base = so.sideColor ?? t.edge.color ?? edge;
            final under = disabled || secondary || !deepens
                ? base
                : Color.lerp(base, const Color(0xFF000000), 0.5 * hover)!;
            final fg = Color.lerp(so.foregroundColor ?? ink, t.onFocus, focus)!;
            final label = Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: CivicSpacing.s8,
              children: [
                Flexible(
                  child: RawCapCenter(
                    capHeightFactor: context.civicText.capHeight,
                    child: DefaultTextStyle(
                      style: words.copyWith(color: fg),
                      textAlign: TextAlign.center,
                      // A glyph for words (a split button's chevron) takes
                      // the words' colour.
                      child: IconTheme.merge(
                        data: IconThemeData(color: fg, size: so.iconSize ?? 22),
                        child: child,
                      ),
                    ),
                  ),
                ),
                if (icon case final glyph?)
                  // The start's arrow points the way the words read.
                  Transform.flip(
                    // Civic's own arrow mirrors as its role does.
                    flipX:
                        start &&
                        glyph is! CivicGlyph &&
                        Directionality.of(context) == TextDirection.rtl,
                    child: CivicGlyphSlot(
                      glyph,
                      size: so.iconSize ?? (start ? 28 : 22),
                      color: switch (so.iconColor) {
                        final own? => Color.lerp(own, t.onFocus, focus)!,
                        null => fg,
                      },
                      applyTextScaling: true,
                    ),
                  ),
              ],
            );
            final content = busy || busyLabel != null
                ? CivicSpringValue(
                    value: busy ? 1 : 0,
                    role: CivicMotionRole.state,
                    effects: true,
                    builder: (context, b, _) {
                      final arc = scaler.scale(18);
                      final shown = b.clamp(0.0, 1.0);
                      // Both words stand in one place, so the face holds
                      // its width as they cross.
                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          ExcludeSemantics(
                            excluding: busy,
                            child: Opacity(opacity: 1 - shown, child: label),
                          ),
                          ExcludeSemantics(
                            excluding: !busy,
                            child: Semantics(
                              liveRegion: busy,
                              label: busyWords,
                              child: ExcludeSemantics(
                                child: Opacity(
                                  opacity: shown,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    spacing: CivicSpacing.s8,
                                    children: [
                                      // Turning only while it shows.
                                      if (shown > 0.001)
                                        CivicSpinnerArc(
                                          size: arc,
                                          color: fg,
                                          ring: fg.withValues(alpha: 0.35),
                                        )
                                      else
                                        SizedBox.square(dimension: arc),
                                      Flexible(
                                        child: RawCapCenter(
                                          capHeightFactor:
                                              context.civicText.capHeight,
                                          child: Text(
                                            busyWords,
                                            textAlign: TextAlign.center,
                                            style: words.copyWith(color: fg),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  )
                : label;
            return CustomPaint(
              painter: CivicSurfacePainter(
                fill: face,
                edgeColor: under,
                edgeHeight: depth,
                press: sink,
                focus: focus,
                focusColor: t.focus,
                barColor: t.focusBar,
                side: civicSignalSide(t, so) ?? (disabled ? null : so.side),
                shape: civicShape(
                  t,
                  so,
                  RawCorner.small,
                  start: outerStart,
                  end: outerEnd,
                ),
                textDirection: Directionality.of(context),
              ),
              child: ConstrainedBox(
                constraints: box,
                child: Padding(
                  // The words stand on the face, above the edge, and
                  // sink with it.
                  padding: EdgeInsets.only(
                    top: depth * sink,
                    bottom: depth * (1 - sink),
                  ),
                  child: Padding(
                    padding: padding.add(EdgeInsets.symmetric(vertical: room)),
                    child: Align(
                      alignment: so.alignment ?? Alignment.center,
                      widthFactor: 1,
                      heightFactor: 1,
                      child: content,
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

// A tinted face's step under a pointer, from its rest toward its edge:
// 0.45 of the way by day; by night, where the edge is the lighter tint,
// 0.34 (0.40 for a destructive one), so its words still read.
double _hoverStep(bool dark, bool destructive) =>
    !dark ? 0.45 : (destructive ? 0.40 : 0.34);

/// The part theme a button of [kind] reads under its own style.
CivicStyle? civicButtonKindStyle(
  CivicThemeData t,
  CivicButtonKind kind, {
  bool destructive = false,
}) => destructive
    ? t.destructiveButtonStyle
    : switch (kind) {
        CivicButtonKind.primary => t.primaryButtonStyle,
        CivicButtonKind.secondary => t.secondaryButtonStyle,
        CivicButtonKind.start => t.startButtonStyle,
      };

/// The box a surface takes: at least [least], at most the style's
/// `maximumSize`, and its `fixedSize` on each finite side, within those.
BoxConstraints civicSizeBox(RawStyleOf so, Size least) {
  final most = so.maximumSize ?? Size.infinite;
  final fixed = so.fixedSize;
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
