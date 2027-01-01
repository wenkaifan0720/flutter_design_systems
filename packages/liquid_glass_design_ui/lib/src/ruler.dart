import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/physics.dart' show FrictionSimulation;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawHaptics, RawValueHandle, RawWidgetsLocalizations;

import 'faint.dart';
import 'glass.dart' show GlassScope, GlassShape, accentTone;
import 'ring.dart';
import 'sizes.dart';
import 'tones.dart';

// The marks in the words' colour: 40 %, every major one 70 %, more with more contrast; the origin's dot 35 %.
const _minor = Tones(
  Color(0x66000000),
  Color(0x66FFFFFF),
  Color(0x99000000),
  Color(0x99FFFFFF),
);
const _major = Tones(
  Color(0xB3000000),
  Color(0xB3FFFFFF),
  Color(0xE6000000),
  Color(0xE6FFFFFF),
);
const _dot = Tones(
  Color(0x59000000),
  Color(0x59FFFFFF),
  Color(0x8C000000),
  Color(0x8CFFFFFF),
);

/// A value set on a scale that slides under a fixed place, as the straighten scale of Photos' editor.
///
/// Its marks stand [interval] apart, every [majorEvery]th darker. The one at the value, or the last one passed below it, is lit in the accent
/// and twice as tall, and goes from mark to mark as the scale slides under it; each mark passed is felt as a tick. A finger or a mouse pulls
/// the scale along, a point for a point, and a throw lets it run on until it slows to a stop or meets an end, where it stops dead; a wheel
/// and a trackpad slide it too. The arrows go a [step] up or down, Page Up and Down a tenth of the way, Home and End to the ends, and a
/// screen reader hears it as a slider. Where the scale is wider than its room it fades out at the edges.
///
/// Along a horizontal [axis] its values grow to the right (to the left right to left), and the marks stand on its foot. Upright they grow
/// upwards, and the marks stand at the side away from the page's start. The value is the app's to show, as Photos shows it in the button
/// of its tool above the scale. There is no glass on it: it is content, as Photos' is. Needs a [GlassScope] above it.
///
/// ```dart
/// GlassRulerPicker(
///   value: angle,
///   min: -45,
///   max: 45,
///   interval: 2.25,
///   step: 1,
///   origin: 0,
///   onChanged: (v) => setState(() => angle = v),
///   semanticLabel: 'Straighten',
/// )
/// ```
class GlassRulerPicker extends StatefulWidget {
  /// Creates a ruler.
  const GlassRulerPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.onChangeStart,
    this.onChangeEnd,
    required this.min,
    required this.max,
    this.interval,
    this.majorEvery = 10,
    this.step,
    this.origin,
    this.axis = Axis.horizontal,
    this.color,
    this.brightness,
    this.semanticLabel,
    this.semanticFormatterCallback,
    this.focusNode,
    this.autofocus = false,
  }) : assert(min < max),
       assert(value >= min && value <= max),
       assert(interval == null || interval > 0),
       assert(majorEvery > 0),
       assert(step == null || step > 0),
       assert(origin == null || (origin >= min && origin <= max));

  /// The value under the fixed place, from [min] to [max].
  final double value;

  /// Called as the scale slides, by a finger, a mouse, a wheel or a throw, and for keys and screen readers. It is faint and doesn't answer
  /// when null. Unless [value] follows, the scale stays where it is.
  final ValueChanged<double>? onChanged;

  /// Called with the value when a finger or the mouse takes the scale, and when it comes to rest after it is let go.
  final ValueChanged<double>? onChangeStart, onChangeEnd;

  /// The values at the two ends.
  final double min, max;

  /// How far apart two marks are, in the ruler's values; a fortieth of the way when null, as the 41 marks of Photos' scale.
  final double? interval;

  /// Every how many marks one is darker, counted from [min].
  final int majorEvery;

  /// How far an arrow key or a screen reader goes at once; [interval] when null.
  final double? step;

  /// A value marked with a dot beside the scale, as Photos marks no turn at all; shown while the lit mark is another. None when null.
  final double? origin;

  /// Which way the scale runs.
  final Axis axis;

  /// The colour of the lit mark; the page's accent when null.
  final Color? color;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// What a screen reader hears for a value; the last [step] passed, written with as many decimals as [step] has, when null.
  final String Function(double value)? semanticFormatterCallback;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  @override
  State<GlassRulerPicker> createState() => _GlassRulerPickerState();
}

// A phone's and an iPad's sizes, as Photos' scale: marks 9 apart and 14 long, the lit one 28; a Mac's three quarters of them.
class _Sizes {
  const _Sizes(
    this.gap,
    this.mark,
    this.thin,
    this.thick,
    this.lit,
    this.dot,
    this.fade,
  );

  final double gap, mark, thin, thick, lit, dot, fade;

  static const touch = _Sizes(9, 14, 1.4, 2, 28, 6, 40);
  static const desk = _Sizes(7, 11, 1.1, 1.6, 21, 4.5, 30);

  static _Sizes of(BuildContext context) =>
      GlassSizes.isDesktopOf(context) ? desk : touch;
}

class _GlassRulerPickerState extends State<GlassRulerPicker>
    with SingleTickerProviderStateMixin {
  // A throw runs on in the ruler's values, slowing as a page that is thrown does.
  late final AnimationController _coast = AnimationController.unbounded(
    vsync: this,
  )..addListener(() => _go(_coast.value));
  final _states = WidgetStatesController();
  // A pointer is down on it: it takes the keyboard, and shows no ring for it.
  bool _down = false;
  bool _pulled = false;
  // Where it is: the app's value, and between builds where the moves since have taken it, so that each of several in a frame counts.
  late double _at = widget.value;
  late int _mark = _markOf(widget.value);

  double get _interval => widget.interval ?? (widget.max - widget.min) / 40;
  bool get _upright => widget.axis == Axis.vertical;
  bool get _enabled => widget.onChanged != null;

  @override
  void didUpdateWidget(GlassRulerPicker old) {
    super.didUpdateWidget(old);
    _at = widget.value;
    _mark = _markOf(widget.value);
    if (!_enabled) _coast.stop();
  }

  @override
  void dispose() {
    _coast.dispose();
    _states.dispose();
    super.dispose();
  }

  // The mark that is lit: the one at the value, or the last one passed below it.
  int _markOf(double v) => ((v - widget.min) / _interval + 1e-9).floor();

  // Forward along the scale: to the right, to the left right to left, and up.
  double _forward(Offset d) => _upright
      ? -d.dy
      : Directionality.of(context) == TextDirection.rtl
      ? -d.dx
      : d.dx;

  void _go(double v) {
    final at = v.clamp(widget.min, widget.max).toDouble();
    // A throw stops dead at an end.
    if (at != v && _coast.isAnimating) _coast.stop();
    final mark = _markOf(at);
    if (mark != _mark) {
      _mark = mark;
      RawHaptics.of(context).selectionChanged?.call();
    }
    if (at == _at) return;
    _at = at;
    widget.onChanged?.call(at);
  }

  // The scale goes with what pulls it: forward by [points] lowers the value.
  void _by(double points) =>
      _go(_at - points * _interval / _Sizes.of(context).gap);

  void _start(DragStartDetails _) {
    _coast.stop();
    _pulled = true;
    widget.onChangeStart?.call(_at);
  }

  void _move(DragUpdateDetails d) => _by(_forward(d.delta));

  void _let(DragEndDetails d) {
    _pulled = false;
    final points = _forward(d.velocity.pixelsPerSecond);
    // Let go nearly still, it stays.
    if (points.abs() < 8) return widget.onChangeEnd?.call(_at);
    final speed = -points * _interval / _Sizes.of(context).gap;
    _coast.value = _at;
    _coast
        .animateWith(FrictionSimulation(.135, _at, speed))
        .whenCompleteOrCancel(() {
          if (mounted) widget.onChangeEnd?.call(_at);
        });
  }

  void _cancel() {
    if (!_pulled) return;
    _pulled = false;
    widget.onChangeEnd?.call(_at);
  }

  void _press(bool down) {
    if (!mounted) return;
    if (down) _coast.stop();
    if (down != _down) setState(() => _down = down);
  }

  // A wheel's or a trackpad's scroll slides it, half a point for a point, and nothing under it scrolls as well.
  void _signal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    GestureBinding.instance.pointerSignalResolver.register(event, (event) {
      final d = (event as PointerScrollEvent).scrollDelta;
      _coast.stop();
      _by(-(d.dx.abs() > d.dy.abs() ? d.dx : d.dy) / 2);
    });
  }

  String _words(double v) {
    final step = widget.step ?? _interval,
        passed = (v / step + 1e-9).floor() * step,
        written = step.toString(),
        point = written.indexOf('.'),
        digits = point < 0 || written.endsWith('.0')
            ? 0
            : math.min(3, written.length - point - 1);
    return RawWidgetsLocalizations.of(context)
        .formatDecimal(passed, fractionDigits: digits);
  }

  @override
  Widget build(BuildContext context) {
    final s = _Sizes.of(context),
        enabled = _enabled,
        rtl = Directionality.of(context) == TextDirection.rtl;
    final across = s.lit + s.dot + (_upright ? 14 : 6);
    final scale = RawValueHandle(
      value: widget.value,
      min: widget.min,
      max: widget.max,
      step: widget.step ?? _interval,
      onChanged: enabled ? _go : null,
      onChangeStart: widget.onChangeStart,
      onChangeEnd: widget.onChangeEnd,
      axis: widget.axis,
      dragging: _down,
      semanticLabel: widget.semanticLabel,
      semanticFormatterCallback: widget.semanticFormatterCallback ?? _words,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      mouseCursor: !enabled
          ? MouseCursor.defer
          : _upright
          ? SystemMouseCursors.resizeUpDown
          : SystemMouseCursors.resizeLeftRight,
      minimumSize: Size.zero,
      statesController: _states,
      builder: (context, states) => Faint(
        off: !enabled,
        child: Ring(
          shown: states.contains(WidgetState.focused),
          shape: const GlassShape.rounded(8),
          out: Ring.within + 1,
          child: SizedBox(
            width: _upright ? across : double.infinity,
            height: _upright ? double.infinity : across,
            child: TonesChange(
              brightness: widget.brightness,
              builder: (context, dark, strong) => CustomPaint(
                painter: _Scale(
                  value: widget.value,
                  min: widget.min,
                  max: widget.max,
                  interval: _interval,
                  major: widget.majorEvery,
                  origin: widget.origin,
                  sizes: s,
                  upright: _upright,
                  rtl: rtl,
                  minor: _minor.at(dark, strong),
                  majorInk: _major.at(dark, strong),
                  dot: _dot.at(dark, strong),
                  lit: widget.color ?? accentTone(context, dark, strong),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    if (!enabled) return scale;
    return Listener(
      onPointerDown: (_) => _press(true),
      onPointerUp: (_) => _press(false),
      onPointerCancel: (_) => _press(false),
      onPointerSignal: _signal,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragStart: _upright ? null : _start,
        onHorizontalDragUpdate: _upright ? null : _move,
        onHorizontalDragEnd: _upright ? null : _let,
        onHorizontalDragCancel: _upright ? null : _cancel,
        onVerticalDragStart: _upright ? _start : null,
        onVerticalDragUpdate: _upright ? _move : null,
        onVerticalDragEnd: _upright ? _let : null,
        onVerticalDragCancel: _upright ? _cancel : null,
        child: scale,
      ),
    );
  }
}

class _Scale extends CustomPainter {
  _Scale({
    required this.value,
    required this.min,
    required this.max,
    required this.interval,
    required this.major,
    required this.origin,
    required this.sizes,
    required this.upright,
    required this.rtl,
    required this.minor,
    required this.majorInk,
    required this.dot,
    required this.lit,
  });

  final double value, min, max, interval;
  final int major;
  final double? origin;
  final _Sizes sizes;
  final bool upright, rtl;
  final Color minor, majorInk, dot, lit;

  int _markOf(double v) => ((v - min) / interval + 1e-9).floor();

  @override
  void paint(Canvas canvas, Size size) {
    final s = sizes,
        along = upright ? size.height : size.width,
        centre = along / 2,
        count = ((max - min) / interval + 1e-9).floor();
    // Where a value stands along the scale.
    double at(double v) {
      final f = (v - value) / interval * s.gap;
      return upright || rtl ? centre - f : centre + f;
    }

    // Across, from the foot of the marks: the bottom, or upright the side away from the page's start.
    double across(double fromFoot) => upright
        ? (rtl ? fromFoot : size.width - fromFoot)
        : size.height - fromFoot;
    Offset p(double a, double c) => upright ? Offset(c, a) : Offset(a, c);
    // How much of a mark shows, fading out at the edges.
    double seen(double a) =>
        ((math.min(a, along - a) - s.fade * .2) / (s.fade * .8)).clamp(
          0.0,
          1.0,
        );
    final on = _markOf(value),
        half = (centre / s.gap).ceil() + 1,
        first = math.max(0, on - half),
        last = math.min(count, on + half);
    final line = Paint()..strokeCap = StrokeCap.round;
    for (var k = first; k <= last; k++) {
      final a = at(min + k * interval), o = seen(a);
      if (o <= 0 || k == on) continue;
      final strong = k % major == 0, w = strong ? s.thick : s.thin;
      final ink = strong ? majorInk : minor;
      line
        ..strokeWidth = w
        ..color = ink.withValues(alpha: ink.a * o);
      canvas.drawLine(p(a, across(w / 2)), p(a, across(s.mark - w / 2)), line);
    }
    final reads = at(min + on * interval);
    line
      ..strokeWidth = s.thick
      ..color = lit;
    canvas.drawLine(
      p(reads, across(s.thick / 2)),
      p(reads, across(s.lit - s.thick / 2)),
      line,
    );
    final o = origin;
    if (o != null && _markOf(o) != on) {
      final a = at(o), shown = seen(a);
      if (shown > 0) {
        canvas.drawCircle(
          p(a, across(s.mark + s.dot * 1.36 + s.dot / 2)),
          s.dot / 2,
          Paint()..color = dot.withValues(alpha: dot.a * shown),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_Scale old) =>
      old.value != value ||
      old.min != min ||
      old.max != max ||
      old.interval != interval ||
      old.major != major ||
      old.origin != origin ||
      old.sizes != sizes ||
      old.upright != upright ||
      old.rtl != rtl ||
      old.minor != minor ||
      old.majorInk != majorInk ||
      old.dot != dot ||
      old.lit != lit;
}
