/// Controls as on recording equipment: [StudioFader], [StudioKnob] and
/// [StudioMeter].
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'lettering.dart';
import 'signature.dart';
import 'surface.dart';
import 'theme.dart';
import 'parts/on_glass.dart';

export 'package:ui_core/ui_core.dart' show RawMeterPart;

// A value control's keyboard: the arrows step it, Page Up and Down by a
// tenth, Home and End to its ends.
class _StepIntent extends Intent {
  const _StepIntent(this.by, {this.page = false, this.toEnd = false});

  final double by;
  final bool page;
  final bool toEnd;
}

Map<ShortcutActivator, Intent> _stepKeys(bool rtl, Axis axis) => {
  SingleActivator(
    axis == Axis.vertical
        ? LogicalKeyboardKey.arrowDown
        : (rtl ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.arrowLeft),
  ): const _StepIntent(
    -1,
  ),
  SingleActivator(
    axis == Axis.vertical
        ? LogicalKeyboardKey.arrowUp
        : (rtl ? LogicalKeyboardKey.arrowLeft : LogicalKeyboardKey.arrowRight),
  ): const _StepIntent(
    1,
  ),
  if (axis == Axis.horizontal) ...{
    const SingleActivator(LogicalKeyboardKey.arrowDown): const _StepIntent(-1),
    const SingleActivator(LogicalKeyboardKey.arrowUp): const _StepIntent(1),
  } else ...{
    SingleActivator(
      rtl ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.arrowLeft,
    ): const _StepIntent(
      -1,
    ),
    SingleActivator(
      rtl ? LogicalKeyboardKey.arrowLeft : LogicalKeyboardKey.arrowRight,
    ): const _StepIntent(
      1,
    ),
  },
  const SingleActivator(LogicalKeyboardKey.pageDown): const _StepIntent(
    -1,
    page: true,
  ),
  const SingleActivator(LogicalKeyboardKey.pageUp): const _StepIntent(
    1,
    page: true,
  ),
  const SingleActivator(LogicalKeyboardKey.home): const _StepIntent(
    -1,
    toEnd: true,
  ),
  const SingleActivator(LogicalKeyboardKey.end): const _StepIntent(
    1,
    toEnd: true,
  ),
};

/// A slider, whose slot is lit up to the knob, with marks beside it. Drag the
/// knob, press anywhere on the slot or use the arrow keys. A vertical one
/// starts at the bottom.
///
/// ```dart
/// StudioFader(value: position, max: length, onChanged: (v) => seek(v), semanticLabel: 'Position')
/// ```
class StudioFader extends StatefulWidget {
  /// A slider from [min] to [max], at [value].
  const StudioFader({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.axis = Axis.horizontal,
    this.ticks,
    this.onChangeStart,
    this.onChangeEnd,
    this.semanticLabel,
    this.semanticFormatter,
    this.focusNode,
    this.autofocus = false,
    this.style,
    this.mouseCursor,
  }) : assert(min < max),
       assert(divisions == null || divisions > 0);

  /// The value.
  final double value;

  /// Called as the value changes; null disables the slider.
  final ValueChanged<double>? onChanged;

  /// Called when a drag begins.
  final ValueChanged<double>? onChangeStart;

  /// Called when a drag ends.
  final ValueChanged<double>? onChangeEnd;

  /// The least value.
  final double min;

  /// The largest value.
  final double max;

  /// How many steps it has; null moves freely.
  final int? divisions;

  /// Whether it is horizontal or vertical.
  final Axis axis;

  /// How many marks it has; null uses [divisions], up to 20, or 10 when it
  /// moves freely.
  final int? ticks;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The value as a screen reader says it.
  final String Function(double value)? semanticFormatter;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Its style, over [StudioComponentThemes.fader].
  ///
  /// Doesn't use `foregroundColor`, `iconColor`, `padding`, `alignment`,
  /// `textStyle`, `iconSize`, `mouseCursor`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final StudioStyle? style;

  /// The height of the slot.
  static const double slot = 6;

  /// The size of the knob.
  static const Size cap = Size(18, 30);

  /// The mouse cursor. A [WidgetStateMouseCursor] can differ by state. Null
  /// shows a hand on the slot, an open hand on the knob and a closed one during
  /// a drag.
  final MouseCursor? mouseCursor;

  @override
  State<StudioFader> createState() => _StudioFaderState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min))
      ..add(DoubleProperty('max', max))
      ..add(EnumProperty<Axis>('axis', axis))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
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

class _StudioFaderState extends State<StudioFader> {
  bool _focused = false;
  FocusNode? _ownFocus;
  // The node the fader takes focus on when a pointer goes down on it.
  FocusNode get _focus =>
      widget.focusNode ?? (_ownFocus ??= FocusNode(debugLabel: 'StudioFader'));
  // Focus shows as ui_core's parts show it: after a key, not after a click
  // or a drag, and for a Tab after a mouse that came before any other input
  // (a trackpad on an iPad), which leaves the detector's highlight stale.
  late final RawFocusShown _focusShown = RawFocusShown((on) {
    if (mounted) setState(() => _focused = on);
  });

  @override
  void dispose() {
    _focusShown.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  bool _hovered = false;
  bool _held = false;
  // The last value of the drag, which can end before the app has shown it.
  late double _last = widget.value;

  double get _t =>
      ((widget.value - widget.min) / (widget.max - widget.min)).clamp(0.0, 1.0);

  double _snap(double v) {
    final d = widget.divisions;
    final c = v.clamp(widget.min, widget.max);
    if (d == null) return c;
    final step = (widget.max - widget.min) / d;
    return widget.min + ((c - widget.min) / step).round() * step;
  }

  double get _step {
    final d = widget.divisions;
    return (widget.max - widget.min) / (d ?? 20);
  }

  // Page Up and Page Down: a tenth of the slider, and a step at the least.
  double get _page => math.max(_step, (widget.max - widget.min) / 10);

  void _set(double v) {
    final next = _last = _snap(v);
    if (next != widget.value) widget.onChanged?.call(next);
  }

  double _valueAt(Offset local, Size size, bool rtl) {
    final along = widget.axis == Axis.horizontal;
    final capLen = StudioFader.cap.width;
    final length = (along ? size.width : size.height) - capLen;
    var p = ((along ? local.dx : local.dy) - capLen / 2) / length;
    if (along && rtl) p = 1 - p;
    if (!along) p = 1 - p;
    return widget.min + p.clamp(0.0, 1.0) * (widget.max - widget.min);
  }

  String _say(double v) =>
      widget.semanticFormatter?.call(v) ??
      RawWidgetsLocalizations.of(context)
          .formatPercent((v - widget.min) / (widget.max - widget.min));

  // One cursor from the slider's state, as ui_core's RawRangeSlider: the
  // given one at the state; else the arrow while off, grabbing while dragged
  // (over the cap and the track alike: a quick hand is past the cap
  // before a frame brings it), a grab over the cap, a click elsewhere.
  MouseCursor _cursor({required bool thumb}) {
    final enabled = widget.onChanged != null;
    final given = widget.mouseCursor;
    if (given != null) {
      return WidgetStateProperty.resolveAs<MouseCursor>(given, {
        if (!enabled) WidgetState.disabled,
        if (enabled && _held) WidgetState.dragged,
      });
    }
    if (!enabled) return SystemMouseCursors.basic;
    if (_held) return SystemMouseCursors.grabbing;
    return thumb ? SystemMouseCursors.grab : SystemMouseCursors.click;
  }

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final enabled = widget.onChanged != null;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final layered = RawStyleOf(
      [widget.style, theme.components.fader],
      {
        if (!enabled) WidgetState.disabled,
        if (_focused) WidgetState.focused,
        if (_hovered) WidgetState.hovered,
        if (_held) WidgetState.pressed,
      },
    );
    // Its thickness across the slot, the style's sizes held to the cap's room.
    final thickness = math.max(
      layered.heightOf(theme.controlHeight),
      StudioFader.cap.height + 4,
    );
    // An app's outline, rim, relief and shadows on the slot.
    final framed = layered
        .frameOn(
          const StudioDecoration(
            fill: Color(0x00000000),
            fillLow: Color(0x00000000),
            depth: StudioDepth.sunk,
            radius: StudioFader.slot / 2,
          ),
        )
        .resolveCorners(theme);
    final along = widget.axis == Axis.horizontal;
    final ticks = widget.ticks ?? math.min(widget.divisions ?? 10, 20);
    final next = _snap(widget.value + _step);
    final prev = _snap(widget.value - _step);
    final face = CustomPaint(
      painter: _FaderPainter(
        capRadius: StudioTheme.of(context).radiusCap,
        slotRadii: framed.borderRadius?.resolve(Directionality.of(context)),
        slotShape: framed.shape,
        slotRim: framed.edge,
        relief: framed.relief,
        shadows: framed.shadows,
        t: _t,
        axis: widget.axis,
        rtl: rtl,
        light: StudioLight.of(context),
        lit: layered.backgroundColor ?? c.lightInDark,
        enabled: enabled,
        held: _held,
        ticks: ticks,
        indexColor: !enabled
            ? c.disabled
            : Color.lerp(
                c.legend,
                layered.backgroundColor ?? c.indicator,
                _focused
                    ? 0.85
                    : _hovered
                    ? 0.5
                    : 0,
              )!,
        ratio: MediaQuery.maybeDevicePixelRatioOf(context) ?? 1,
      ),
      child: along
          ? SizedBox(height: thickness, width: double.infinity)
          : SizedBox(width: thickness, height: double.infinity),
    );
    // The drawn fader, under the hands that move it. (A builder closes over
    // a variable, not its value: never reassign one a builder reads.)
    final fader = LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        void at(Offset p) => _set(_valueAt(p, size, rtl));
        // The cap grabs: a region over it, where _FaderPainter puts it.
        final capLength = StudioFader.cap.width;
        final capAt = ((along ? size.width : size.height) - capLength) * _t;
        final capRegion = MouseRegion(cursor: _cursor(thumb: true));
        void hold(bool on) {
          if (_held != on) setState(() => _held = on);
        }

        // A finger on the fader holds its cap at once, before it moves,
        // and takes the keyboard's focus, as Material's slider does; the
        // ring waits for a key.
        return Listener(
          onPointerDown: enabled
              ? (_) {
                  hold(true);
                  _focus.requestFocus();
                }
              : null,
          onPointerUp: (_) => hold(false),
          onPointerCancel: (_) => hold(false),
          child: RawDragEscape<double>(
            value: widget.value,
            onEscape: enabled
                ? (before) => widget.onChanged!(_last = before)
                : null,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              dragStartBehavior: DragStartBehavior.down,
              onTapDown: enabled ? (d) => at(d.localPosition) : null,
              onHorizontalDragStart: enabled && along
                  ? (d) {
                      setState(() => _held = true);
                      widget.onChangeStart?.call(widget.value);
                      at(d.localPosition);
                    }
                  : null,
              onHorizontalDragUpdate: enabled && along
                  ? (d) => at(d.localPosition)
                  : null,
              onHorizontalDragEnd: enabled && along
                  ? (_) {
                      setState(() => _held = false);
                      widget.onChangeEnd?.call(_last);
                    }
                  : null,
              onVerticalDragStart: enabled && !along
                  ? (d) {
                      setState(() => _held = true);
                      widget.onChangeStart?.call(widget.value);
                      at(d.localPosition);
                    }
                  : null,
              onVerticalDragUpdate: enabled && !along
                  ? (d) => at(d.localPosition)
                  : null,
              onVerticalDragEnd: enabled && !along
                  ? (_) {
                      setState(() => _held = false);
                      widget.onChangeEnd?.call(_last);
                    }
                  : null,
              child: Stack(
                children: [
                  face,
                  if (along)
                    Positioned(
                      left: rtl ? size.width - capLength - capAt : capAt,
                      width: capLength,
                      top: 0,
                      bottom: 0,
                      child: capRegion,
                    )
                  else
                    Positioned(
                      top: size.height - capLength - capAt,
                      height: capLength,
                      left: 0,
                      right: 0,
                      child: capRegion,
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
    return Semantics(
      slider: true,
      enabled: enabled,
      label: widget.semanticLabel,
      value: _say(widget.value),
      increasedValue: enabled ? _say(next) : null,
      decreasedValue: enabled ? _say(prev) : null,
      onIncrease: enabled ? () => _set(next) : null,
      onDecrease: enabled ? () => _set(prev) : null,
      child: RawArrowKeyControl(
        child: FocusableActionDetector(
          enabled: enabled,
          focusNode: _focus,
          autofocus: widget.autofocus,
          mouseCursor: _cursor(thumb: false),
          onShowHoverHighlight: (v) => setState(() => _hovered = v),
          onFocusChange: _focusShown.onFocusChange,
          shortcuts: _stepKeys(rtl, widget.axis),
          actions: {
            _StepIntent: CallbackAction<_StepIntent>(
              onInvoke: (i) {
                if (i.toEnd) {
                  _set(i.by < 0 ? widget.min : widget.max);
                } else {
                  _set(widget.value + i.by * (i.page ? _page : _step));
                }
                return null;
              },
            ),
          },
          child: ExcludeSemantics(child: fader),
        ),
      ),
    );
  }
}

class _FaderPainter extends CustomPainter {
  _FaderPainter({
    required this.t,
    required this.axis,
    required this.rtl,
    required this.light,
    required this.lit,
    required this.enabled,
    required this.held,
    required this.ticks,
    required this.indexColor,
    required this.ratio,
    required this.capRadius,
    this.slotRadii,
    this.slotShape,
    this.slotRim = const Color(0x00000000),
    this.relief,
    this.shadows,
  });

  final double t;
  final Axis axis;
  final bool rtl;
  final StudioLight light;
  final Color lit;
  final bool enabled;
  final bool held;
  final int ticks;
  final Color indexColor;
  final double ratio;
  // The handle's corners, the theme's cap.
  final double capRadius;
  // An app's outline for the slot as it stands on the screen (its corners, else a shape), its rim, relief and
  // shadows. The lit run stands concentric in its corners.
  final BorderRadius? slotRadii;
  final ShapeBorder? slotShape;
  final Color slotRim;
  final double? relief;
  final List<BoxShadow>? shadows;

  // [slotRadii] in the frame the slot is drawn in: turned for a standing fader, mirrored right to left.
  BorderRadius? get _frameRadii {
    final r = slotRadii;
    if (r == null) return null;
    Radius turn(Radius x) => Radius.elliptical(x.y, x.x);
    if (axis == Axis.vertical) {
      return BorderRadius.only(
        topLeft: turn(r.bottomLeft),
        topRight: turn(r.topLeft),
        bottomLeft: turn(r.bottomRight),
        bottomRight: turn(r.topRight),
      );
    }
    if (rtl) {
      return BorderRadius.only(
        topLeft: r.topRight,
        topRight: r.topLeft,
        bottomLeft: r.bottomRight,
        bottomRight: r.bottomLeft,
      );
    }
    return r;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = light.colors;
    final along = axis == Axis.horizontal;
    final radii = _frameRadii;
    // Work in the fader's own frame: x along the slot, y across it.
    canvas.save();
    if (!along) {
      canvas
        ..translate(0, size.height)
        ..rotate(-math.pi / 2);
    } else if (rtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final length = along ? size.width : size.height;
    final across = along ? size.height : size.width;
    final cap = StudioFader.cap;
    final run = length - cap.width;
    final mid = across / 2;
    // Ticks engraved below the slot (to its side, standing up).
    final tickPaint = Paint()..strokeWidth = 1;
    for (var i = 0; i <= ticks; i++) {
      final x = cap.width / 2 + run * i / ticks;
      final major = i == 0 || i == ticks || i * 2 == ticks;
      final y0 = mid + cap.height / 2 - 1;
      final y1 = y0 - (major ? 7 : 4);
      canvas
        ..drawLine(Offset(x, y1), Offset(x, y0), tickPaint..color = c.groove)
        ..drawLine(
          Offset(x + 1, y1),
          Offset(x + 1, y0),
          tickPaint..color = c.edgeLight,
        );
    }
    final slot = Rect.fromLTWH(
      cap.width / 2 - StudioFader.slot / 2,
      mid - StudioFader.slot / 2,
      run + StudioFader.slot,
      StudioFader.slot,
    );
    paintStudioDecoration(
      canvas,
      slot,
      StudioDecoration(
        fill: c.slot,
        fillLow: Color.lerp(c.slot, c.shadow, 0.3)!,
        depth: StudioDepth.sunk,
        radius: StudioFader.slot / 2,
        borderRadius: radii,
        shape: slotShape,
        edge: slotRim,
        relief: relief,
        shadows: shadows,
      ),
      light,
      ratio: ratio,
    );
    final x = cap.width / 2 + run * t;
    if (t > 0) {
      final litRect = Rect.fromLTRB(
        slot.left + 1,
        slot.top + 1,
        x,
        slot.bottom - 1,
      );
      // A hair in from the slot's corners, concentric.
      Radius hairIn(Radius r) =>
          Radius.elliptical(math.max(0, r.x - 1), math.max(0, r.y - 1));
      final rr = radii == null
          ? RRect.fromRectAndRadius(
              litRect,
              const Radius.circular(StudioFader.slot / 2 - 1),
            )
          : RRect.fromRectAndCorners(
              litRect,
              topLeft: hairIn(radii.topLeft),
              topRight: hairIn(radii.topRight),
              bottomLeft: hairIn(radii.bottomLeft),
              bottomRight: hairIn(radii.bottomRight),
            );
      final strength = enabled ? 1.0 : 0.3;
      paintSoftShadow(
        canvas,
        rr,
        color: lit.withValues(alpha: 0.5 * strength),
        sigma: 3,
      );
      canvas.drawRRect(rr, Paint()..color = lit.withValues(alpha: strength));
    }
    final capRect = Rect.fromCenter(
      center: Offset(x, mid),
      width: cap.width,
      height: cap.height,
    );
    paintStudioDecoration(
      canvas,
      capRect,
      StudioDecoration(
        fill: enabled ? c.cap : Color.lerp(c.cap, c.panelLow, 0.4)!,
        fillLow: enabled ? c.capLow : Color.lerp(c.capLow, c.panelLow, 0.4)!,
        depth: StudioDepth.raised,
        radius: capRadius,
        travel: held ? 0.5 : 0,
        brushed: true,
      ),
      light,
      ratio: ratio,
    );
    // The index line across the cap: the value's mark.
    final sink = held ? 0.5 * StudioMetrics.pressTravel : 0.0;
    canvas.drawLine(
      Offset(x, capRect.top + 5 + sink),
      Offset(x, capRect.bottom - 5 + sink),
      Paint()
        ..strokeWidth = 2
        ..color = indexColor,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_FaderPainter old) =>
      old.t != t ||
      old.axis != axis ||
      old.rtl != rtl ||
      old.light != light ||
      old.lit != lit ||
      old.enabled != enabled ||
      old.held != held ||
      old.ticks != ticks ||
      old.indexColor != indexColor ||
      old.ratio != ratio ||
      old.capRadius != capRadius ||
      old.slotRadii != slotRadii ||
      old.slotShape != slotShape ||
      old.slotRim != slotRim ||
      old.relief != relief ||
      !listEquals(old.shadows, shadows);
}

/// A knob with marks round it. Press or drag to point it at the pointer, or use
/// the arrow keys, Page Up and Page Down, Home and End. It turns by 270° from 0
/// to 1, always clockwise, also where text runs from right to left. With
/// [divisions] it moves in steps.
///
/// ```dart
/// StudioKnob(value: gain, onChanged: (v) => setState(() => gain = v), semanticLabel: 'Input gain')
/// ```
class StudioKnob extends StatefulWidget {
  /// A knob at [value].
  const StudioKnob({
    super.key,
    required this.value,
    required this.onChanged,
    this.divisions,
    this.semanticLabel,
    this.semanticFormatter,
    this.focusNode,
    this.autofocus = false,
    this.style,
  }) : assert(value >= 0 && value <= 1);

  /// The value, from 0 to 1.
  final double value;

  /// Called as it turns; null disables it.
  final ValueChanged<double>? onChanged;

  /// How many steps it has; null turns freely.
  final int? divisions;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The value as a screen reader says it.
  final String Function(double value)? semanticFormatter;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Its style, over [StudioComponentThemes.knob].
  ///
  /// Uses only `backgroundColor`, `minimumSize`, `maximumSize` and `fixedSize`.
  final StudioStyle? style;

  /// The diameter.
  static const double size = 44;

  @override
  State<StudioKnob> createState() => _StudioKnobState();
}

class _StudioKnobState extends State<StudioKnob>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shown = AnimationController(
    vsync: this,
    lowerBound: -1,
    upperBound: 2,
    value: widget.value,
  );
  // A finger or the pointer's button on the knob: it follows the hand
  // directly; a key's change settles into place.
  bool _held = false;

  void _hold(bool on) {
    if (_held == on) return;
    setState(() => _held = on);
    if (!on) _settle();
  }

  @override
  void didUpdateWidget(StudioKnob old) {
    super.didUpdateWidget(old);
    if (widget.value == _shown.value) return;
    if (_held) {
      _shown.value = widget.value;
    } else {
      _settle();
    }
  }

  void _settle() {
    final detent = StudioTheme.of(context).motion.detent;
    _shown.springTo(
      widget.value,
      RawMotionPolicy.of(context).spatial(
        // A free knob settles dead; a stepped one clicks into its detent.
        dampingRatio: widget.divisions == null ? 1 : detent.dampingRatio,
        stiffness: detent.stiffness,
      ),
    );
  }

  @override
  void dispose() {
    _shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final onChanged = widget.onChanged;
    final enabled = onChanged != null;
    final divisions = widget.divisions;
    // ui_core's dial picker turns it: a press or drag points it at the
    // pointer's angle, the arrows step it, a screen reader hears a slider.
    return Listener(
      onPointerDown: enabled ? (_) => _hold(true) : null,
      onPointerUp: (_) => _hold(false),
      onPointerCancel: (_) => _hold(false),
      child: RawDialPicker(
        value: widget.value,
        onChanged: onChanged == null
            ? null
            : (v) {
                if (v != widget.value) onChanged(v);
              },
        min: 0,
        max: 1,
        // A stepped knob settles on its detents; a free one on hundredths.
        step: divisions == null ? 0.01 : 1 / divisions,
        pageStep: divisions == null ? 0.1 : null,
        startAngle: _KnobPainter._start,
        sweepAngle: _KnobPainter._sweep,
        // A knob turns clockwise in either direction, as on the hardware.
        matchTextDirection: false,
        format: (v, _) =>
            widget.semanticFormatter?.call(v) ??
            RawWidgetsLocalizations.of(context).formatPercent(v),
        semanticLabel: widget.semanticLabel,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        builder: (context, dial) {
          final layered = RawStyleOf([
            widget.style,
            theme.components.knob,
          ], dial.states);
          final size = layered.heightOf(StudioKnob.size);
          final focused = dial.states.contains(WidgetState.focused);
          return SizedBox.square(
            dimension: size + 12,
            // Gripped, the cap's sheen dims under the hand and the pointer
            // burns brighter; let go, both ease back.
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: _held ? 1 : 0),
              duration: rawReduceMotionOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 120),
              builder: (context, grip, _) => AnimatedBuilder(
                animation: _shown,
                builder: (context, _) => CustomPaint(
                  painter: _KnobPainter(
                    t: _shown.value,
                    grip: grip,
                    light: StudioLight.of(context),
                    lit: layered.backgroundColor ?? c.lightInDark,
                    enabled: enabled,
                    ticks: divisions ?? 10,
                    focus: focused ? c.focusRing : null,
                    form: theme.knob,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _KnobPainter extends CustomPainter {
  _KnobPainter({
    required this.t,
    required this.grip,
    required this.light,
    required this.lit,
    required this.enabled,
    required this.ticks,
    required this.focus,
    required this.form,
  });

  final double t;

  /// How far it looks pressed, from 0 to 1.
  final double grip;
  final StudioLight light;
  final Color lit;
  final bool enabled;
  final int ticks;
  final Color? focus;
  final StudioKnobForm form;

  static const double _sweep = 1.5 * math.pi;
  static const double _start = 0.75 * math.pi;

  @override
  void paint(Canvas canvas, Size size) {
    final c = light.colors;
    final centre = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 6;
    // Focused, light spills from the gap under the knob: no line.
    if (focus != null) {
      paintStudioFocusLight(
        canvas,
        RRect.fromRectAndRadius(
          Rect.fromCircle(center: centre, radius: r),
          Radius.circular(r),
        ),
        focus!,
        light,
      );
    }
    // Ticks on the metal round it.
    final tick = Paint()
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i <= ticks; i++) {
      final a = _start + _sweep * i / ticks;
      final dir = Offset(math.cos(a), math.sin(a));
      final on = enabled && i / ticks <= t + 1e-6;
      canvas.drawLine(
        centre + dir * (r + 2),
        centre + dir * (r + 5),
        tick..color = on ? c.litLegend : c.legendMuted.withValues(alpha: 0.6),
      );
    }
    final turn = _start + _sweep * t;
    final dir = Offset(math.cos(turn), math.sin(turn));
    final pointer = enabled ? lit : c.disabled;
    if (form.bar) {
      _chickenHead(canvas, centre, r, turn, pointer);
    } else {
      _body(canvas, centre, r, turn);
      _pointer(canvas, centre, r, dir, pointer);
    }
  }

  // Its shadow, then the body: a skirt with its scale, the outline (round or fluted), its grip ridges and the
  // smooth, lit-from-above cap.
  void _body(Canvas canvas, Offset centre, double r, double turn) {
    final c = light.colors;
    final outline = form.flutes > 0
        ? _fluted(centre, r, turn)
        : (Path()..addOval(Rect.fromCircle(center: centre, radius: r)));
    if (form.flutes > 0) {
      canvas.drawPath(
        outline.shift(const Offset(0, 2)),
        Paint()
          ..color = c.shadow.withValues(alpha: light.castStrength)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
      );
      canvas.drawPath(
        outline,
        Paint()
          ..shader = RawGradient.linear(
            centre.translate(0, -r),
            centre.translate(0, r),
            [c.key, c.keyLow],
          ),
      );
      canvas.drawPath(
        outline,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = c.shadow.withValues(alpha: 0.25),
      );
    } else {
      paintSoftShadow(
        canvas,
        RRect.fromRectXY(
          Rect.fromCircle(center: centre.translate(0, 2), radius: r),
          r,
          r,
        ),
        color: c.shadow.withValues(alpha: light.castStrength),
        sigma: 2.5,
      );
      canvas.drawCircle(
        centre,
        r,
        Paint()
          ..shader = RawGradient.linear(
            centre.translate(0, -r),
            centre.translate(0, r),
            [
              form.skirt ? c.keyLow : c.key,
              form.skirt ? c.shadow.withValues(alpha: 0.9) : c.keyLow,
            ],
          ),
      );
    }
    // A skirt: the knob's cap stands on a wider disc with a scale that turns with it.
    final cap = form.skirt ? r * 0.68 : r;
    if (form.skirt) {
      final scale = Paint()
        ..strokeWidth = 1
        ..color = c.edgeLight.withValues(alpha: c.edgeLight.a * 0.8);
      for (var i = 0; i <= 10; i++) {
        final a = turn - _sweep / 2 - math.pi + _sweep * i / 10 + math.pi;
        final d = Offset(math.cos(a), math.sin(a));
        canvas.drawLine(
          centre + d * (cap + 2),
          centre + d * (r - (i % 5 == 0 ? 1.5 : 3.5)),
          scale,
        );
      }
      paintSoftShadow(
        canvas,
        RRect.fromRectXY(
          Rect.fromCircle(center: centre.translate(0, 1.5), radius: cap),
          cap,
          cap,
        ),
        color: c.shadow.withValues(alpha: light.castStrength),
        sigma: 2,
      );
      canvas.drawCircle(
        centre,
        cap,
        Paint()
          ..shader = RawGradient.linear(
            centre.translate(0, -cap),
            centre.translate(0, cap),
            [c.key, c.keyLow],
          ),
      );
    }
    if (form.ridges > 0) {
      final ridge = Paint()..strokeWidth = form.ridges > 48 ? 1.2 : 1;
      for (var i = 0; i < form.ridges; i++) {
        final a = turn + i * 2 * math.pi / form.ridges;
        final dir = Offset(math.cos(a), math.sin(a));
        canvas.drawLine(
          centre + dir * (cap - 0.5 - form.ridgeDepth),
          centre + dir * (cap - 0.5),
          ridge
            ..color = (dir.dy < 0
                ? c.edgeLight
                : c.shadow.withValues(alpha: 0.3)),
        );
      }
    }
    final top = cap - form.capInset;
    canvas.drawCircle(
      centre,
      top,
      Paint()
        ..shader = RawGradient.linear(
          centre.translate(0, -r),
          centre.translate(0, r),
          [
            Color.lerp(c.key, const Color(0xFFFFFFFF), 0.15 - 0.1 * grip)!,
            Color.lerp(c.keyLow, c.shadow, 0.15 * grip)!,
          ],
        ),
    );
    canvas.drawCircle(
      centre,
      top,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = c.edgeLight,
    );
  }

  // A fluted outline: [form]'s scallops round the rim, turning with the knob.
  Path _fluted(Offset centre, double r, double turn) {
    final path = Path();
    const steps = 180;
    for (var i = 0; i <= steps; i++) {
      final a = turn + 2 * math.pi * i / steps;
      final dip = 2.2 * math.pow(math.sin(form.flutes * (a - turn) / 2), 8);
      final p = centre + Offset(math.cos(a), math.sin(a)) * (r - dip);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }

  // The pointer: a lit line from near the middle to the cap's rim (the look's), a dot near the rim or a notch at it.
  void _pointer(
    Canvas canvas,
    Offset centre,
    double r,
    Offset dir,
    Color pointer,
  ) {
    final cap = form.skirt ? r * 0.68 : r;
    final (from, to) = switch (form.pointer) {
      StudioKnobPointer.line => (
        centre + dir * (r * 0.3),
        centre + dir * (cap - form.capInset - 2),
      ),
      StudioKnobPointer.dot => (
        centre + dir * (cap - form.capInset - 4),
        centre + dir * (cap - form.capInset - 4),
      ),
      StudioKnobPointer.notch =>
        form.skirt
            ? (centre + dir * (cap + 1), centre + dir * (r - 1))
            : (
                centre + dir * (cap - form.capInset - 6),
                centre + dir * (cap - form.capInset - 1),
              ),
    };
    final dot = form.pointer == StudioKnobPointer.dot;
    if (enabled) {
      canvas.drawLine(
        from,
        to,
        Paint()
          ..strokeWidth = dot ? 6 : 4
          ..strokeCap = StrokeCap.round
          ..color = pointer.withValues(alpha: 0.4 + 0.45 * grip)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 2 + grip),
      );
    }
    canvas.drawLine(
      from,
      to,
      Paint()
        ..strokeWidth = dot ? 4 : 2.5
        ..strokeCap = StrokeCap.round
        ..color = pointer,
    );
  }

  // A chicken-head: a round base under a tapered bar that points, its lit line along the bar to the tip.
  void _chickenHead(
    Canvas canvas,
    Offset centre,
    double r,
    double turn,
    Color pointer,
  ) {
    final c = light.colors;
    final base = r * 0.62;
    paintSoftShadow(
      canvas,
      RRect.fromRectXY(
        Rect.fromCircle(center: centre.translate(0, 2), radius: base),
        base,
        base,
      ),
      color: c.shadow.withValues(alpha: light.castStrength),
      sigma: 2.5,
    );
    canvas.drawCircle(
      centre,
      base,
      Paint()
        ..shader = RawGradient.linear(
          centre.translate(0, -base),
          centre.translate(0, base),
          [c.keyLow, Color.lerp(c.keyLow, c.shadow, 0.3)!],
        ),
    );
    canvas.save();
    canvas.translate(centre.dx, centre.dy);
    canvas.rotate(turn);
    final tail = r * 0.55;
    final tip = r - 1;
    final bar = Path()
      ..moveTo(-tail, -r * 0.3)
      ..quadraticBezierTo(-tail - r * 0.2, 0, -tail, r * 0.3)
      ..lineTo(tip, r * 0.1)
      ..quadraticBezierTo(tip + 1.5, 0, tip, -r * 0.1)
      ..close();
    canvas.drawPath(
      bar.shift(const Offset(0, 2)),
      Paint()
        ..color = c.shadow.withValues(alpha: light.castStrength)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
    );
    canvas.restore();
    // The bar is lit from above whichever way it points.
    canvas.save();
    canvas.translate(centre.dx, centre.dy);
    canvas.rotate(turn);
    final shown = Paint()
      ..shader = RawGradient.linear(Offset(0, -r * 0.3), Offset(0, r * 0.3), [
        Color.lerp(c.key, const Color(0xFFFFFFFF), 0.15 - 0.1 * grip)!,
        Color.lerp(c.keyLow, c.shadow, 0.15 * grip)!,
      ]);
    canvas.drawPath(bar, shown);
    canvas.drawPath(
      bar,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = c.edgeLight,
    );
    if (enabled) {
      canvas.drawLine(
        Offset(r * 0.05, 0),
        Offset(tip - 3, 0),
        Paint()
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round
          ..color = pointer.withValues(alpha: 0.4 + 0.45 * grip)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 2 + grip),
      );
    }
    canvas.drawLine(
      Offset(r * 0.05, 0),
      Offset(tip - 3, 0),
      Paint()
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..color = pointer,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_KnobPainter old) =>
      old.form != form ||
      old.t != t ||
      old.grip != grip ||
      old.light != light ||
      old.lit != lit ||
      old.enabled != enabled ||
      old.ticks != ticks ||
      old.focus != focus;
}

/// A level meter: small lights that are on up to [level]. Those past [clip] are
/// red, for a sound that is too loud. [peak] keeps one light on. It may change
/// on every frame. For a value made of several parts, use [StudioMeter.parts].
///
/// ```dart
/// StudioMeter(level: left, peak: leftPeak, semanticLabel: 'Left channel')
/// ```
class StudioMeter extends StatelessWidget {
  /// A meter at [level], from 0 to 1.
  const StudioMeter({
    super.key,
    required this.level,
    this.peak,
    this.segments = 24,
    this.clip = 0.9,
    this.axis = Axis.horizontal,
    this.thickness = 12,
    this.semanticLabel,
    this.style,
  }) : assert(level >= 0 && level <= 1),
       assert(segments > 1),
       parts = null,
       total = null,
       freeLabel = null,
       formatValue = null,
       legend = false,
       onActivePartChanged = null,
       label = null,
       valueText = null;

  /// A meter with several [parts] of a whole, each in its own colour, with a
  /// row below for the name and value of each. The pointer, a tap or the arrow
  /// keys pick one, and the others get darker.
  ///
  /// ```dart
  /// StudioMeter.parts(const [RawMeterPart('Photos', 84.2), RawMeterPart('Videos', 61)], label: const Text('Storage'), total: 256, freeLabel: 'Free', formatValue: (value) => '$value GB', valueText: const Text('145 GB of 256 GB'))
  /// ```
  const StudioMeter.parts(
    List<RawMeterPart> this.parts, {
    super.key,
    required Widget this.label,
    this.total,
    this.freeLabel,
    this.formatValue,
    this.legend = true,
    this.onActivePartChanged,
    this.valueText,
    this.thickness = 20,
    this.semanticLabel,
    this.style,
  }) : level = 0,
       peak = null,
       segments = 24,
       clip = 1,
       axis = Axis.horizontal;

  /// The parts, in order, for [StudioMeter.parts]; null for a meter of one
  /// value.
  final List<RawMeterPart>? parts;

  /// The whole that the [parts] belong to. When it is null or less than their
  /// sum, the sum is used.
  final double? total;

  /// The name of what is left of [total], as "Free", which can then be picked
  /// too; null leaves it empty.
  final String? freeLabel;

  /// Writes the value of one of the [parts], as "84.2 GB"; null writes the
  /// number in the user's language.
  final String Function(double value)? formatValue;

  /// Whether the rows with the names and values show below.
  final bool legend;

  /// Called with the index of the part that is picked, with the length of
  /// [parts] for what is free, or with null for none.
  final ValueChanged<int?>? onActivePartChanged;

  /// What the [parts] are of, above the meter.
  final Widget? label;

  /// A text at the end of the [label]'s line, as the sum of the [parts]; null
  /// shows none.
  final Widget? valueText;

  /// The value, from 0 to 1.
  final double level;

  /// The light that stays on, from 0 to 1, as for the highest level so far;
  /// null for none.
  final double? peak;

  /// How many lights it has.
  final int segments;

  /// Where the red lights begin, from 0 to 1.
  final double clip;

  /// Whether it is horizontal or vertical. A vertical one starts at the bottom.
  final Axis axis;

  /// The height, or the width of a vertical one.
  final double thickness;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [StudioComponentThemes.meter]. `backgroundColor` is for
  /// the lit segments.
  ///
  /// Doesn't use `foregroundColor`, `iconColor`, `alignment`, `textStyle`,
  /// `iconSize`, `mouseCursor`, `backgroundBuilder` and `foregroundBuilder`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    if (parts != null) return _buildParts(context);
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.components.meter], const {});
    final along = axis == Axis.horizontal;
    // A style's sizes hold the window, its thickness among them.
    final sized = layered.box(Size.zero);
    return RawValueSemantics(
      label: semanticLabel,
      value: RawWidgetsLocalizations.of(context).formatPercent(level),
      child: ConstrainedBox(
        constraints: sized,
        child: LimitedBox(
          maxWidth: 160,
          maxHeight: 160,
          child: SizedBox(
            height: along ? sized.constrainHeight(thickness) : null,
            width: along ? null : sized.constrainWidth(thickness),
            child: StudioSurface(
              decoration: layered.frameOn(
                c.readoutDecoration.copyWith(radius: theme.radiusCap),
              ),
              child: Padding(
                padding:
                    layered.padding(Directionality.of(context)) ??
                    const EdgeInsets.all(StudioSpacing.hair),
                child: RepaintBoundary(
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: _MeterPainter(
                      level: level,
                      peak: peak,
                      segments: segments,
                      clip: clip,
                      axis: axis,
                      rtl: Directionality.of(context) == TextDirection.rtl,
                      lit: layered.backgroundColor ?? c.readoutLit,
                      danger: c.redOnGlass(),
                      off: Color.lerp(c.readout, c.readoutLit, 0.1)!,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildParts(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.components.meter], const {});
    return RawPartsMeter(
      parts: parts!,
      total: total,
      freeLabel: freeLabel,
      formatValue: formatValue,
      onActivePartChanged: onActivePartChanged,
      semanticLabel: semanticLabel ?? studioPlainText(label) ?? '',
      motion: theme.motion.move,
      builder: (context, details) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The figure at the end of the label's line, or under it where the two
          // don't fit beside each other.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: StudioSpacing.small,
            children: [
              StudioSlotText(
                label!,
                style: theme.textTheme.label.copyWith(
                  color: c.legend,
                  shadows: theme.legend.shadows(c, c.legend),
                ),
              ),
              if (valueText case final said?)
                StudioSlotText(
                  said,
                  style: theme.textTheme.secondary.copyWith(
                    color: c.legendMuted,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
            ],
          ),
          const SizedBox(height: StudioSpacing.small),
          RawPartsMeterBar(
            child: SizedBox(
              height: thickness,
              child: StudioSurface(
                decoration: layered.frameOn(
                  c.readoutDecoration.copyWith(radius: theme.radiusSmall),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(StudioSpacing.tight),
                  child: LayoutBuilder(
                    builder: (context, box) =>
                        _lampsOf(context, details, box.maxWidth),
                  ),
                ),
              ),
            ),
          ),
          if (legend) ...[
            const SizedBox(height: StudioSpacing.tight),
            _PartsLegend(details: details),
          ],
        ],
      ),
    );
  }

  // The dark glass between two parts.
  static const double _seam = 5;

  // The parts' lamps one after the other. Picked, a part keeps its light and the
  // others dim.
  Widget _lampsOf(
    BuildContext context,
    RawPartsMeterDetails details,
    double width,
  ) {
    final c = StudioTheme.of(context).colors;
    final off = Color.lerp(c.readout, c.readoutLit, 0.1)!;
    final children = <Widget>[];
    var from = 0.0;
    void lamps(
      double start,
      double end,
      Color light, {
      _Lamp form = _Lamp.whole,
      required bool glows,
    }) {
      children.add(
        PositionedDirectional(
          start: start,
          width: math.max(0, end - start),
          top: 0,
          bottom: 0,
          child: TweenAnimationBuilder<Color?>(
            tween: ColorTween(end: light),
            duration: const Duration(milliseconds: 140),
            builder: (context, light, _) => CustomPaint(
              painter: _LampRow(
                light ?? off,
                form: form,
                glows: glows && !c.litReadout,
              ),
            ),
          ),
        ),
      );
    }

    for (final (i, part) in details.parts.indexed) {
      if (part.share <= 0) continue;
      final start = math.max(from, part.start * width);
      final end = math.min(
        math.max(start + 4, (part.start + part.share) * width - _seam),
        width,
      );
      from = end + _seam;
      final back = details.active != null && details.active != i;
      final light = studioPartLight(c, part.color, i);
      lamps(
        start,
        end,
        back ? Color.lerp(light, c.readout, 0.72)! : light,
        form: _Lamp.of(i),
        glows: !back,
      );
    }
    // What is free: the lamps that are off, a little warmer when picked.
    if (width - from >= 4) {
      final picked = details.active == details.parts.length;
      lamps(
        from,
        width,
        picked ? Color.lerp(c.readout, c.readoutLit, 0.3)! : off,
        glows: false,
      );
    }
    return Stack(children: children);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('level', level))
      ..add(DoubleProperty('peak', peak, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(IterableProperty<RawMeterPart>('parts', parts, defaultValue: null))
      ..add(DoubleProperty('total', total, defaultValue: null))
      ..add(StringProperty('freeLabel', freeLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<String Function(double value)>.has(
          'formatValue',
          formatValue,
        ),
      )
      ..add(FlagProperty('legend', value: legend, ifTrue: 'legend'))
      ..add(
        ObjectFlagProperty<ValueChanged<int?>>.has(
          'onActivePartChanged',
          onActivePartChanged,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(
        DiagnosticsProperty<Widget>('valueText', valueText, defaultValue: null),
      );
  }
}

/// The colour of the [index]th value in a meter with several: [own] when it is
/// given, else one of the charts' colours or one between them.
Color studioPartLight(StudioColors colors, Color? own, int index) {
  if (own != null) return own;
  final lights = [
    colors.readoutLit,
    colors.onReadout,
    colors.readoutDim,
    colors.onReadoutMuted,
    Color.lerp(colors.readoutLit, colors.onReadout, 0.55)!,
    Color.lerp(colors.readoutDim, colors.readout, 0.35)!,
  ];
  return lights[index % lights.length];
}

// The cut of a part's lamps, so that parts in like lights are told apart: whole,
// a short bar in the middle, or a pair of dots.
enum _Lamp {
  whole,
  short,
  pair;

  static _Lamp of(int part) => values[part ~/ 2 % values.length];
}

// Lamps side by side in one light, as many as there is room for.
class _LampRow extends CustomPainter {
  const _LampRow(this.light, {this.form = _Lamp.whole, required this.glows});

  final Color light;
  final _Lamp form;
  final bool glows;

  static const double _lamp = 5;
  static const double _gap = 2;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final count = math.max(1, ((size.width + _gap) / (_lamp + _gap)).round());
    final width = (size.width - _gap * (count - 1)) / count;
    final lamps = Path();
    final high = size.height;
    final cuts = switch (form) {
      _Lamp.whole => [(0.0, high)],
      _Lamp.short => [(high * 0.3, high * 0.4)],
      _Lamp.pair => [(0.0, high * 0.36), (high * 0.64, high * 0.36)],
    };
    for (var i = 0; i < count; i++) {
      for (final (top, height) in cuts) {
        lamps.addRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(i * (width + _gap), top, width, height),
            const Radius.circular(1),
          ),
        );
      }
    }
    if (glows) {
      canvas.drawPath(
        lamps,
        Paint()
          ..color = light.withValues(alpha: 0.4)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );
    }
    canvas.drawPath(lamps, Paint()..color = light);
  }

  @override
  bool shouldRepaint(_LampRow old) =>
      old.light != light || old.form != form || old.glows != glows;
}

// The parts of a meter in words: a lamp of each behind its own glass, its name
// and its amount.
class _PartsLegend extends StatelessWidget {
  const _PartsLegend({required this.details});

  final RawPartsMeterDetails details;

  @override
  Widget build(BuildContext context) {
    final all = [...details.parts, ?details.free];
    return LayoutBuilder(
      builder: (context, box) {
        // Two to a line where a name and its amount have the room.
        final two = box.maxWidth >= MediaQuery.textScalerOf(context).scale(380);
        final width = two
            ? (box.maxWidth - StudioSpacing.large) / 2
            : box.maxWidth;
        return Wrap(
          spacing: StudioSpacing.large,
          children: [
            for (final (i, part) in all.indexed)
              SizedBox(width: width, child: _row(context, i, part)),
          ],
        );
      },
    );
  }

  Widget _row(BuildContext context, int i, RawMeterPartDetails part) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final free = i == details.parts.length;
    final picked = details.active == i;
    final keyed = picked && details.states.contains(WidgetState.focused);
    final words = theme.textTheme.secondary;
    final scaler = MediaQuery.textScalerOf(context);
    return RawPartsMeterItem(
      index: i,
      // Its lamp and its amount stand on the meter's own edges; the recess that
      // opens under them reaches past.
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: -StudioSpacing.small,
            right: -StudioSpacing.small,
            top: 0,
            bottom: 0,
            child: AnimatedStudioSurface(
              motion: theme.motion.lamp,
              decoration: c.recessDecoration.copyWith(
                radius: theme.radiusSmall,
                presence: picked ? 1 : 0,
                focus: keyed ? c.focusRing : c.focusRing.withValues(alpha: 0),
              ),
              child: const SizedBox.expand(),
            ),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: math.max(
                32,
                RawTapTargets.of(context).sizeOn().height,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: StudioSpacing.tight,
              ),
              child: Row(
                spacing: StudioSpacing.small,
                children: [
                  SizedBox(
                    width: scaler.scale(16),
                    height: scaler.scale(14),
                    child: StudioSurface(
                      decoration: c.readoutDecoration.copyWith(
                        radius: theme.radiusCap,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(3),
                        child: CustomPaint(
                          painter: _LampRow(
                            free
                                ? Color.lerp(c.readout, c.readoutLit, 0.18)!
                                : studioPartLight(c, part.color, i),
                            form: free ? _Lamp.whole : _Lamp.of(i),
                            glows: false,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // The amount goes under its name where both have no room.
                  Expanded(
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: StudioSpacing.small,
                      children: [
                        Text(
                          part.label,
                          style: words.copyWith(color: c.legend),
                        ),
                        Text(
                          part.valueText,
                          style: words.copyWith(
                            color: picked ? c.legend : c.legendMuted,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MeterPainter extends CustomPainter {
  _MeterPainter({
    required this.level,
    required this.peak,
    required this.segments,
    required this.clip,
    required this.axis,
    required this.rtl,
    required this.lit,
    required this.danger,
    required this.off,
  });

  final double level;
  final double? peak;
  final int segments;
  final double clip;
  final Axis axis;
  final bool rtl;
  final Color lit;
  final Color danger;
  final Color off;

  @override
  void paint(Canvas canvas, Size size) {
    final along = axis == Axis.horizontal;
    final length = along ? size.width : size.height;
    final across = along ? size.height : size.width;
    const gap = 2.0;
    final seg = (length - gap * (segments - 1)) / segments;
    final peakAt = peak == null ? -1 : (peak! * segments).ceil() - 1;
    final on = (level * segments).round();
    for (var i = 0; i < segments; i++) {
      final hot = (i + 1) / segments > clip;
      final colour = hot ? danger : lit;
      final isOn = i < on || i == peakAt;
      var p = i * (seg + gap);
      if (along && rtl) p = length - p - seg;
      if (!along) p = length - p - seg;
      final r = along
          ? Rect.fromLTWH(p, 0, seg, across)
          : Rect.fromLTWH(0, p, across, seg);
      final rr = RRect.fromRectAndRadius(r, const Radius.circular(1));
      // Unlit, the clipping zone is a dark red, so the scale shows where
      // it starts before the level reaches it.
      canvas.drawRRect(
        rr,
        Paint()
          ..color = isOn
              ? colour
              : hot
              ? Color.lerp(off, danger, 0.14)!
              : off,
      );
    }
  }

  @override
  bool shouldRepaint(_MeterPainter old) =>
      old.level != level ||
      old.peak != peak ||
      old.segments != segments ||
      old.clip != clip ||
      old.axis != axis ||
      old.rtl != rtl ||
      old.lit != lit ||
      old.danger != danger ||
      old.off != off;
}
