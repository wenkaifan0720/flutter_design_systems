/// Appliance's mechanical selectors for an amount: [ApplianceSlider] (a fader
/// cap riding in a slot), [ApplianceRangeSlider] (two caps), [ApplianceKnob]
/// (a knurled knob turning through detents) and [ApplianceRating] (five
/// stars, lit).
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'finish.dart';
import 'material.dart';
import 'shared/control_light.dart';
import 'shared/slot.dart';
import 'shared/spring_value.dart';
import 'theme.dart';

// The ui_core types this part's API takes, through the look's barrel.
export 'package:ui_core/ui_core.dart' show RawRangeValues;

/// The width a fader cap's touch takes: the minimum touch target on every input
/// (40, or the app's [RawTapTargetScope]), so a finger finds it on a
/// pointer device too.
double _capReachOf(BuildContext context) =>
    RawTapTargets.of(context).touch.width;

/// A fader cap's size.
const Size _capSize = Size(20, 30);

/// The slot a fader rides in: a dark groove with the travelled part lit.
class _SlotPainter extends CustomPainter {
  _SlotPainter({
    required this.colors,
    required this.start,
    required this.end,
    required this.enabled,
    required this.rtl,
    this.ticks = 0,
  });

  final ApplianceColors colors;
  final double start;
  final double end;
  final bool enabled;
  final bool rtl;
  final int ticks;

  @override
  void paint(Canvas canvas, Size size) {
    const h = 6.0;
    final y = size.height / 2;
    final slot = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, y - h / 2, size.width, h),
      const Radius.circular(h / 2),
    );
    canvas
      ..drawRRect(
        slot.shift(const Offset(0, 1)),
        Paint()..color = colors.seamLight,
      )
      ..drawRRect(slot, Paint()..color = colors.slot);
    // The rounded end of the two-pixel light sits two pixels into the
    // six-pixel slot, just as it does along the top and bottom.
    final endRadius = math.min(h / 2, size.width / 2);
    double at(double f) => ((rtl ? 1 - f : f) * size.width).clamp(
      endRadius,
      size.width - endRadius,
    );
    final a = at(start);
    final b = at(end);
    canvas.drawLine(
      Offset(math.min(a, b), y),
      Offset(math.max(a, b), y),
      Paint()
        ..color = enabled ? colors.signal : colors.textDisabled
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
    if (ticks > 0) {
      final tick = Paint()
        ..color = enabled ? colors.textMuted : colors.textDisabled
        ..strokeWidth = 1;
      for (var i = 0; i <= ticks; i++) {
        final x = size.width * i / ticks;
        canvas.drawLine(Offset(x, y + 9), Offset(x, y + 13), tick);
      }
    }
  }

  @override
  bool shouldRepaint(_SlotPainter old) =>
      old.colors != colors ||
      old.start != start ||
      old.end != end ||
      old.enabled != enabled ||
      old.rtl != rtl ||
      old.ticks != ticks;
}

/// A fader's cap: a key standing on the slot, its index line across it.
class _Cap extends StatelessWidget {
  const _Cap({
    required this.enabled,
    required this.focused,
    required this.held,
    this.hovered = false,
    this.style,
  });

  final bool enabled;
  final bool focused;
  final bool held;
  final bool hovered;
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf(
      [style, theme.sliderStyle],
      {
        if (!enabled) WidgetState.disabled,
        if (focused) WidgetState.focused,
        if (hovered) WidgetState.hovered,
        if (held) WidgetState.pressed,
      },
    );
    final face = layered.on(
      ApplianceSurfaceDecoration.key(
        c,
        radius: ApplianceSpacing.tight,
      ).copyWith(
        lift: !enabled ? 0.35 : (held ? 0.6 : 1),
        foreground: enabled
            ? Color.lerp(
                c.text,
                c.signal,
                focused
                    ? 0.85
                    : hovered
                    ? 0.14
                    : 0,
              )
            : c.textDisabled,
        // The cap the keys are on lights its rim, as a key's does: its
        // index line alone is too thin a light to find.
        focus: c.focus.withValues(
          alpha: enabled && focused
              ? applianceControlLight(const {WidgetState.focused})
              : 0,
        ),
      ),
      colors: c,
    );
    // The cap's moulded size and form, unless an app gives its own.
    return SizedBox.fromSize(
      size: layered.sizeOf(_capSize),
      child: AnimatedApplianceSurface(
        decoration: face,
        child: Center(
          child: Container(width: 2, height: 14, color: face.foreground),
        ),
      ),
    );
  }
}

String _plain(double v) =>
    v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);

/// A slider: a fader. A key-like cap rides in a dark slot, the travelled
/// part of the slot lit in the signal colour; with [divisions] the cap snaps
/// to them and ticks are printed under the slot.
///
/// Drag the cap or press anywhere on the slot; the arrows step it (a
/// division, or a hundredth of the way), Home and End go to its ends. A null
/// [onChanged] disables it.
///
/// It prints no figure of its own. To show the value, stand it in an
/// [ApplianceField] whose `helperText` follows it ("120%"), and have
/// [semanticFormatterCallback] say the same words to a screen reader.
///
/// Reads [style] in the cap's states, then [ApplianceThemeData.sliderStyle].
///
/// ```dart
/// ApplianceSlider(value: 0.4, onChanged: (v) {}, semanticLabel: 'Volume')
/// ```
class ApplianceSlider extends StatefulWidget {
  /// A fader at [value] between [min] and [max].
  const ApplianceSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.semanticLabel,
    this.semanticFormatterCallback,
    this.onChangeStart,
    this.onChangeEnd,
    this.focusNode,
    this.autofocus = false,
    this.style,
    this.mouseCursor,
  }) : assert(min < max, 'min is less than max');

  /// Where the cap stands.
  final double value;

  /// Called with each new value; null disables the fader.
  final ValueChanged<double>? onChanged;

  /// The least value.
  final double min;

  /// The greatest value.
  final double max;

  /// How many steps the slot is cut into; null: smooth.
  final int? divisions;

  /// The fader's name for a screen reader.
  final String? semanticLabel;

  /// How a value is said to a screen reader ("40%"); its number otherwise.
  final String Function(double value)? semanticFormatterCallback;

  /// Called as a drag starts.
  final ValueChanged<double>? onChangeStart;

  /// Called as a drag ends.
  final ValueChanged<double>? onChangeEnd;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// The cap's style, over [ApplianceThemeData.sliderStyle]. Its sizes and
  /// corners are the cap's.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize`, `depth` and
  /// `shadows`.
  final ApplianceStyle? style;

  /// The cursor over the slot and the cap; a [WidgetStateMouseCursor]
  /// resolves per state (disabled, dragged), as material_ui's `Slider`
  /// resolves its own. Null: a click over the slot, a grab over the
  /// cap, grabbing over both while it is dragged and the basic arrow
  /// while it is off, as ui_core's `RawRangeSlider`.
  final MouseCursor? mouseCursor;

  @override
  State<ApplianceSlider> createState() => _ApplianceSliderState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min))
      ..add(DoubleProperty('max', max))
      ..add(IntProperty('divisions', divisions, defaultValue: null))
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

class _ApplianceSliderState extends State<ApplianceSlider> {
  bool _dragging = false;
  bool _hovered = false;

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
        if (enabled && _dragging) WidgetState.dragged,
      });
    }
    if (!enabled) return SystemMouseCursors.basic;
    if (_dragging) return SystemMouseCursors.grabbing;
    return thumb ? SystemMouseCursors.grab : SystemMouseCursors.click;
  }

  double _snap(double v) {
    final d = widget.divisions;
    final clamped = v.clamp(widget.min, widget.max).toDouble();
    if (d == null) return clamped;
    final step = (widget.max - widget.min) / d;
    return widget.min + ((clamped - widget.min) / step).round() * step;
  }

  double _at(double dx, double width, bool rtl, double reach) {
    final usable = width - reach;
    var f = usable <= 0 ? 0.0 : (dx - reach / 2) / usable;
    f = f.clamp(0.0, 1.0);
    if (rtl) f = 1 - f;
    return _snap(widget.min + f * (widget.max - widget.min));
  }

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final enabled = widget.onChanged != null;
    final span = widget.max - widget.min;
    final fraction = ((widget.value - widget.min) / span).clamp(0.0, 1.0);
    final reach = _capReachOf(context);
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth.isFinite ? box.maxWidth : 240.0;
        void drag(double dx) =>
            widget.onChanged?.call(_at(dx, width, rtl, reach));
        return MouseRegion(
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          cursor: _cursor(thumb: false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            // The cap's handle is the slider to a screen reader (its steps
            // up and down); the slot's drag would add a second.
            excludeFromSemantics: true,
            dragStartBehavior: DragStartBehavior.down,
            onTapDown: enabled ? (d) => drag(d.localPosition.dx) : null,
            onHorizontalDragStart: enabled
                ? (d) {
                    setState(() => _dragging = true);
                    widget.onChangeStart?.call(widget.value);
                    drag(d.localPosition.dx);
                  }
                : null,
            onHorizontalDragUpdate: enabled
                ? (d) => drag(d.localPosition.dx)
                : null,
            onHorizontalDragEnd: enabled
                ? (_) {
                    setState(() => _dragging = false);
                    widget.onChangeEnd?.call(widget.value);
                  }
                : null,
            child: SizedBox(
              width: width,
              height: theme.controlHeight,
              child: ApplianceSpringValue(
                value: fraction,
                spring: _dragging
                    ? applianceSpringOf(ApplianceTheme.of(context).motion.press)
                    : applianceSpringOf(ApplianceTheme.of(context).motion.snap),
                builder: (context, f, _) {
                  final x = reach / 2 + (rtl ? 1 - f : f) * (width - reach);
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: reach / 2,
                        right: reach / 2,
                        top: 0,
                        bottom: 0,
                        child: CustomPaint(
                          painter: _SlotPainter(
                            colors: c,
                            start: 0,
                            end: f,
                            enabled: enabled,
                            rtl: rtl,
                            ticks:
                                widget.divisions != null &&
                                    widget.divisions! <= 20
                                ? widget.divisions!
                                : 0,
                          ),
                        ),
                      ),
                      Positioned(
                        left: x - reach / 2,
                        top: 0,
                        width: reach,
                        height: theme.controlHeight,
                        child: RawValueHandle(
                          value: widget.value
                              .clamp(widget.min, widget.max)
                              .toDouble(),
                          onChanged: widget.onChanged == null
                              ? null
                              : (v) => widget.onChanged!(_snap(v)),
                          min: widget.min,
                          max: widget.max,
                          divisions: widget.divisions,
                          step: widget.divisions == null ? span / 100 : null,
                          dragging: _dragging,
                          mouseCursor: _cursor(thumb: true),
                          semanticLabel: widget.semanticLabel,
                          semanticFormatterCallback:
                              widget.semanticFormatterCallback ?? _plain,
                          focusNode: widget.focusNode,
                          autofocus: widget.autofocus,
                          minimumSize: Size(reach, theme.controlHeight),
                          builder: (context, states) => Center(
                            child: _Cap(
                              enabled: !states.contains(WidgetState.disabled),
                              focused: states.contains(WidgetState.focused),
                              hovered: _hovered,
                              held:
                                  _dragging ||
                                  states.contains(WidgetState.pressed),
                              style: widget.style,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A range: two fader caps in one slot, the slot filled between them. Each cap
/// is its own stop for the keys and the screen reader; they never pass.
///
/// ```dart
/// ApplianceRangeSlider(values: const RawRangeValues(20, 60), max: 100, onChanged: (range) {})
/// ```
class ApplianceRangeSlider extends StatelessWidget {
  /// A range of [values] between [min] and [max].
  const ApplianceRangeSlider({
    super.key,
    required this.values,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.minGap = 0,
    this.startLabel,
    this.endLabel,
    this.semanticFormatterCallback,
    this.onChangeStart,
    this.onChangeEnd,
    this.style,
  });

  /// The range.
  final RawRangeValues values;

  /// Called with each new range; null disables it.
  final ValueChanged<RawRangeValues>? onChanged;

  /// The least value.
  final double min;

  /// The greatest value.
  final double max;

  /// How many steps the slot is cut into; null: smooth.
  final int? divisions;

  /// The least the two may stand apart.
  final double minGap;

  /// The lower cap's name for a screen reader.
  final String? startLabel;

  /// The upper cap's name for a screen reader.
  final String? endLabel;

  /// Formats the value of each thumb for assistive technologies.
  /// For a price, include the currency in the returned string.
  final String Function(double value)? semanticFormatterCallback;

  /// Called as a drag starts.
  final ValueChanged<RawRangeValues>? onChangeStart;

  /// Called as a drag ends.
  final ValueChanged<RawRangeValues>? onChangeEnd;

  /// The caps' style, over [ApplianceThemeData.sliderStyle]. Its sizes and
  /// corners are each cap's.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize`, `depth` and
  /// `shadows`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return SizedBox(
      height: theme.controlHeight,
      child: RawRangeSlider(
        values: values,
        onChanged: onChanged,
        min: min,
        max: max,
        divisions: divisions,
        minGap: minGap,
        startLabel: startLabel,
        endLabel: endLabel,
        semanticFormatterCallback: semanticFormatterCallback,
        onChangeStart: onChangeStart,
        onChangeEnd: onChangeEnd,
        thumbSize: Size(_capReachOf(context), theme.controlHeight),
        trackBuilder: (context, track) => SizedBox(
          height: theme.controlHeight,
          child: CustomPaint(
            painter: _SlotPainter(
              colors: theme.colors,
              // From the track's start edge; the slot mirrors them.
              start: track.start,
              end: track.end,
              enabled: track.enabled,
              rtl: rtl,
              ticks: divisions != null && divisions! <= 20 ? divisions! : 0,
            ),
          ),
        ),
        thumbBuilder: (context, index, states) => Center(
          child: _Cap(
            enabled: !states.contains(WidgetState.disabled),
            focused: states.contains(WidgetState.focused),
            held:
                states.contains(WidgetState.pressed) ||
                states.contains(WidgetState.dragged),
            style: style,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('start', values.start))
      ..add(DoubleProperty('end', values.end))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

/// One detent of an [ApplianceKnob].
@immutable
class ApplianceKnobOption<T> {
  /// The detent for [value], printed [label] round the knob.
  const ApplianceKnobOption({required this.value, required this.label});

  /// What it means.
  final T value;

  /// Its name, printed round the knob: a [Text] in the dial's print (said
  /// to a screen reader as the knob's value), or any widget as given.
  final Widget label;
}

/// The arc a knob's detents spread over, in radians.
const double _sweep = math.pi * 1.5;

/// A knob's body: a knurled metal ring under a moulded cap, its pointer in
/// the signal colour.
class _KnobPainter extends CustomPainter {
  _KnobPainter({
    required this.colors,
    required this.angle,
    required this.enabled,
    required this.focused,
    required this.knob,
    required this.focusWidth,
  });

  final ApplianceColors colors;
  final double angle;
  final bool enabled;
  final bool focused;
  final ApplianceKnobStyle knob;
  final double focusWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final ring = Rect.fromCircle(center: c, radius: r);
    canvas.drawCircle(
      c.translate(0, 2),
      r,
      Paint()
        ..color = colors.shade.withValues(alpha: 0.18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
    );
    final smooth = knob.form == ApplianceKnobForm.smooth;
    if (!smooth) {
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [colors.metalLight, colors.metalDark],
          ).createShader(ring),
      );
      // Knurled: 48 fine ridges; fluted: 16 broad grooves.
      final fluted = knob.form == ApplianceKnobForm.fluted;
      final ridges = fluted ? 16 : 48;
      final knurl = Paint()
        ..color = colors.shade.withValues(alpha: fluted ? 0.18 : 0.22)
        ..strokeWidth = fluted ? 3 : 1
        ..strokeCap = fluted ? StrokeCap.round : StrokeCap.butt;
      for (var i = 0; i < ridges; i++) {
        final a = i * math.pi * 2 / ridges;
        final d = Offset(math.cos(a), math.sin(a));
        canvas.drawLine(c + d * (r - 5), c + d * (r - 1), knurl);
      }
    }
    // A smooth knob is all cap.
    final cap = smooth ? r : r - 7;
    canvas.drawCircle(
      c,
      cap,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [colors.keyTop, colors.keyBottom],
        ).createShader(Rect.fromCircle(center: c, radius: cap)),
    );
    canvas.drawCircle(
      c,
      cap,
      Paint()
        ..color = colors.highlight
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    final d = Offset(math.sin(angle), -math.cos(angle));
    final mark = Paint()
      ..color = enabled ? colors.signal : colors.textDisabled
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    switch (knob.mark) {
      case ApplianceKnobMark.line:
        canvas.drawLine(c + d * (cap * 0.35), c + d * (cap - 4), mark);
      case ApplianceKnobMark.dot:
        canvas.drawCircle(c + d * (cap - 7), 3, mark);
    }
    if (focused) {
      // The knurled ring backlit from inside its edge, as a key's rim is.
      canvas.drawCircle(
        c,
        r - focusWidth / 2,
        Paint()
          ..color = applianceFocusLight(
            colors.focus,
            smooth ? colors.keyTop : colors.metalLight,
            bottom: smooth ? colors.keyBottom : colors.metalDark,
          )
          ..style = PaintingStyle.stroke
          ..strokeWidth = focusWidth,
      );
    }
  }

  @override
  bool shouldRepaint(_KnobPainter old) =>
      old.colors != colors ||
      old.angle != angle ||
      old.enabled != enabled ||
      old.focused != focused ||
      old.knob != knob ||
      old.focusWidth != focusWidth;
}

/// A knob: a knurled metal ring under a moulded cap (the theme's
/// [ApplianceThemeData.knob] sets its grip and pointer), turned through detents
/// whose names are printed round it (an oven's Bake, Grill, Fan). The
/// pointer snaps to the nearest detent.
///
/// Turn it by dragging round it, press a name to go to it, or use the
/// arrows; a screen reader adjusts it and hears the detent's name. A null
/// [onChanged] disables it.
///
/// ```dart
/// ApplianceKnob<String>(options: const [ApplianceKnobOption(value: 'bake', label: Text('Bake')), ApplianceKnobOption(value: 'grill', label: Text('Grill'))], value: 'bake', onChanged: (mode) {}, semanticLabel: 'Mode')
/// ```
class ApplianceKnob<T> extends StatefulWidget {
  /// A knob over [options], at [value].
  const ApplianceKnob({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.diameter = 72,
    this.focusNode,
    this.style,
  }) : assert(options.length > 1, 'a knob has two detents or more');

  /// The detents, in turning order.
  final List<ApplianceKnobOption<T>> options;

  /// The detent the pointer stands at.
  final T value;

  /// Called with the detent turned to; null disables the knob.
  final ValueChanged<T>? onChanged;

  /// The knob's name for a screen reader.
  final String? semanticLabel;

  /// The knob's size; its names stand round it.
  final double diameter;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Its style, over [ApplianceThemeData.sliderStyle]: foreground (the chosen mark), textStyle.
  ///
  /// Reads only `foreground`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
  final ApplianceStyle? style;

  @override
  State<ApplianceKnob<T>> createState() => _ApplianceKnobState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

class _ApplianceKnobState<T> extends State<ApplianceKnob<T>> {
  // Whether a drag turns the dial: grabbing over the dial and its words
  // until it lets go, as ui_core's RawRangeSlider holds grabbing.
  bool _turning = false;

  // The legend a press is held on: it prints as the chosen one does until
  // the press lets go, when the dial turns to it.
  int? _held;

  void _hold(int? i) {
    if (_held != i) setState(() => _held = i);
  }

  void _turn(bool on) {
    if (_turning != on) setState(() => _turning = on);
  }

  int get _index {
    final i = widget.options.indexWhere((o) => o.value == widget.value);
    return i < 0 ? 0 : i;
  }

  double _angleOf(int i) =>
      -_sweep / 2 + _sweep * i / (widget.options.length - 1);

  void _go(int i) {
    final n = i.clamp(0, widget.options.length - 1);
    if (n != _index) widget.onChanged?.call(widget.options[n].value);
  }

  void _turnTo(Offset local, Offset centre) {
    final v = local - centre;
    if (v.distance < 4) return;
    final a = math.atan2(v.dx, -v.dy);
    var best = 0;
    for (var i = 1; i < widget.options.length; i++) {
      if ((_angleOf(i) - a).abs() < (_angleOf(best) - a).abs()) best = i;
    }
    _go(best);
  }

  @override
  Widget build(BuildContext context) {
    final look = RawStyleOf([
      widget.style,
      ApplianceTheme.of(context).sliderStyle,
    ], const {});
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final enabled = widget.onChanged != null;
    final d = look.squareOf(widget.diameter);
    const labelWidth = 72.0;
    // Each word is a key a finger's reach high, reaching away from the dial
    // (its words on the dial's side), on an orbit that keeps it off the
    // dial's box.
    const words = 24.0;
    const reach = ApplianceMetrics.controlHeight;
    final orbit = d / 2 + 34;
    final side = 2 * orbit + labelWidth;
    final centre = Offset(side / 2, side / 2);
    return SizedBox.square(
      dimension: side,
      child: Stack(
        children: [
          for (final (i, o) in widget.options.indexed)
            Positioned(
              left: centre.dx + math.sin(_angleOf(i)) * orbit - labelWidth / 2,
              top:
                  centre.dy -
                  math.cos(_angleOf(i)) * orbit -
                  (math.cos(_angleOf(i)) > 0 ? reach - words / 2 : words / 2),
              width: labelWidth,
              height: reach,
              child: MouseRegion(
                cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: enabled ? (_) => _hold(i) : null,
                  onTapUp: enabled ? (_) => _hold(null) : null,
                  onTapCancel: enabled ? () => _hold(null) : null,
                  onTap: enabled ? () => _go(i) : null,
                  child: Align(
                    alignment: math.cos(_angleOf(i)) > 0
                        ? Alignment.bottomCenter
                        : Alignment.topCenter,
                    child: SizedBox(
                      height: words,
                      child: Center(
                        child: applianceSlot(
                          o.label,
                          look
                              .text(theme.textTheme.secondary)
                              .copyWith(
                                color: !enabled
                                    ? c.textDisabled
                                    : i == _index || i == _held
                                    ? look.foregroundColor ?? c.text
                                    : c.textMuted,
                                fontWeight: i == _index || i == _held
                                    ? FontWeight.w600
                                    : null,
                              ),
                          (words, style) => Text(
                            words,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: style,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          Positioned(
            left: centre.dx - d / 2,
            top: centre.dy - d / 2,
            width: d,
            height: d,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanDown: enabled
                  ? (e) => _turnTo(e.localPosition, Offset(d / 2, d / 2))
                  : null,
              onPanStart: enabled ? (_) => _turn(true) : null,
              onPanUpdate: enabled
                  ? (e) => _turnTo(e.localPosition, Offset(d / 2, d / 2))
                  : null,
              onPanEnd: enabled ? (_) => _turn(false) : null,
              onPanCancel: enabled ? () => _turn(false) : null,
              child: RawValueHandle(
                value: _index.toDouble(),
                dragging: _turning,
                onChanged: enabled ? (v) => _go(v.round()) : null,
                max: widget.options.length - 1.0,
                divisions: widget.options.length - 1,
                axis: Axis.vertical,
                semanticLabel: widget.semanticLabel,
                semanticFormatterCallback: (v) =>
                    applianceTextOf(widget.options[v.round()].label) ??
                    '${widget.options[v.round()].value}',
                focusNode: widget.focusNode,
                minimumSize: Size.square(d),
                builder: (context, states) => ApplianceSpringValue(
                  value: _angleOf(_index),
                  spring: applianceSpringOf(
                    ApplianceTheme.of(context).motion.snap,
                  ),
                  builder: (context, angle, _) => CustomPaint(
                    size: Size.square(d),
                    painter: _KnobPainter(
                      colors: c,
                      angle: angle,
                      enabled: enabled,
                      focused: states.contains(WidgetState.focused),
                      knob: theme.knob,
                      focusWidth: theme.moulding.focusWidth,
                    ),
                  ),
                ),
              ),
            ),
          ),
          // While the dial turns, grabbing over its words too; letting the
          // pointer through, deferring at rest.
          Positioned.fill(
            child: MouseRegion(
              opaque: false,
              cursor: _turning
                  ? SystemMouseCursors.grabbing
                  : MouseCursor.defer,
            ),
          ),
        ],
      ),
    );
  }
}

/// A star, five points.
Path _star(Offset c, double r) {
  final path = Path();
  for (var i = 0; i < 10; i++) {
    final a = -math.pi / 2 + i * math.pi / 5;
    final rr = i.isEven ? r : r * 0.45;
    final p = c + Offset(math.cos(a), math.sin(a)) * rr;
    i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
  }
  return path..close();
}

class _StarPainter extends CustomPainter {
  _StarPainter({
    required this.lit,
    required this.colors,
    required this.ink,
    this.rtl = false,
  });

  final double lit;
  final ApplianceColors colors;
  final Color ink;

  /// Whether the stars read right to left: a part-lit star lights from its
  /// right.
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final star = _star(size.center(Offset.zero), size.shortestSide * 0.46);
    canvas
      ..drawPath(star, Paint()..color = colors.lampOff)
      ..save()
      ..clipRect(
        rtl
            ? Rect.fromLTRB(size.width * (1 - lit), 0, size.width, size.height)
            : Rect.fromLTWH(0, 0, size.width * lit, size.height),
      )
      ..drawPath(star, Paint()..color = ink)
      ..restore();
  }

  @override
  bool shouldRepaint(_StarPainter old) =>
      old.lit != lit ||
      old.colors != colors ||
      old.ink != ink ||
      old.rtl != rtl;
}

/// A rating: five stars, lit in the signal colour up to [value], on
/// ui_core's [RawRating]. Under the pointer the stars light to the one
/// it is over, a preview of the press.
///
/// A press or a drag across sets it; with the keys (one tab stop) the
/// arrows step it, Home clears it, End fills it and a digit sets that many.
/// A null [onChanged] shows it only (a product's average, lit in part),
/// read as a value with no tab stop.
///
/// ```dart
/// ApplianceRating(value: 4, onChanged: (stars) {})
/// ```
class ApplianceRating extends StatefulWidget {
  /// A rating of [value] out of [count].
  const ApplianceRating({
    super.key,
    required this.value,
    this.onChanged,
    this.count = 5,
    this.semanticLabel,
    this.size = 24,
    this.style,
  });

  /// How many stars are highlighted (in part, for a shown average).
  final double value;

  /// Called with the stars chosen, a whole number of them, as the [value]
  /// it shows is a number of stars; null shows the rating only.
  final ValueChanged<double>? onChanged;

  /// How many stars.
  final int count;

  /// Its name for a screen reader; null reads the reader's word ("Rating").
  final String? semanticLabel;

  /// A star's size.
  final double size;

  /// Its style, over [ApplianceThemeData.sliderStyle]: foreground (the stars).
  ///
  /// `side`, `shape`, `borderRadius` and `corners` don't apply: the stars are
  /// printed, ringed only while focused.
  ///
  /// Reads only `foreground`, `padding`, `minimumSize`, `maximumSize` and
  /// `fixedSize`.
  final ApplianceStyle? style;

  @override
  State<ApplianceRating> createState() => _ApplianceRatingState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(IntProperty('count', count));
  }
}

class _ApplianceRatingState extends State<ApplianceRating> {
  final FocusNode _focus = FocusNode(debugLabel: 'ApplianceRating');
  // The focus shows for the keyboard only: a tap or a click that focuses it
  // lights nothing.
  bool _ring = false;
  // Made with the part, not at its first focus: it hears which input came
  // last from then on, the key that brings the focus too.
  late final RawFocusShown _shown;

  void _focusChanged() => _shown.onFocusChange(_focus.hasFocus);

  @override
  void initState() {
    super.initState();
    _shown = RawFocusShown((on) {
      if (mounted && on != _ring) setState(() => _ring = on);
    });
    _focus.addListener(_focusChanged);
  }

  @override
  void dispose() {
    _shown.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final look = RawStyleOf([
      widget.style,
      ApplianceTheme.of(context).sliderStyle,
    ], const {});
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final enabled = widget.onChanged != null;
    final rating = RawRating(
      value: widget.value.clamp(0, widget.count).toDouble(),
      onChanged: enabled ? (v) => widget.onChanged!(v.roundToDouble()) : null,
      readOnly: !enabled,
      itemCount: widget.count,
      semanticLabel: widget.semanticLabel,
      focusNode: _focus,
      itemBuilder: (context, item) => Padding(
        // The padding is the star's reach.
        padding:
            look.padding(Directionality.of(context)) ??
            EdgeInsets.all(
              enabled ? ApplianceSpacing.medium : ApplianceSpacing.hair,
            ),
        child: CustomPaint(
          size: Size.square(look.squareOf(widget.size)),
          painter: _StarPainter(
            rtl: Directionality.of(context) == TextDirection.rtl,
            lit: item.fill,
            colors: c,
            // A preview under the pointer lights brighter.
            ink:
                look.foregroundColor ??
                (item.isPreview ? c.signalTop : c.signal),
          ),
        ),
      ),
    );
    if (!enabled) return rating;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(ApplianceSpacing.small),
        border: Border.all(
          color: _ring ? c.focus : c.focus.withValues(alpha: 0),
          width: ApplianceTheme.of(context).moulding.focusWidth,
        ),
      ),
      child: rating,
    );
  }
}
