/// Sliders, and a field for a whole number.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import 'form.dart' show ExpressiveFormField;
import '../elevation.dart';
import '../parts/focus_ring.dart';
import '../parts/group_tap_target.dart';
import '../parts/style_side.dart';
import '../parts/styled_content.dart';
import '../internal/tokens/behavior.g.dart';
import '../internal/tokens/filled_tonal_icon_button_tokens.g.dart';
import '../internal/tokens/keys.g.dart';
import '../internal/tokens/slider_tokens.g.dart';
import '../internal/tokens/small_icon_button_tokens.g.dart';
import '../motion.dart';
import '../shape.dart';
import '../spacing.dart';
import '../states.dart';
import '../strings.dart';
import '../theme.dart';
import '../parts/style_layers.dart';
import '../parts/child_widgets.dart';

import '../glyphs.dart';
import '../parts/corners.dart';
import '../parts/part_style.dart';

// ---------------------------------------------------------------------------
// Sizes and colours
// ---------------------------------------------------------------------------

/// The size of a slider.
enum ExpressiveSliderSize {
  /// A track 16 thick. The default.
  extraSmall,

  /// A track 24 thick.
  small,

  /// A track 40 thick, which can have an icon.
  medium,

  /// A track 56 thick, which can have an icon.
  large,

  /// A track 96 thick, which can have an icon.
  extraLarge;

  /// How thick the track is.
  double get trackHeight => switch (this) {
    extraSmall => ExpressiveSliderTokens.inactiveTrackHeight,
    small => ExpressiveSpacing.s24,
    medium => ExpressiveSpacing.s40,
    large => ExpressiveSpacing.s56,
    extraLarge => ExpressiveSpacing.s48 * 2,
  };

  /// How long the handle is, across the track.
  double get handleHeight => math.max(
    ExpressiveSliderTokens.handleHeight,
    trackHeight + ExpressiveSliderTokens.activeHandlePadding * 2,
  );

  /// The corners of the track; null for round ends.
  ExpressiveCorner? get corner => switch (this) {
    extraSmall => null,
    small => ExpressiveCorner.small,
    medium => ExpressiveCorner.medium,
    large => ExpressiveCorner.large,
    extraLarge => ExpressiveCorner.extraLarge,
  };

  /// The size of an icon in it; null when there is no room for one.
  double? get iconSize => switch (this) {
    extraSmall || small => null,
    medium || large => ExpressiveSpacing.s24,
    extraLarge => ExpressiveSpacing.s32,
  };
}

/// The colours of a slider.
@immutable
class _SliderColors {
  const _SliderColors._({
    required this.thumb,
    required this.activeTrack,
    required this.activeTick,
    required this.inactiveTrack,
    required this.inactiveTick,
    required this.disabledThumb,
    required this.disabledActiveTrack,
    required this.disabledActiveTick,
    required this.disabledInactiveTrack,
    required this.disabledInactiveTick,
  });

  factory _SliderColors.of(
    ExpressiveThemeData t,
    ExpressiveComponentThemeData style,
    Set<WidgetState> states,
  ) {
    Color role(ExpressiveColorRole r) => t.colors.role(r);
    Color faded(ExpressiveColorRole r, double opacity) =>
        role(r).withValues(alpha: opacity);
    final base = _SliderColors._(
      thumb: role(ExpressiveSliderTokens.handleColor),
      activeTrack: role(ExpressiveSliderTokens.activeTrackColor),
      activeTick: role(ExpressiveSliderTokens.inactiveTrackColor),
      inactiveTrack: role(ExpressiveSliderTokens.inactiveTrackColor),
      inactiveTick: role(ExpressiveSliderTokens.activeTrackColor),
      disabledThumb: Color.alphaBlend(
        faded(
          ExpressiveSliderTokens.disabledHandleColor,
          ExpressiveSliderTokens.disabledHandleOpacity,
        ),
        t.colors.surface,
      ),
      disabledActiveTrack: faded(
        ExpressiveSliderTokens.disabledActiveTrackColor,
        ExpressiveSliderTokens.disabledActiveTrackOpacity,
      ),
      disabledActiveTick: faded(
        ExpressiveSliderTokens.disabledInactiveTrackColor,
        ExpressiveSliderTokens.disabledInactiveTrackOpacity,
      ),
      disabledInactiveTrack: faded(
        ExpressiveSliderTokens.disabledInactiveTrackColor,
        ExpressiveSliderTokens.disabledInactiveTrackOpacity,
      ),
      disabledInactiveTick: faded(
        ExpressiveSliderTokens.disabledActiveTrackColor,
        ExpressiveSliderTokens.disabledActiveTrackOpacity,
      ),
    );
    Color fill(Color fallback) => Color.alphaBlend(
      style.overlayColor?.resolve(states) ?? expressiveTransparent,
      style.backgroundColor?.resolve(states) ?? fallback,
    );
    Color ink(Color fallback) =>
        style.foregroundColor?.resolve(states) ?? fallback;
    Color rest(Color fallback) =>
        expressiveStyleOutline(style.outline, states) ?? fallback;
    return _SliderColors._(
      thumb: ink(base.thumb),
      activeTrack: fill(base.activeTrack),
      activeTick: ink(base.activeTick),
      inactiveTrack: rest(base.inactiveTrack),
      inactiveTick: ink(base.inactiveTick),
      disabledThumb: ink(base.disabledThumb),
      disabledActiveTrack: fill(base.disabledActiveTrack),
      disabledActiveTick: ink(base.disabledActiveTick),
      disabledInactiveTrack: rest(base.disabledInactiveTrack),
      disabledInactiveTick: ink(base.disabledInactiveTick),
    );
  }

  final Color thumb;
  final Color activeTrack;
  final Color activeTick;
  final Color inactiveTrack;
  final Color inactiveTick;
  final Color disabledThumb;
  final Color disabledActiveTrack;
  final Color disabledActiveTick;
  final Color disabledInactiveTrack;
  final Color disabledInactiveTick;

  Color thumbColor(bool enabled) => enabled ? thumb : disabledThumb;

  Color trackColor(bool enabled, {required bool active}) => enabled
      ? (active ? activeTrack : inactiveTrack)
      : (active ? disabledActiveTrack : disabledInactiveTrack);

  Color tickColor(bool enabled, {required bool active}) => enabled
      ? (active ? activeTick : inactiveTick)
      : (active ? disabledActiveTick : disabledInactiveTick);
}

// ---------------------------------------------------------------------------
// Shared arithmetic (Slider.kt's private helpers)
// ---------------------------------------------------------------------------

/// Where the steps are, from 0 to 1.
List<double> _tickFractions(int steps) => steps == 0
    ? const <double>[]
    : List<double>.generate(steps + 2, (i) => i / (steps + 1));

double _lerp(double a, double b, double t) => a + (b - a) * t;

/// Where [pos] is between [a] and [b], from 0 to 1.
double _fraction(double a, double b, double pos) =>
    b - a == 0 ? 0 : ((pos - a) / (b - a)).clamp(0.0, 1.0);

/// The step nearest to [current].
double _snap(double current, List<double> ticks, double min, double max) {
  if (ticks.isEmpty) return current;
  final totalSteps = ticks.length - 1;
  var closest = current;
  var distance = double.infinity;
  for (var i = 0; i <= totalSteps; i++) {
    final tick = min + (max - min) * i / totalSteps;
    if ((tick - current).abs() < distance) {
      distance = (tick - current).abs();
      closest = tick;
    }
  }
  return closest;
}

bool _onFirstOrLast(double fraction, List<double> ticks) =>
    ticks.isNotEmpty && (fraction == ticks.first || fraction == ticks.last);

/// Where the handle is on a track of this [length].
double _handleOffset(
  double length,
  double fraction,
  double corner,
  List<double> ticks,
) => ticks.isNotEmpty && !_onFirstOrLast(fraction, ticks)
    ? (length - corner * 2) * fraction + corner
    : length * fraction;

/// The value as text for a screen reader.
String _semanticValue(BuildContext context, double value) {
  final hundredths = (value * 100).round();
  return RawWidgetsLocalizations.of(context).formatDecimal(
    hundredths / 100,
    fractionDigits: hundredths % 10 == 0 ? 1 : 2,
  );
}

/// How much an arrow key moves it.
double _keyDelta(double min, double max, int steps) =>
    (max - min).abs() /
    (steps > 0 ? steps + 1 : ExpressiveSliderBehavior.keyboardContinuousSteps);

/// How many steps Page Up and Page Down move it.
int _pageSteps(int steps) {
  final actual = steps > 0
      ? steps + 1
      : ExpressiveSliderBehavior.keyboardContinuousSteps.toInt();
  return (actual ~/ ExpressiveSliderBehavior.keyboardPageDivisor).clamp(
    1,
    ExpressiveSliderBehavior.keyboardMaxPageSteps.toInt(),
  );
}

/// What a key does: a number of steps, or a jump to an end.
typedef _KeyAction = ({int steps, bool? toEnd});

_KeyAction? _keyAction(
  LogicalKeyboardKey key, {
  required bool vertical,
  required bool reverse,
  required int stepsCount,
}) {
  final sign = reverse ? -1 : 1;
  final page = _pageSteps(stepsCount);
  if (key == LogicalKeyboardKey.home) return (steps: 0, toEnd: false);
  if (key == LogicalKeyboardKey.end) return (steps: 0, toEnd: true);
  if (vertical) {
    if (key == LogicalKeyboardKey.arrowUp) return (steps: -sign, toEnd: null);
    if (key == LogicalKeyboardKey.arrowDown) return (steps: sign, toEnd: null);
    if (key == LogicalKeyboardKey.pageUp) {
      return (steps: -page * sign, toEnd: null);
    }
    if (key == LogicalKeyboardKey.pageDown) {
      return (steps: page * sign, toEnd: null);
    }
  } else {
    if (key == LogicalKeyboardKey.arrowRight) {
      return (steps: sign, toEnd: null);
    }
    if (key == LogicalKeyboardKey.arrowLeft) {
      return (steps: -sign, toEnd: null);
    }
    if (key == LogicalKeyboardKey.pageUp) return (steps: page, toEnd: null);
    if (key == LogicalKeyboardKey.pageDown) return (steps: -page, toEnd: null);
  }
  return null;
}

// ---------------------------------------------------------------------------
// The track (SliderDefaults.drawTrack)
// ---------------------------------------------------------------------------

/// Draws the track.
class _TrackPainter extends CustomPainter {
  const _TrackPainter({
    required this.ticks,
    required this.activeStart,
    required this.activeEnd,
    required this.inactiveTrackColor,
    required this.activeTrackColor,
    required this.inactiveTickColor,
    required this.activeTickColor,
    required this.startThumb,
    required this.endThumb,
    required this.startGap,
    required this.endGap,
    required this.corner,
    required this.isRange,
    required this.cornerShrinking,
    required this.vertical,
    required this.flipVertical,
    required this.rtl,
    required this.centered,
  });

  final List<double> ticks;
  final double activeStart;
  final double activeEnd;
  final Color inactiveTrackColor;
  final Color activeTrackColor;
  final Color inactiveTickColor;
  final Color activeTickColor;

  /// How long the handles are along the track.
  final double startThumb;
  final double endThumb;

  /// The space between the handles and the track.
  final double startGap;
  final double endGap;

  /// The corners of the track; null for round ends.
  final double? corner;
  final bool isRange;
  final bool cornerShrinking;
  final bool vertical;

  /// Whether the lowest value is at the bottom.
  final bool flipVertical;
  final bool rtl;
  final bool centered;

  @override
  void paint(Canvas canvas, Size size) {
    if (flipVertical) {
      canvas
        ..save()
        ..translate(0, size.height)
        ..scale(1, -1);
    }
    _drawTrack(canvas, size);
    if (flipVertical) canvas.restore();
  }

  /// Draws one part of the track.
  void _path(
    Canvas canvas,
    Offset offset,
    Size size,
    Color color,
    double startRadius,
    double endRadius,
  ) {
    final start = Radius.circular(startRadius);
    final end = Radius.circular(endRadius);
    final rect = offset & size;
    final track = vertical
        ? RRect.fromRectAndCorners(
            rect,
            topLeft: start,
            topRight: start,
            bottomRight: end,
            bottomLeft: end,
          )
        : RRect.fromRectAndCorners(
            rect,
            topLeft: start,
            topRight: end,
            bottomRight: end,
            bottomLeft: start,
          );
    canvas.drawRRect(track, Paint()..color = color);
  }

  /// Draws the dot of a step.
  void _dot(Canvas canvas, Offset center, Color color) => canvas.drawCircle(
    center,
    ExpressiveSliderTokens.stopIndicatorSize / 2,
    Paint()..color = color,
  );

  void _drawTrack(Canvas canvas, Size size) {
    final isRtlHorizontal = rtl && !vertical;
    final cornerSize = corner ?? (vertical ? size.width : size.height) / 2;
    const sliderStart = 0.0;
    final sliderEnd = vertical ? size.height : size.width;
    final center = size.center(Offset.zero);

    final sliderValueEnd = ticks.isNotEmpty && !_onFirstOrLast(activeEnd, ticks)
        ? sliderStart +
              (sliderEnd - sliderStart - cornerSize * 2) * activeEnd +
              cornerSize
        : sliderStart + (sliderEnd - sliderStart) * activeEnd;
    final sliderValueStart =
        ticks.isNotEmpty && !_onFirstOrLast(activeStart, ticks)
        ? sliderStart +
              (sliderEnd - sliderStart - cornerSize * 2) * activeStart +
              cornerSize
        : sliderStart + (sliderEnd - sliderStart) * activeStart;

    final insideCornerSize = ExpressiveSliderBehavior.trackInsideCornerSize;
    final startGapPx = startGap > 0 ? startThumb / 2 + startGap : 0.0;
    final endGapPx = endGap > 0 ? endThumb / 2 + endGap : 0.0;
    final centerAxis = vertical ? center.dy : center.dx;
    // The stop indicator is the active track's colour (the default
    // drawStopIndicator lambda).
    final stopColor = activeTrackColor;

    // The inactive track before the active one (centred or range).
    var rangeInactiveTrackThreshold = sliderStart + startGapPx;
    if (!cornerShrinking || ticks.isNotEmpty) {
      rangeInactiveTrackThreshold += cornerSize;
    }
    final adjustedSliderValueEnd = centered
        ? math.min(sliderValueEnd, centerAxis)
        : sliderValueStart;
    if ((centered || isRange) &&
        adjustedSliderValueEnd > rangeInactiveTrackThreshold) {
      final startRadius = isRtlHorizontal ? insideCornerSize : cornerSize;
      final endRadius = isRtlHorizontal ? cornerSize : insideCornerSize;
      const start = sliderStart;
      final end = adjustedSliderValueEnd - startGapPx;
      final offset = isRtlHorizontal
          ? Offset(size.width - end, 0)
          : Offset.zero;
      final trackSize = vertical
          ? Size(size.width, end - start)
          : Size(end - start, size.height);
      _path(
        canvas,
        offset,
        trackSize,
        inactiveTrackColor,
        startRadius,
        endRadius,
      );
      final stop = vertical
          ? Offset(center.dx, start + cornerSize)
          : rtl
          ? Offset(size.width - start - cornerSize, center.dy)
          : Offset(start + cornerSize, center.dy);
      _dot(canvas, stop, stopColor);
    }

    // The inactive track after the active one.
    var inactiveTrackThreshold = sliderEnd - endGapPx;
    if (!cornerShrinking || ticks.isNotEmpty) {
      inactiveTrackThreshold -= cornerSize;
    }
    final adjustedSliderValueStart = centered
        ? math.max(sliderValueEnd, centerAxis)
        : sliderValueEnd;
    if (adjustedSliderValueStart < inactiveTrackThreshold) {
      final startRadius = isRtlHorizontal ? cornerSize : insideCornerSize;
      final endRadius = isRtlHorizontal ? insideCornerSize : cornerSize;
      final start = adjustedSliderValueStart + endGapPx;
      final end = sliderEnd;
      final inactiveTrackWidth = end - start;
      final offset = vertical
          ? Offset(0, start)
          : rtl
          ? Offset.zero
          : Offset(start, 0);
      final trackSize = vertical
          ? Size(size.width, inactiveTrackWidth)
          : rtl && !isRange
          ? Size(size.width - start, size.height)
          : Size(inactiveTrackWidth, size.height);
      _path(
        canvas,
        offset,
        trackSize,
        inactiveTrackColor,
        startRadius,
        endRadius,
      );
      final stop = vertical
          ? Offset(center.dx, end - cornerSize)
          : rtl
          ? Offset(cornerSize, center.dy)
          : Offset(end - cornerSize, center.dy);
      _dot(canvas, stop, stopColor);
    }

    // The active track.
    final activeTrackStart = centered
        ? adjustedSliderValueEnd +
              (adjustedSliderValueEnd < centerAxis ? startGapPx : 0)
        : isRange
        ? sliderValueStart + startGapPx
        : 0.0;
    final activeTrackEnd = centered
        ? adjustedSliderValueStart -
              (adjustedSliderValueStart > centerAxis ? endGapPx : 0)
        : sliderValueEnd - endGapPx;
    final activeStartRadius = isRtlHorizontal || centered || isRange
        ? insideCornerSize
        : cornerSize;
    final activeEndRadius = isRtlHorizontal && !centered && !isRange
        ? cornerSize
        : insideCornerSize;
    final activeTrackWidth = isRtlHorizontal && !centered && !isRange
        ? activeTrackEnd
        : activeTrackEnd - activeTrackStart;
    final activeTrackThreshold = !cornerShrinking || ticks.isNotEmpty
        ? activeStartRadius
        : 0.0;
    if (activeTrackWidth > activeTrackThreshold) {
      final offset = vertical
          ? Offset(0, activeTrackStart)
          : rtl
          ? Offset(size.width - activeTrackEnd, 0)
          : Offset(activeTrackStart, 0);
      final trackSize = vertical
          ? Size(size.width, activeTrackWidth)
          : rtl && !centered && !isRange
          ? Size(activeTrackEnd, size.height)
          : Size(activeTrackWidth, size.height);
      _path(
        canvas,
        offset,
        trackSize,
        activeTrackColor,
        activeStartRadius,
        activeEndRadius,
      );
    }

    // Ticks, skipping the ones on a stop indicator or in a gap.
    final start = sliderStart + cornerSize;
    final end = sliderEnd - cornerSize;
    bool within(double x, double from, double to) => x >= from && x <= to;
    final centerGap = sliderValueEnd > centerAxis ? startGapPx : endGapPx;
    final tickEndGap = centered
        ? (sliderValueEnd > centerAxis ? endGapPx : startGapPx)
        : endGapPx;
    for (var index = 0; index < ticks.length; index++) {
      final atStartStop = (centered || isRange) && index == 0;
      if (atStartStop || index == ticks.length - 1) continue;
      final tick = _lerp(start, end, ticks[index]);
      if ((centered &&
              within(tick, centerAxis - centerGap, centerAxis + centerGap)) ||
          (isRange &&
              within(
                tick,
                sliderValueStart - startGapPx,
                sliderValueStart + startGapPx,
              )) ||
          within(
            tick,
            sliderValueEnd - tickEndGap,
            sliderValueEnd + tickEndGap,
          )) {
        continue;
      }
      final offset = vertical
          ? Offset(center.dx, tick)
          : rtl
          ? Offset(size.width - tick, center.dy)
          : Offset(tick, center.dy);
      _dot(
        canvas,
        offset,
        within(tick, activeTrackStart, activeTrackEnd)
            ? activeTickColor
            : inactiveTickColor,
      );
    }
  }

  @override
  bool shouldRepaint(_TrackPainter old) =>
      !listEquals(old.ticks, ticks) ||
      old.activeStart != activeStart ||
      old.activeEnd != activeEnd ||
      old.inactiveTrackColor != inactiveTrackColor ||
      old.activeTrackColor != activeTrackColor ||
      old.inactiveTickColor != inactiveTickColor ||
      old.activeTickColor != activeTickColor ||
      old.startThumb != startThumb ||
      old.endThumb != endThumb ||
      old.startGap != startGap ||
      old.endGap != endGap ||
      old.corner != corner ||
      old.isRange != isRange ||
      old.cornerShrinking != cornerShrinking ||
      old.vertical != vertical ||
      old.flipVertical != flipVertical ||
      old.rtl != rtl ||
      old.centered != centered;
}

// ---------------------------------------------------------------------------
// The handle and the value indicator
// ---------------------------------------------------------------------------

/// The handle, which is narrower while it is held.
class _Handle extends StatefulWidget {
  const _Handle({
    required this.box,
    required this.vertical,
    required this.narrowed,
    required this.color,
    required this.enabled,
    this.focused = false,
    this.dragged = false,
    this.mouseCursor,
  });

  final Size box;
  final bool vertical;
  final bool narrowed;
  final Color color;
  final bool enabled;
  final bool focused;
  final bool dragged;
  final MouseCursor? mouseCursor;

  @override
  State<_Handle> createState() => _HandleState();
}

class _HandleState extends State<_Handle> {
  // Whether the focus shows, as ui_core's own parts decide it: after a key,
  // not after a pointer's press.
  late final RawFocusShown _focusShown = RawFocusShown((_) {
    if (mounted) setState(() {});
  });

  bool get _keyboard => _focusShown.value;

  @override
  void initState() {
    super.initState();
    _focusShown.onFocusChange(widget.focused);
  }

  @override
  void didUpdateWidget(_Handle oldWidget) {
    super.didUpdateWidget(oldWidget);
    _focusShown.onFocusChange(widget.focused);
  }

  @override
  void dispose() {
    _focusShown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scope = ExpressiveStyleScope.maybeOf(context)!;
    final theme = context.expressiveTheme;
    final side =
        expressiveStyleSide(
          scope.style.side,
          scope.states,
          opacity: ExpressiveSliderTokens.disabledHandleOpacity,
        ) ??
        BorderSide.none.copyWith(
          color: expressiveStyleOutline(
            scope.style.outline,
            scope.states,
            opacity: ExpressiveSliderTokens.disabledHandleOpacity,
          ),
        );
    // A style's outline, else its corners over the handle's own.
    final shape = expressiveOutline(
      theme,
      scope.style,
      scope.states,
      theme.shapes.of(ExpressiveSliderTokens.handleShape),
    ).copyWith(side: side);
    final lifted =
        scope.style.elevation?.resolve(scope.states) != null ||
        scope.style.shadows?.resolve(scope.states) != null;
    final divisor = widget.narrowed
        ? ExpressiveSliderBehavior.interactedThumbDivisor
        : 1;
    final box = widget.box;
    final size = widget.vertical
        ? Size(box.width, box.height / divisor)
        : Size(box.width / divisor, box.height);
    final ring = widget.focused && _keyboard && widget.enabled;
    return MouseRegion(
      cursor: _sliderCursor(widget.mouseCursor, {
        if (!widget.enabled) WidgetState.disabled,
        if (widget.enabled && widget.dragged) WidgetState.dragged,
      }, handle: true),
      child: SizedBox.fromSize(
        size: box,
        child: Center(
          child: CustomPaint(
            foregroundPainter: ring
                ? _HandleRing(
                    shape: shape,
                    color: theme.colors.secondary,
                    thickness: ExpressiveFocusRing.thickness,
                    textDirection: Directionality.maybeOf(context),
                  )
                : null,
            child: SizedBox.fromSize(
              size: size,
              // A style's elevation or shadows lift the handle off the track.
              child: lifted
                  ? ExpressiveSurface(
                      shape: shape,
                      color: widget.color,
                      componentStyle: ExpressiveComponentThemeData(
                        elevation: scope.style.elevation,
                        shadows: scope.style.shadows,
                      ),
                      states: scope.states,
                      clipBehavior: Clip.none,
                      child: const SizedBox.expand(),
                    )
                  : DecoratedBox(
                      decoration: ShapeDecoration(
                        color: widget.color,
                        shape: shape,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The focus ring of the handle.
class _HandleRing extends CustomPainter {
  const _HandleRing({
    required this.shape,
    required this.color,
    required this.thickness,
    required this.textDirection,
  });

  final OutlinedBorder shape;
  final Color color;
  final double thickness;
  final TextDirection? textDirection;

  @override
  void paint(Canvas canvas, Size size) => expressivePaintFocusRing(
    canvas,
    Offset.zero & size,
    shape,
    color: color,
    thickness: thickness,
    offset: ExpressiveFocusRing.offset,
    textDirection: textDirection,
  );

  @override
  bool shouldRepaint(_HandleRing old) =>
      old.shape != shape ||
      old.color != color ||
      old.thickness != thickness ||
      old.textDirection != textDirection;
}

/// The value above the handle, shown while [visible].
class _ValueIndicator extends StatelessWidget {
  const _ValueIndicator({required this.text, required this.visible});

  final String text;
  final bool visible;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final scope = ExpressiveStyleScope.maybeOf(context)!;
    return _InsideWindow(
      width: MediaQuery.maybeSizeOf(context)?.width ?? double.infinity,
      child: IgnorePointer(
        child: ExpressiveSpringValue(
          value: visible ? 1 : 0,
          motion: ExpressiveMotionKey.fastEffects,
          builder: (context, shown, child) => shown <= 0
              ? const SizedBox.shrink()
              : Opacity(opacity: shown.clamp(0.0, 1.0), child: child),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: ExpressiveSpacing.s48),
            child: ExpressiveSurface(
              states: scope.states,
              style: ExpressiveComponentThemeData(
                side: scope.style.side,
                overlayColor: scope.style.overlayColor,
                textStyle: scope.style.textStyle,
                foregroundColor: scope.style.foregroundColor,
              ),
              color: t.colors.role(
                ExpressiveSliderTokens.valueIndicatorContainerColor,
              ),
              contentColor: t.colors.role(
                ExpressiveSliderTokens.valueIndicatorLabelTextColor,
              ),
              shape: t.shapes.full,
              padding: const EdgeInsets.symmetric(
                horizontal: ExpressiveSpacing.s16,
                vertical: ExpressiveSpacing.s12,
              ),
              child: DefaultTextStyle.merge(
                style: t.type
                    .of(ExpressiveSliderTokens.valueIndicatorLabelTextFont)
                    .merge(scope.style.textStyle?.resolve(scope.states)),
                child: Text(text, textAlign: TextAlign.center, maxLines: 1),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Keeps [child] inside the window.
class _InsideWindow extends SingleChildRenderObjectWidget {
  const _InsideWindow({required this.width, super.child});

  final double width;

  @override
  _RenderInsideWindow createRenderObject(BuildContext context) =>
      _RenderInsideWindow(width);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderInsideWindow renderObject,
  ) {
    renderObject.width = width;
  }
}

class _RenderInsideWindow extends RenderProxyBox {
  _RenderInsideWindow(this._width);

  double _width;
  set width(double value) {
    if (value == _width) return;
    _width = value;
    markNeedsPaint();
  }

  /// How far it moves to stay inside the window.
  double get _shift {
    if (!attached || !hasSize || !_width.isFinite) return 0;
    const margin = ExpressiveSpacing.s8;
    final left = localToGlobal(Offset.zero).dx;
    final right = left + size.width;
    var dx = 0.0;
    if (right > _width - margin) dx = _width - margin - right;
    if (left + dx < margin) dx = margin - left;
    return dx;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child != null) context.paintChild(child, offset.translate(_shift, 0));
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    transform.multiply(Matrix4.translationValues(_shift, 0, 0));
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final child = this.child;
    if (child == null) return false;
    return result.addWithPaintOffset(
      offset: Offset(_shift, 0),
      position: position,
      hitTest: (result, position) => child.hitTest(result, position: position),
    );
  }
}

/// The value above the [handle].
Widget _indicatorAbove(Rect handle, String text, bool visible) => Positioned(
  left: handle.center.dx,
  top: handle.top - ExpressiveSliderTokens.valueIndicatorActiveBottomSpace,
  child: FractionalTranslation(
    translation: const Offset(-0.5, -1),
    child: _ValueIndicator(text: text, visible: visible),
  ),
);

// ---------------------------------------------------------------------------
// Slider and vertical slider
// ---------------------------------------------------------------------------

/// A slider. The arrow keys, Page Up, Page Down, Home and End move it.
///
/// [steps] gives it fixed values, and [centered] fills the track from the
/// middle, such as for a balance. For two values use an
/// [ExpressiveRangeSlider].
///
/// ```dart
/// ExpressiveSlider(value: volume, onChanged: (v) => setState(() => volume = v))
/// ```
class ExpressiveSlider extends StatelessWidget {
  /// A slider from [min] to [max], at [value].
  const ExpressiveSlider({
    required this.value,
    required this.onChanged,
    this.onChangeStart,
    this.onChangeEnd,
    this.style,
    this.min = 0,
    this.max = 1,
    this.steps = 0,
    this.size = ExpressiveSliderSize.extraSmall,
    this.centered = false,
    this.icon,
    this.valueLabel,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    super.key,
    this.mouseCursor,
  }) : assert(steps >= 0, 'steps should be >= 0'),
       assert(min <= max, 'min must not exceed max'),
       assert(
         value >= min && value <= max,
         'value must lie between min and max',
       );

  /// The value.
  final double value;

  /// Called with the new value while it changes; null disables it.
  final ValueChanged<double>? onChanged;

  /// Called with the value when the user starts to change it.
  final ValueChanged<double>? onChangeStart;

  /// Called with the value when the user is done.
  final ValueChanged<double>? onChangeEnd;

  /// The value at the start.
  final double min;

  /// The value at the end.
  final double max;

  /// How many fixed values there are between [min] and [max], without these
  /// two; 0 allows every value.
  final int steps;

  /// How thick it is.
  final ExpressiveSliderSize size;

  /// Whether the track is filled from the middle.
  final bool centered;

  /// An icon in the track, from [ExpressiveSliderSize.medium] on.
  final Widget? icon;

  /// Writes the value, for a screen reader and above the handle while it moves.
  /// When null, nothing is above the handle.
  final String Function(double value)? valueLabel;

  /// Whether it can be used.
  bool get enabled => onChanged != null;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [ExpressiveThemeData.sliderTheme].
  ///
  /// Doesn't use `iconColor`, `alignment`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final ExpressiveComponentThemeData? style;

  /// The mouse cursor. A [WidgetStateMouseCursor] can differ while it is
  /// dragged or disabled.
  final MouseCursor? mouseCursor;

  @override
  Widget build(BuildContext context) => _SingleSlider(
    style: style,
    value: value,
    onChanged: onChanged,
    onChangeStart: onChangeStart,
    onChangeEnd: onChangeEnd,
    min: min,
    max: max,
    steps: steps,
    size: size,
    centered: centered,
    icon: icon,
    valueLabel: valueLabel,
    enabled: enabled,
    semanticLabel: semanticLabel,
    focusNode: focusNode,
    autofocus: autofocus,
    mouseCursor: mouseCursor,
    vertical: false,
    topToBottom: true,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(
        ObjectFlagProperty<ValueChanged<double>?>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<double>?>.has(
          'onChangeStart',
          onChangeStart,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<double>?>.has(
          'onChangeEnd',
          onChangeEnd,
        ),
      )
      ..add(DoubleProperty('min', min, defaultValue: 0))
      ..add(DoubleProperty('max', max, defaultValue: 1))
      ..add(IntProperty('steps', steps, defaultValue: 0))
      ..add(
        EnumProperty<ExpressiveSliderSize>(
          'size',
          size,
          defaultValue: ExpressiveSliderSize.extraSmall,
        ),
      )
      ..add(FlagProperty('centered', value: centered, ifTrue: 'centered'))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(
        ObjectFlagProperty<String Function(double value)?>.has(
          'valueLabel',
          valueLabel,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode?>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      );
    properties.add(
      DiagnosticsProperty<MouseCursor>(
        'mouseCursor',
        mouseCursor,
        defaultValue: null,
      ),
    );
  }
}

/// An upright slider. It needs a limited height.
///
/// The lowest value is at the top; set [topToBottom] to false for a volume or a
/// brightness.
///
/// ```dart
/// SizedBox(height: 240, child: ExpressiveVerticalSlider(value: level, topToBottom: false, onChanged: (v) => setState(() => level = v)))
/// ```
class ExpressiveVerticalSlider extends StatelessWidget {
  /// A slider from [min] to [max], at [value].
  const ExpressiveVerticalSlider({
    required this.value,
    required this.onChanged,
    this.onChangeStart,
    this.onChangeEnd,
    this.style,
    this.min = 0,
    this.max = 1,
    this.steps = 0,
    this.size = ExpressiveSliderSize.extraSmall,
    this.centered = false,
    this.topToBottom = true,
    this.semanticLabel,
    this.valueLabel,
    this.focusNode,
    this.autofocus = false,
    super.key,
    this.mouseCursor,
  }) : assert(steps >= 0, 'steps should be >= 0'),
       assert(min <= max, 'min must not exceed max'),
       assert(
         value >= min && value <= max,
         'value must lie between min and max',
       );

  /// The value.
  final double value;

  /// Called with the new value while it changes; null disables it.
  final ValueChanged<double>? onChanged;

  /// Called with the value when the user starts to change it.
  final ValueChanged<double>? onChangeStart;

  /// Called with the value when the user is done.
  final ValueChanged<double>? onChangeEnd;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// How many fixed values there are between [min] and [max], without these
  /// two; 0 allows every value.
  final int steps;

  /// How thick it is.
  final ExpressiveSliderSize size;

  /// Whether the track is filled from the middle.
  final bool centered;

  /// Whether the lowest value is at the top.
  final bool topToBottom;

  /// Whether it can be used.
  bool get enabled => onChanged != null;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Writes the value for a screen reader. It isn't shown.
  final String Function(double value)? valueLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [ExpressiveThemeData.sliderTheme].
  ///
  /// Doesn't use `iconColor`, `alignment`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final ExpressiveComponentThemeData? style;

  /// The mouse cursor. A [WidgetStateMouseCursor] can differ while it is
  /// dragged or disabled.
  final MouseCursor? mouseCursor;

  @override
  Widget build(BuildContext context) => _SingleSlider(
    style: style,
    value: value,
    onChanged: onChanged,
    onChangeStart: onChangeStart,
    onChangeEnd: onChangeEnd,
    min: min,
    max: max,
    steps: steps,
    size: size,
    centered: centered,
    icon: null,
    valueLabel: valueLabel,
    enabled: enabled,
    semanticLabel: semanticLabel,
    focusNode: focusNode,
    autofocus: autofocus,
    mouseCursor: mouseCursor,
    vertical: true,
    topToBottom: topToBottom,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(
        ObjectFlagProperty<ValueChanged<double>?>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<double>?>.has(
          'onChangeStart',
          onChangeStart,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<double>?>.has(
          'onChangeEnd',
          onChangeEnd,
        ),
      )
      ..add(DoubleProperty('min', min, defaultValue: 0))
      ..add(DoubleProperty('max', max, defaultValue: 1))
      ..add(IntProperty('steps', steps, defaultValue: 0))
      ..add(
        EnumProperty<ExpressiveSliderSize>(
          'size',
          size,
          defaultValue: ExpressiveSliderSize.extraSmall,
        ),
      )
      ..add(FlagProperty('centered', value: centered, ifTrue: 'centered'))
      ..add(
        DiagnosticsProperty<bool>(
          'topToBottom',
          topToBottom,
          defaultValue: true,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<String Function(double value)?>.has(
          'valueLabel',
          valueLabel,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode?>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      );
    properties.add(
      DiagnosticsProperty<MouseCursor>(
        'mouseCursor',
        mouseCursor,
        defaultValue: null,
      ),
    );
  }
}

class _SingleSlider extends StatefulWidget {
  const _SingleSlider({
    required this.style,
    required this.value,
    required this.onChanged,
    required this.onChangeStart,
    required this.onChangeEnd,
    required this.min,
    required this.max,
    required this.steps,
    required this.size,
    required this.centered,
    required this.icon,
    required this.valueLabel,
    required this.enabled,
    required this.semanticLabel,
    required this.focusNode,
    required this.autofocus,
    required this.vertical,
    required this.topToBottom,
    this.mouseCursor,
  });

  final ExpressiveComponentThemeData? style;
  final double value;
  final ValueChanged<double>? onChanged;
  final ValueChanged<double>? onChangeStart;
  final ValueChanged<double>? onChangeEnd;
  final double min;
  final double max;
  final int steps;
  final ExpressiveSliderSize size;
  final bool centered;
  final Widget? icon;
  final String Function(double value)? valueLabel;
  final bool enabled;
  final String? semanticLabel;
  final FocusNode? focusNode;
  final bool autofocus;
  final bool vertical;
  final bool topToBottom;

  final MouseCursor? mouseCursor;

  @override
  State<_SingleSlider> createState() => _SingleSliderState();
}

class _SingleSliderState extends State<_SingleSlider> {
  bool _pressed = false;
  bool _hovered = false;
  bool _dragging = false;
  bool _focused = false;

  /// How far the slider has been moved.
  double _raw = 0;

  /// Where it was pressed.
  double _pressAt = 0;

  /// The length of the slider.
  double _extent = 0;

  /// The last value it called with.
  double? _reported;

  bool get _enabled => widget.enabled && widget.onChanged != null;

  bool get _rtl =>
      !widget.vertical && Directionality.of(context) == TextDirection.rtl;

  /// Whether the values run from the right to the left, or from the bottom to
  /// the top.
  bool get _reverse => widget.vertical ? !widget.topToBottom : _rtl;

  List<double> get _ticks => _tickFractions(widget.steps);

  /// Where the pointer is on the slider.
  double _forward(Offset local) {
    final along = widget.vertical ? local.dy : local.dx;
    return _reverse ? _extent - along : along;
  }

  /// Moves the slider by [delta].
  void _dispatch(double delta) {
    const thumb = ExpressiveSliderTokens.handleWidth;
    final maxPx = math.max(_extent - thumb / 2, 0.0);
    final minPx = math.min(thumb / 2, maxPx);
    _raw += delta;
    final value = _lerp(widget.min, widget.max, _fraction(minPx, maxPx, _raw));
    _report(_snap(value, _ticks, widget.min, widget.max));
  }

  void _report(double value) {
    _reported = value;
    if (value != widget.value) widget.onChanged?.call(value);
  }

  void _finish() => widget.onChangeEnd?.call(_reported ?? widget.value);

  void _down(PointerDownEvent event) {
    if (!_enabled) return;
    setState(() => _pressed = true);
    _pressAt = _forward(event.localPosition);
    _reported = widget.value;
  }

  void _up() {
    if (_pressed) setState(() => _pressed = false);
  }

  void _tap() {
    widget.onChangeStart?.call(widget.value);
    _raw = _pressAt;
    _dispatch(0);
    if (!_dragging) _finish();
  }

  void _dragStart(DragStartDetails details) {
    setState(() => _dragging = true);
    widget.onChangeStart?.call(widget.value);
    _raw = _forward(details.localPosition);
    _dispatch(0);
  }

  void _dragUpdate(DragUpdateDetails details) {
    final delta = widget.vertical ? details.delta.dy : details.delta.dx;
    _dispatch(_reverse ? -delta : delta);
  }

  void _dragEnd() {
    if (!_dragging) return;
    setState(() => _dragging = false);
    _finish();
  }

  double _keyTarget(_KeyAction action) {
    if (action.toEnd != null) return action.toEnd! ? widget.max : widget.min;
    final delta = _keyDelta(widget.min, widget.max, widget.steps);
    return (widget.value + action.steps * delta).clamp(widget.min, widget.max);
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (!_enabled) return KeyEventResult.ignored;
    final action = _keyAction(
      event.logicalKey,
      vertical: widget.vertical,
      reverse: _reverse,
      stepsCount: widget.steps,
    );
    if (action == null) return KeyEventResult.ignored;
    if (event is KeyUpEvent) {
      _finish();
    } else {
      _report(_keyTarget(action));
    }
    return KeyEventResult.handled;
  }

  void _semanticStep(int direction) {
    _report(_keyTarget((steps: direction, toEnd: null)));
    _finish();
  }

  String _describe(double value) =>
      widget.valueLabel?.call(value) ?? _semanticValue(context, value);

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final enabled = _enabled;
    final states = <WidgetState>{
      if (!enabled) WidgetState.disabled,
      if (_pressed) WidgetState.pressed,
      if (_dragging) WidgetState.dragged,
      if (_hovered) WidgetState.hovered,
      if (_focused) WidgetState.focused,
    };
    final resolved = t.sliderTheme.layeredUnder(widget.style);
    final colors = _SliderColors.of(t, resolved, states);
    final vertical = widget.vertical;
    final size = widget.size;
    final thickness = t.density.height(size.trackHeight, minimum: 8);
    final corner = size.corner == null
        ? null
        : t.shapes.corner(size.corner!).topStart.dp;
    // The handle's box: ExpressiveSliderTokens' width along the track, the size's
    // handle across it (Compose's ThumbSize / VerticalThumbSize).
    const thumbAlong = ExpressiveSliderTokens.handleWidth;
    final thumbAcross = math.max(
      ExpressiveSliderTokens.handleHeight,
      thickness + ExpressiveSliderTokens.activeHandlePadding * 2,
    );
    final thumbBox = vertical
        ? Size(thumbAcross, thumbAlong)
        : Size(thumbAlong, thumbAcross);
    final narrowed = _pressed || _dragging || _focused;
    final fraction = _fraction(
      widget.min,
      widget.max,
      widget.value.clamp(widget.min, widget.max),
    );
    final ticks = _ticks;
    final delta = _keyDelta(widget.min, widget.max, widget.steps);
    final up = (widget.value + delta).clamp(widget.min, widget.max);
    final down = (widget.value - delta).clamp(widget.min, widget.max);
    final label = widget.valueLabel;

    final slider = LayoutBuilder(
      builder: (context, constraints) {
        final extent = vertical ? constraints.maxHeight : constraints.maxWidth;
        assert(
          extent.isFinite,
          'An Expressive slider needs a bounded '
          '${vertical ? 'height' : 'width'}.',
        );
        _extent = extent;
        final trackLength = math.max(extent - thumbAlong, 0.0);
        final across = math.max(
          vertical ? constraints.minWidth : constraints.minHeight,
          math.max(thickness, thumbAcross),
        );
        final along = _handleOffset(
          trackLength,
          fraction,
          corner ?? thickness / 2,
          ticks,
        );
        // The handle's leading edge along the layout axis.
        final handleStart = _reverse ? extent - along - thumbAlong : along;
        // The track starts half a handle in; track and handle are centred
        // across the slider.
        final trackInset = thumbAlong / 2;
        final trackAcross = (across - thickness) / 2;
        final handleAcross = (across - thumbAcross) / 2;
        final trackRect = vertical
            ? Rect.fromLTWH(trackAcross, trackInset, thickness, trackLength)
            : Rect.fromLTWH(trackInset, trackAcross, trackLength, thickness);
        final handleRect = vertical
            ? Rect.fromLTWH(handleAcross, handleStart, thumbAcross, thumbAlong)
            : Rect.fromLTWH(handleStart, handleAcross, thumbAlong, thumbAcross);
        final painter = _TrackPainter(
          ticks: ticks,
          activeStart: 0,
          activeEnd: fraction,
          inactiveTrackColor: colors.trackColor(enabled, active: false),
          activeTrackColor: colors.trackColor(enabled, active: true),
          inactiveTickColor: colors.tickColor(enabled, active: false),
          activeTickColor: colors.tickColor(enabled, active: true),
          startThumb: widget.centered && fraction <= 0.5 ? thumbAlong : 0,
          endThumb: !widget.centered || fraction >= 0.5 ? thumbAlong : 0,
          startGap: widget.centered
              ? ExpressiveSliderTokens.activeHandleLeadingSpace
              : 0,
          endGap: ExpressiveSliderTokens.activeHandleLeadingSpace,
          corner: corner,
          isRange: false,
          // Compose's default horizontal Track does not shrink corners;
          // the sized, vertical and centred tracks do.
          cornerShrinking: vertical || widget.centered || corner != null,
          vertical: vertical,
          flipVertical: vertical && !widget.topToBottom,
          rtl: _rtl,
          centered: widget.centered,
        );
        final icon = _insetIcon(
          colors,
          enabled,
          trackRect,
          trackLength,
          along,
          thumbAlong,
          resolved.iconSize?.resolve(states),
        );
        return SizedBox(
          width: vertical ? across : extent,
          height: vertical ? extent : across,
          child: Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              Positioned.fromRect(
                rect: trackRect,
                child: CustomPaint(painter: painter),
              ),
              ?icon,
              Positioned.fromRect(
                rect: handleRect,
                child: _Handle(
                  box: thumbBox,
                  vertical: vertical,
                  narrowed: narrowed,
                  color: colors.thumbColor(enabled),
                  enabled: enabled,
                  focused: _focused,
                  dragged: _dragging,
                  mouseCursor: widget.mouseCursor,
                ),
              ),
              if (label != null && !vertical)
                _indicatorAbove(
                  handleRect,
                  label(widget.value),
                  narrowed && enabled,
                ),
            ],
          ),
        );
      },
    );

    return _SliderFrame(
      style: resolved,
      states: states,
      vertical: vertical,
      mouseCursor: widget.mouseCursor,
      onHoverChanged: (hovered) => setState(() => _hovered = hovered),
      child: Semantics(
        slider: true,
        label: widget.semanticLabel,
        value: _describe(widget.value),
        increasedValue: _describe(up),
        decreasedValue: _describe(down),
        enabled: enabled,
        onIncrease: enabled && up != widget.value
            ? () => _semanticStep(1)
            : null,
        onDecrease: enabled && down != widget.value
            ? () => _semanticStep(-1)
            : null,
        child: RawArrowKeyControl(
          child: Focus(
            focusNode: widget.focusNode,
            autofocus: widget.autofocus,
            canRequestFocus: enabled,
            onKeyEvent: _key,
            onFocusChange: (focused) => setState(() => _focused = focused),
            // The slider is told to step through its own semantics (as
            // Compose's `setProgress`): the pointer's tap and drag are not
            // actions of their own, and a disabled slider has none.
            child: RawDragEscape<double>(
              value: widget.value,
              onEscape: enabled
                  ? (before) => widget.onChanged!(_reported = before)
                  : null,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                dragStartBehavior: DragStartBehavior.down,
                onTap: enabled ? _tap : null,
                onTapCancel: enabled ? _up : null,
                onHorizontalDragStart: enabled && !vertical ? _dragStart : null,
                onHorizontalDragUpdate: enabled && !vertical
                    ? _dragUpdate
                    : null,
                onHorizontalDragEnd: enabled && !vertical
                    ? (_) => _dragEnd()
                    : null,
                onHorizontalDragCancel: enabled && !vertical ? _dragEnd : null,
                onVerticalDragStart: enabled && vertical ? _dragStart : null,
                onVerticalDragUpdate: enabled && vertical ? _dragUpdate : null,
                onVerticalDragEnd: enabled && vertical
                    ? (_) => _dragEnd()
                    : null,
                onVerticalDragCancel: enabled && vertical ? _dragEnd : null,
                child: Listener(
                  behavior: HitTestBehavior.opaque,
                  onPointerDown: _down,
                  onPointerUp: (_) => _up(),
                  onPointerCancel: (_) => _up(),
                  child: ExpressiveMinimumInteractiveSize(child: slider),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The icon in the track, or beside the handle when there is no room.
  Widget? _insetIcon(
    _SliderColors colors,
    bool enabled,
    Rect trackRect,
    double trackLength,
    double along,
    double thumbAlong,
    double? customIconSize,
  ) {
    final glyph = widget.icon;
    final iconSize = customIconSize ?? widget.size.iconSize;
    if (glyph == null || iconSize == null) return null;
    if (widget.vertical || widget.centered) return null;
    const padding = ExpressiveSpacing.s10;
    final gap =
        thumbAlong / 2 + ExpressiveSliderTokens.activeHandleLeadingSpace;
    final double forward;
    final bool onActive;
    if (iconSize + padding * 2 <= along - gap) {
      forward = padding;
      onActive = true;
    } else if (along + gap + padding + iconSize <= trackLength) {
      forward = along + gap + padding;
      onActive = false;
    } else {
      return null;
    }
    return Positioned(
      left: _rtl
          ? trackRect.right - forward - iconSize
          : trackRect.left + forward,
      top: trackRect.center.dy - iconSize / 2,
      child: IgnorePointer(
        child: expressivePlainIconChild(
          glyph,
          size: iconSize,
          color: colors.tickColor(enabled, active: onActive),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Range slider
// ---------------------------------------------------------------------------

/// A slider with two handles, to choose a range.
///
/// ```dart
/// ExpressiveRangeSlider(start: low, end: high, min: 0, max: 500, onChanged: (s, e) => setState(() { low = s; high = e; }))
/// ```
class ExpressiveRangeSlider extends StatefulWidget {
  /// A slider from [min] to [max], with the range from [start] to [end].
  const ExpressiveRangeSlider({
    required this.start,
    required this.end,
    required this.onChanged,
    this.onChangeEnd,
    this.style,
    this.min = 0,
    this.max = 1,
    this.steps = 0,
    this.size = ExpressiveSliderSize.extraSmall,
    this.valueLabel,
    this.startSemanticLabel,
    this.endSemanticLabel,
    super.key,
    this.mouseCursor,
  }) : assert(steps >= 0, 'steps should be >= 0'),
       assert(min <= max, 'min must not exceed max'),
       assert(start <= end, 'start must not pass end'),
       assert(
         start >= min && end <= max,
         'start and end must lie between min and max',
       );

  /// The lower value of the range.
  final double start;

  /// The higher value of the range.
  final double end;

  /// Called with both values while they change; null disables it.
  final void Function(double start, double end)? onChanged;

  /// Called with both values when the user is done.
  final void Function(double start, double end)? onChangeEnd;

  /// The value at the start.
  final double min;

  /// The value at the end.
  final double max;

  /// How many fixed values there are between [min] and [max], without these
  /// two; 0 allows every value.
  final int steps;

  /// How thick it is.
  final ExpressiveSliderSize size;

  /// Writes a value, for a screen reader and above its handle while it moves.
  /// When null, nothing is above the handles.
  final String Function(double value)? valueLabel;

  /// Whether it can be used.
  bool get enabled => onChanged != null;

  /// The name of the lower handle for a screen reader.
  final String? startSemanticLabel;

  /// The name of the higher handle for a screen reader.
  final String? endSemanticLabel;

  /// Its style, over [ExpressiveThemeData.sliderTheme].
  ///
  /// Doesn't use `iconSize`, `iconColor`, `alignment`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final ExpressiveComponentThemeData? style;

  /// The mouse cursor. A [WidgetStateMouseCursor] can differ while it is
  /// dragged or disabled.
  final MouseCursor? mouseCursor;

  @override
  State<ExpressiveRangeSlider> createState() => _RangeSliderState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('start', start))
      ..add(DoubleProperty('end', end))
      ..add(
        ObjectFlagProperty<void Function(double start, double end)?>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(
        ObjectFlagProperty<void Function(double start, double end)?>.has(
          'onChangeEnd',
          onChangeEnd,
        ),
      )
      ..add(DoubleProperty('min', min, defaultValue: 0))
      ..add(DoubleProperty('max', max, defaultValue: 1))
      ..add(IntProperty('steps', steps, defaultValue: 0))
      ..add(
        EnumProperty<ExpressiveSliderSize>(
          'size',
          size,
          defaultValue: ExpressiveSliderSize.extraSmall,
        ),
      )
      ..add(
        ObjectFlagProperty<String Function(double value)?>.has(
          'valueLabel',
          valueLabel,
        ),
      )
      ..add(
        StringProperty(
          'startSemanticLabel',
          startSemanticLabel,
          defaultValue: null,
        ),
      )
      ..add(
        StringProperty(
          'endSemanticLabel',
          endSemanticLabel,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      );
    properties.add(
      DiagnosticsProperty<MouseCursor>(
        'mouseCursor',
        mouseCursor,
        defaultValue: null,
      ),
    );
  }
}

class _RangeSliderState extends State<ExpressiveRangeSlider> {
  bool _pressed = false;
  bool _hovered = false;
  bool _dragging = false;
  bool _startFocused = false;
  bool _endFocused = false;

  /// Whether the lower handle is held.
  bool _draggingStart = false;

  /// Whether the direction of the drag decides which handle moves.
  bool _pickOnMove = false;

  /// How far a pointer moves before it is a drag.
  double _slop = kTouchSlop;
  double _rawStart = 0;
  double _rawEnd = 0;
  double _pressAt = 0;
  double _width = 0;
  ({double start, double end})? _reported;

  bool get _enabled => widget.enabled && widget.onChanged != null;

  bool get _rtl => Directionality.of(context) == TextDirection.rtl;

  List<double> get _ticks => _tickFractions(widget.steps);

  double get _startValue => widget.start.clamp(widget.min, widget.max);

  double get _endValue => widget.end.clamp(_startValue, widget.max);

  double get _maxPx =>
      math.max(_width - ExpressiveSliderTokens.handleWidth / 2, 0.0);

  double get _minPx => math.min(ExpressiveSliderTokens.handleWidth / 2, _maxPx);

  double _toPx(double value) =>
      _lerp(_minPx, _maxPx, _fraction(widget.min, widget.max, value));

  double _toValue(double px) =>
      _lerp(widget.min, widget.max, _fraction(_minPx, _maxPx, px));

  /// Moves the handles to their values.
  void _sync() {
    _rawStart = _toPx(_startValue);
    _rawEnd = _toPx(_endValue);
  }

  /// Moves the held handle by [offset].
  void _onDrag(bool isStart, double offset) {
    if (isStart) {
      _rawStart += offset;
      _rawEnd = _toPx(_endValue);
      final start = _snap(
        _toValue(_rawStart.clamp(_minPx, _rawEnd)),
        _ticks,
        widget.min,
        widget.max,
      );
      _report(math.min(start, _endValue), _endValue);
    } else {
      _rawEnd += offset;
      _rawStart = _toPx(_startValue);
      final end = _snap(
        _toValue(_rawEnd.clamp(_rawStart, _maxPx)),
        _ticks,
        widget.min,
        widget.max,
      );
      _report(_startValue, math.max(end, _startValue));
    }
  }

  void _report(double start, double end) {
    _reported = (start: start, end: end);
    if (start != widget.start || end != widget.end) {
      widget.onChanged?.call(start, end);
    }
  }

  void _finish() {
    final r = _reported ?? (start: widget.start, end: widget.end);
    widget.onChangeEnd?.call(r.start, r.end);
  }

  double _forward(Offset local) => _rtl ? _width - local.dx : local.dx;

  /// Takes the handle that is nearer.
  void _down(PointerDownEvent event) {
    if (!_enabled) return;
    _sync();
    final pos = _forward(event.localPosition);
    final diffStart = (_rawStart - pos).abs();
    final diffEnd = (_rawEnd - pos).abs();
    _draggingStart = diffStart != diffEnd
        ? diffStart < diffEnd
        : _rawStart > pos;
    _pressAt = pos;
    _slop = computeHitSlop(
      event.kind,
      MediaQuery.maybeGestureSettingsOf(context),
    );
    _reported = null;
    setState(() => _pressed = true);
  }

  void _up() {
    if (_pressed) setState(() => _pressed = false);
  }

  void _tap() {
    _onDrag(_draggingStart, _pressAt - (_draggingStart ? _rawStart : _rawEnd));
    _finish();
  }

  void _dragStart(DragStartDetails details) {
    setState(() => _dragging = true);
    // Handles one on the other: the drag's direction picks which one moves
    // (backward the start, forward the end), so the two always part.
    _pickOnMove =
        (_rawStart - _pressAt).abs() < _slop &&
        (_rawEnd - _pressAt).abs() < _slop;
    if (_pickOnMove) return;
    final pos = _forward(details.localPosition);
    _onDrag(_draggingStart, pos - (_draggingStart ? _rawStart : _rawEnd));
  }

  void _dragUpdate(DragUpdateDetails details) {
    final dx = details.delta.dx;
    final forward = _rtl ? -dx : dx;
    if (_pickOnMove) {
      _pickOnMove = false;
      setState(() => _draggingStart = forward < 0);
      _onDrag(
        _draggingStart,
        _pressAt - (_draggingStart ? _rawStart : _rawEnd),
      );
    }
    _onDrag(_draggingStart, forward);
  }

  void _dragEnd() {
    if (!_dragging) return;
    setState(() => _dragging = false);
    _finish();
  }

  KeyEventResult _key(bool isStart, KeyEvent event) {
    if (!_enabled) return KeyEventResult.ignored;
    final action = _keyAction(
      event.logicalKey,
      vertical: false,
      reverse: _rtl,
      stepsCount: widget.steps,
    );
    if (action == null) return KeyEventResult.ignored;
    if (event is KeyUpEvent) {
      _finish();
    } else {
      _step(isStart, action);
    }
    return KeyEventResult.handled;
  }

  /// Moves one handle with a key.
  void _step(bool isStart, _KeyAction action) {
    final delta = _keyDelta(widget.min, widget.max, widget.steps);
    if (isStart) {
      final next = action.toEnd != null
          ? (action.toEnd! ? _endValue : widget.min)
          : (_startValue + action.steps * delta).clamp(widget.min, _endValue);
      _report(next, _endValue);
    } else {
      final next = action.toEnd != null
          ? (action.toEnd! ? widget.max : _startValue)
          : (_endValue + action.steps * delta).clamp(_startValue, widget.max);
      _report(_startValue, next);
    }
  }

  String _describe(double value) =>
      widget.valueLabel?.call(value) ?? _semanticValue(context, value);

  /// One handle.
  Widget _handleNode({
    required bool isStart,
    required Rect rect,
    required bool narrowed,
    required Color color,
  }) {
    final value = isStart ? _startValue : _endValue;
    final delta = _keyDelta(widget.min, widget.max, widget.steps);
    final lower = isStart ? widget.min : _startValue;
    final upper = isStart ? _endValue : widget.max;
    final up = (value + delta).clamp(lower, upper);
    final down = (value - delta).clamp(lower, upper);
    final enabled = _enabled;
    void semanticStep(int direction) {
      _step(isStart, (steps: direction, toEnd: null));
      _finish();
    }

    return Positioned.fromRect(
      rect: rect,
      child: Semantics(
        slider: true,
        label: isStart
            ? widget.startSemanticLabel ??
                  ExpressiveLocalizations.of(context).rangeStart
            : widget.endSemanticLabel ??
                  ExpressiveLocalizations.of(context).rangeEnd,
        value: _describe(value),
        increasedValue: _describe(up),
        decreasedValue: _describe(down),
        enabled: enabled,
        onIncrease: enabled && up != value ? () => semanticStep(1) : null,
        onDecrease: enabled && down != value ? () => semanticStep(-1) : null,
        child: RawArrowKeyControl(
          child: Focus(
            canRequestFocus: enabled,
            onKeyEvent: (_, event) => _key(isStart, event),
            onFocusChange: (focused) => setState(() {
              if (isStart) {
                _startFocused = focused;
              } else {
                _endFocused = focused;
              }
            }),
            child: _Handle(
              box: rect.size,
              vertical: false,
              narrowed: narrowed,
              color: color,
              enabled: enabled,
              focused: isStart ? _startFocused : _endFocused,
              dragged: _dragging,
              mouseCursor: widget.mouseCursor,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final enabled = _enabled;
    final states = <WidgetState>{
      if (!enabled) WidgetState.disabled,
      if (_pressed) WidgetState.pressed,
      if (_dragging) WidgetState.dragged,
      if (_hovered) WidgetState.hovered,
      if (_startFocused || _endFocused) WidgetState.focused,
    };
    final resolved = t.sliderTheme.layeredUnder(widget.style);
    final colors = _SliderColors.of(t, resolved, states);
    final size = widget.size;
    final thickness = t.density.height(size.trackHeight, minimum: 8);
    final corner = size.corner == null
        ? null
        : t.shapes.corner(size.corner!).topStart.dp;
    final box = Size(
      ExpressiveSliderTokens.handleWidth,
      math.max(
        ExpressiveSliderTokens.handleHeight,
        thickness + ExpressiveSliderTokens.activeHandlePadding * 2,
      ),
    );
    final ticks = _ticks;
    final startFraction = _fraction(widget.min, widget.max, _startValue);
    final endFraction = _fraction(widget.min, widget.max, _endValue);
    final held = _pressed || _dragging;
    final startNarrowed = (held && _draggingStart) || _startFocused;
    final endNarrowed = (held && !_draggingStart) || _endFocused;
    final label = widget.valueLabel;

    final slider = LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        assert(width.isFinite, 'An Expressive slider needs a bounded width.');
        _width = width;
        if (!_dragging) _sync();
        final trackLength = math.max(width - box.width, 0.0);
        final height = math.max(
          constraints.minHeight,
          math.max(thickness, box.height),
        );
        // RangeSliderImpl places the handles by half the track's thickness
        // (its CornerSizeAlignmentLine), whatever corner the track draws.
        final layoutCorner = thickness / 2;
        double left(double fraction) {
          final along = _handleOffset(
            trackLength,
            fraction,
            layoutCorner,
            ticks,
          );
          return _rtl ? width - along - box.width : along;
        }

        final top = (height - box.height) / 2;
        final startRect = Offset(left(startFraction), top) & box;
        final endRect = Offset(left(endFraction), top) & box;
        final trackInset = box.width / 2;
        final trackTop = (height - thickness) / 2;
        final trackRect = Rect.fromLTWH(
          trackInset,
          trackTop,
          trackLength,
          thickness,
        );
        return SizedBox(
          width: width,
          height: height,
          child: Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              Positioned.fromRect(
                rect: trackRect,
                child: CustomPaint(
                  painter: _TrackPainter(
                    ticks: ticks,
                    activeStart: startFraction,
                    activeEnd: endFraction,
                    inactiveTrackColor: colors.trackColor(
                      enabled,
                      active: false,
                    ),
                    activeTrackColor: colors.trackColor(enabled, active: true),
                    inactiveTickColor: colors.tickColor(enabled, active: false),
                    activeTickColor: colors.tickColor(enabled, active: true),
                    startThumb: box.width,
                    endThumb: box.width,
                    startGap: ExpressiveSliderTokens.activeHandleLeadingSpace,
                    endGap: ExpressiveSliderTokens.activeHandleLeadingSpace,
                    corner: corner,
                    isRange: true,
                    cornerShrinking: false,
                    vertical: false,
                    flipVertical: false,
                    rtl: _rtl,
                    centered: false,
                  ),
                ),
              ),
              _handleNode(
                isStart: true,
                rect: startRect,
                narrowed: startNarrowed,
                color: colors.thumbColor(enabled),
              ),
              _handleNode(
                isStart: false,
                rect: endRect,
                narrowed: endNarrowed,
                color: colors.thumbColor(enabled),
              ),
              if (label != null) ...<Widget>[
                _indicatorAbove(
                  startRect,
                  label(_startValue),
                  startNarrowed && enabled,
                ),
                _indicatorAbove(
                  endRect,
                  label(_endValue),
                  endNarrowed && enabled,
                ),
              ],
            ],
          ),
        );
      },
    );

    // Each thumb is its own node, stepped through its semantics: the
    // track's tap and drag are not actions of their own.
    return _SliderFrame(
      style: resolved,
      states: states,
      mouseCursor: widget.mouseCursor,
      onHoverChanged: (hovered) => setState(() => _hovered = hovered),
      child: RawDragEscape<({double start, double end})>(
        value: (start: widget.start, end: widget.end),
        onEscape: enabled
            ? (before) {
                _reported = before;
                widget.onChanged!(before.start, before.end);
              }
            : null,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          dragStartBehavior: DragStartBehavior.down,
          onTap: enabled ? _tap : null,
          onTapCancel: enabled ? _up : null,
          onHorizontalDragStart: enabled ? _dragStart : null,
          onHorizontalDragUpdate: enabled ? _dragUpdate : null,
          onHorizontalDragEnd: enabled ? (_) => _dragEnd() : null,
          onHorizontalDragCancel: enabled ? _dragEnd : null,
          child: Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: _down,
            onPointerUp: (_) => _up(),
            onPointerCancel: (_) => _up(),
            child: _RangeTarget(child: slider),
          ),
        ),
      ),
    );
  }
}

/// The area that takes the taps.
class _RangeTarget extends StatelessWidget {
  const _RangeTarget({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => ExpressiveGroupTapTarget(
    minSize: ExpressiveMinimumInteractiveSize.minimumSizeAt(context),
    child: child,
  );
}

// One cursor from a slider's states, as ui_core's RawRangeSlider: the given
// one at the states; else the arrow while off, grabbing while dragged (over
// the handles and the track alike: a quick hand is past a handle before a
// frame brings it), a grab over a handle and a click over the track.
MouseCursor _sliderCursor(
  MouseCursor? given,
  Set<WidgetState> states, {
  required bool handle,
}) {
  if (given != null) return WidgetStateProperty.resolveAs(given, states);
  if (states.contains(WidgetState.disabled)) return SystemMouseCursors.basic;
  if (states.contains(WidgetState.dragged)) return SystemMouseCursors.grabbing;
  return handle ? SystemMouseCursors.grab : SystemMouseCursors.click;
}

class _SliderFrame extends StatelessWidget {
  const _SliderFrame({
    required this.style,
    required this.states,
    required this.onHoverChanged,
    required this.child,
    this.vertical = false,
    this.mouseCursor,
  });
  final ExpressiveComponentThemeData style;
  final Set<WidgetState> states;

  /// Whether the slider is upright.
  final bool vertical;
  final ValueChanged<bool> onHoverChanged;
  final MouseCursor? mouseCursor;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final minimum = style.minimumSize?.resolve(states) ?? Size.zero;
    // Along the track a style's own and most length hold; across it the
    // slider keeps its handle's height (its least size only grows it).
    Size? along(Size? size) => size == null
        ? null
        : vertical
        ? Size(double.infinity, size.height)
        : Size(size.width, double.infinity);
    final constraints = expressiveSizeConstraints(
      minimum,
      along(style.maximumSize?.resolve(states)),
      along(style.fixedSize?.resolve(states)),
    )!;
    return MouseRegion(
      cursor: _sliderCursor(mouseCursor, states, handle: false),
      onEnter: (_) => onHoverChanged(true),
      onExit: (_) => onHoverChanged(false),
      child: ConstrainedBox(
        constraints: constraints,
        child: Padding(
          padding: style.padding?.resolve(states) ?? EdgeInsets.zero,
          child: ExpressiveStyleScope(
            style: style,
            states: states,
            inset: EdgeInsets.zero,
            child: child,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Quantity stepper
// ---------------------------------------------------------------------------

/// A whole number with buttons for less and more, such as a number of guests.
///
/// Holding a button goes on. A button is disabled at [min] or [max].
///
/// ```dart
/// ExpressiveNumberField(value: guests, min: 1, max: 8, labelText: 'Guests', onChanged: (v) => setState(() => guests = v))
/// ```
class ExpressiveNumberField extends StatefulWidget {
  /// A field at [value].
  const ExpressiveNumberField({
    required this.value,
    required this.onChanged,
    this.style,
    this.min = 0,
    this.max = 99,
    this.step = 1,
    this.labelText,
    this.format,
    this.errorText,
    super.key,
  }) : assert(min <= max, 'min must not exceed max'),
       assert(step > 0, 'step must be positive');

  /// The number.
  final int value;

  /// The style of the buttons and the number, over
  /// [ExpressiveThemeData.numberFieldTheme].
  ///
  /// Also uses `mouseCursor` and `tapTargetSize`.
  final ExpressiveComponentThemeData? style;

  /// Called with the new number; null disables it.
  final ValueChanged<int>? onChanged;

  /// The lowest number.
  final int min;

  /// The highest number.
  final int max;

  /// How much a press changes it.
  final int step;

  /// The name for a screen reader; "Quantity" when null. It isn't shown.
  final String? labelText;

  /// Writes the number, such as with a unit; null writes only the number.
  final String Function(int value)? format;

  /// Whether it can be used.
  bool get enabled => onChanged != null;

  @override
  State<ExpressiveNumberField> createState() => _QuantityStepperState();

  /// The error text under it; null when there is no error. In an
  /// [ExpressiveFormField], give it to the field instead.
  final String? errorText;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('value', value))
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<ValueChanged<int>?>.has('onChanged', onChanged))
      ..add(IntProperty('min', min, defaultValue: 0))
      ..add(IntProperty('max', max, defaultValue: 99))
      ..add(IntProperty('step', step, defaultValue: 1))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(
        ObjectFlagProperty<String Function(int value)?>.has('format', format),
      )
      ..add(StringProperty('errorText', errorText, defaultValue: null));
  }
}

class _QuantityStepperState extends State<ExpressiveNumberField> {
  /// The time between two changes while a button is held.
  static final Duration _repeat = kLongPressTimeout ~/ 5;

  Timer? _timer;

  /// The number while a button is held.
  int? _held;

  /// Whether the press has changed the number already.
  bool _pointerStepped = false;

  bool get _enabled => widget.enabled && widget.onChanged != null;

  @override
  void didUpdateWidget(ExpressiveNumberField old) {
    super.didUpdateWidget(old);
    if (!_enabled || widget.min != old.min || widget.max != old.max) _stop();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
    _held = null;
  }

  /// Changes the number once. Returns false at the end.
  bool _change(int direction) {
    if (!_enabled) return false;
    final from = _held ?? widget.value;
    final next = (from + direction * widget.step).clamp(widget.min, widget.max);
    if (next == from) return false;
    _held = next;
    // ui_core's step moment: an app swaps or silences it in a
    // RawHapticsScope.
    RawHaptics.of(context).selectionChanged?.call();
    widget.onChanged!(next);
    return true;
  }

  /// Changes the number, and goes on while the button is held.
  void _start(int direction) {
    _stop();
    _pointerStepped = true;
    if (!_change(direction)) return;
    _timer = Timer(kLongPressTimeout, () {
      if (!_change(direction)) return _stop();
      _timer = Timer.periodic(_repeat, (_) {
        if (!_change(direction)) _stop();
      });
    });
  }

  void _release() {
    _stop();
    // The tap that ends this press runs after the pointer event; forget
    // the press once it has.
    scheduleMicrotask(() => _pointerStepped = false);
  }

  /// Changes the number from a key or a screen reader.
  void _activate(int direction) {
    if (_pointerStepped) {
      _pointerStepped = false;
      return;
    }
    _stop();
    _change(direction);
    _held = null;
  }

  Widget _button(BuildContext context, int direction) {
    final t = context.expressiveTheme;
    final canStep =
        _enabled &&
        (direction < 0 ? widget.value > widget.min : widget.value < widget.max);
    // In error (its own, or a field's round it) the circles take the error
    // container, as Material marks a part in error.
    final wrong = RawInputDecorator.isErrorOf(context);
    final container = canStep && wrong
        ? t.colors.errorContainer
        : canStep
        ? t.colors.role(ExpressiveFilledTonalIconButtonTokens.containerColor)
        : t.colors
              .role(
                ExpressiveFilledTonalIconButtonTokens.disabledContainerColor,
              )
              .withValues(
                alpha: ExpressiveFilledTonalIconButtonTokens
                    .disabledContainerOpacity,
              );
    final content = canStep && wrong
        ? t.colors.onErrorContainer
        : canStep
        ? t.colors.role(ExpressiveFilledTonalIconButtonTokens.color)
        : t.colors
              .role(ExpressiveFilledTonalIconButtonTokens.disabledColor)
              .withValues(
                alpha: ExpressiveFilledTonalIconButtonTokens.disabledOpacity,
              );
    return Listener(
      onPointerDown: canStep ? (_) => _start(direction) : null,
      onPointerUp: (_) => _release(),
      onPointerCancel: (_) => _release(),
      child: ExpressivePressable(
        style: widget.style,
        componentStyle: t.numberFieldTheme,
        shapes: ExpressivePressShapes(
          shape: t.shapes.of(
            ExpressiveSmallIconButtonTokens.containerShapeRound,
          ),
          pressed: t.shapes.of(
            ExpressiveSmallIconButtonTokens.pressedContainerShape,
          ),
        ),
        motion: ExpressiveIconButtonBehavior.pressMotion,
        color: container,
        contentColor: content,
        onPressed: canStep ? () => _activate(direction) : null,
        // Each circle on its own end of the stepper, its target inward.
        tapTargetAlignment: direction < 0
            ? AlignmentDirectional.centerStart
            : AlignmentDirectional.centerEnd,
        semanticLabel: (direction < 0
            ? ExpressiveLocalizations.of(context).decrease
            : ExpressiveLocalizations.of(context).increase)(_label(context)),
        child: ExpressiveStyledContent(
          minimumSize: const Size.square(
            ExpressiveSmallIconButtonTokens.containerHeight,
          ),
          iconSize: ExpressiveSmallIconButtonTokens.iconSize,
          child: ExpressiveGlyph(
            direction < 0 ? RawGlyph.remove : RawGlyph.add,
          ),
        ),
      ),
    );
  }

  String _label(BuildContext context) =>
      widget.labelText ?? ExpressiveLocalizations.of(context).quantity;

  @override
  Widget build(BuildContext context) {
    final errorText = widget.errorText;
    if (errorText == null) return RawStepButtons(child: _stepper(context));
    // The field writes the message; the number inside it takes the error.
    return ExpressiveFormField(
      errorText: errorText,
      enabled: _enabled,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: RawStepButtons(child: Builder(builder: _stepper)),
      ),
    );
  }

  Widget _stepper(BuildContext context) {
    final t = context.expressiveTheme;
    final text =
        widget.format?.call(widget.value) ??
        RawWidgetsLocalizations.of(context).formatDecimal(widget.value);
    final resolved = t.numberFieldTheme.layeredUnder(widget.style);
    // Its own error, or the error of a field round it.
    final wrong = RawInputDecorator.isErrorOf(context);
    final states = {
      ...expressiveComponentStates(enabled: _enabled),
      if (wrong) WidgetState.error,
    };
    final onSurface = wrong && _enabled ? t.colors.error : t.colors.onSurface;
    // The value is set in the labels' type (a button's labelLarge): one
    // size on the line, so it shares their baseline and their middle.
    final valueStyle = t.type.labelLarge
        .copyWith(
          color: _enabled
              ? onSurface
              : onSurface.withValues(
                  alpha: ExpressiveFilledTonalIconButtonTokens.disabledOpacity,
                ),
          fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
        )
        .merge(resolved.textStyle?.resolve(states))
        .copyWith(
          // In error the number takes the error colour over the style's.
          color: wrong && _enabled
              ? t.colors.error
              : resolved.foregroundColor?.resolve(states),
        );
    final value = ExcludeSemantics(
      child: Padding(
        padding: t.density.padding(
          const EdgeInsets.symmetric(horizontal: ExpressiveSpacing.s8),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: valueStyle,
        ),
      ),
    );
    return Semantics(
      container: true,
      label: _label(context),
      value: text,
      validationResult: wrong
          ? SemanticsValidationResult.invalid
          : SemanticsValidationResult.none,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final decrease = _button(context, -1);
          final increase = _button(context, 1);
          if (constraints.maxWidth < ExpressiveSpacing.s48 * 3) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                value,
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [decrease, increase],
                ),
              ],
            );
          }
          // The end circles stand on the stepper's own edges (a row's
          // keyline), their touch targets growing inward.
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              decrease,
              Flexible(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: ExpressiveSpacing.s48,
                  ),
                  child: value,
                ),
              ),
              increase,
            ],
          );
        },
      ),
    );
  }
}
