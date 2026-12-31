import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../material/metal.dart';
import '../material/paint.dart';
import '../material/part.dart';
import '../material/touch.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

// A finger holding a knob presses it as a key is pressed.
Set<WidgetState> _held(Set<WidgetState> states) => {
  ...states,
  if (states.contains(WidgetState.dragged)) WidgetState.pressed,
};

/// A knob that is turned to choose a value, with a scale round it and the value
/// below.
///
/// Drag it round or use the arrow keys; it moves from one [step] to the next.
/// Clockwise is always more, also where text runs from right to left.
///
/// ```dart
/// StreamlineDialPicker(
///   value: cabin,
///   min: 16,
///   max: 28,
///   format: (v, l) => '${l.formatDecimal(v)} °C',
///   onChanged: (v) => setState(() => cabin = v),
///   semanticLabel: 'Cabin temperature',
/// )
/// ```
///
/// {@category Inputs}
class StreamlineDialPicker extends StatelessWidget {
  /// A knob from [min] to [max], at [value].
  const StreamlineDialPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.step = 1,
    this.tickCount = 5,
    this.size = 180,
    this.format,
    this.semanticLabel,
    this.onChangeStart,
    this.onChangeEnd,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The value it points to.
  final double value;

  /// Called with each new value; null disables it.
  final ValueChanged<double>? onChanged;

  /// The least value.
  final double min;

  /// The largest value.
  final double max;

  /// The distance between two values it can have, from [min] on.
  final double step;

  /// About how many numbers the scale has.
  final int tickCount;

  /// The width and height. It grows with the user's text size, up to 1.6 times.
  /// Below 150 the scale has only its least and largest number.
  final double size;

  /// Writes a value for the scale, for the box below and for a screen reader.
  final String Function(double value, RawWidgetsLocalizations localizations)?
  format;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Called when a drag or a key begins to change the value.
  final ValueChanged<double>? onChangeStart;

  /// Called when a drag ends, or after a key changed the value.
  final ValueChanged<double>? onChangeEnd;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [StreamlineThemeData.dialPickerStyle]. Uses
  /// `foregroundColor`, `textStyle` and its effects
  /// ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    StreamlineTheme.of(context).dialPickerStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final m = Metal.of(context);
    final still = rawReduceMotionOf(context);
    final scaler = MediaQuery.textScalerOf(context);
    final side = size * (scaler.scale(16) / 16).clamp(1.0, 1.6);
    final steps = (max - min) / step;
    return RawDialPicker(
      value: value,
      onChanged: onChanged,
      min: min,
      max: max,
      step: step,
      tickCount: tickCount,
      format: format,
      semanticLabel: semanticLabel,
      onChangeStart: onChangeStart,
      onChangeEnd: onChangeEnd,
      focusNode: focusNode,
      autofocus: autofocus,
      matchTextDirection: false,
      builder: (context, d) {
        final scale = _DialScale(
          details: d,
          every: size >= 150,
          steps: steps <= 60 ? steps.round() : 0,
          style: m.theme.textTheme.small.copyWith(
            color: m.colors.inkSoft,
            fontSize: scaler.clamp(maxScaleFactor: 1.6).scale(12.5),
            fontFeatures: const [FontFeature.tabularFigures()],
            height: 1.2,
          ),
          direction: Directionality.of(context),
        );
        // The window: a line of its 15 px type and 4 px above and below.
        final foot = scaler.scale(15) * 1.3 + 8;
        final knob = scale.knobRadius(side / 2, foot);
        return SizedBox.square(
          dimension: side,
          child: Stack(
            children: [
              Positioned.fill(
                child: RepaintBoundary(
                  child: StreamlinePaint(
                    painter: _ScalePainter(scale, knob, d.states),
                  ),
                ),
              ),
              Center(
                child: SizedBox.square(
                  // Room round the knob for its shadow and focus lamp.
                  dimension: 2 * knob,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: d.valueAngle + math.pi / 2),
                    duration: still
                        ? Duration.zero
                        : const Duration(milliseconds: 130),
                    curve: Curves.easeOutBack,
                    builder: (context, turn, _) => MetalPart(
                      states: _held(d.states),
                      paint: (c, s, v) =>
                          _knob(m, c, s.center(Offset.zero), knob, turn, v),
                    ),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: ReadingWindow(
                  kind: StreamlineDialPicker,
                  lit: !d.states.contains(WidgetState.disabled),
                  child: Text(d.label, maxLines: 1, softWrap: false),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min))
      ..add(DoubleProperty('max', max))
      ..add(DoubleProperty('step', step));
  }
}

/// The small box that shows a picker's value.
class ReadingWindow extends StatelessWidget {
  /// A box with [child], in numbers of equal width.
  const ReadingWindow({
    required this.kind,
    super.key,
    required this.child,
    this.lit = true,
    this.widest = const [],
  });

  /// The component it belongs to, whose choice in [StreamlineMerges.byKind] it
  /// follows.
  final Type kind;

  /// The value, a [Text].
  final Widget child;

  /// Whether it is lit.
  final bool lit;

  /// The longest values it can show. It is as wide as the widest of them, so
  /// its width doesn't change with the value.
  final List<String> widest;

  static const EdgeInsets _pad = EdgeInsets.symmetric(
    horizontal: 13,
    vertical: 4,
  );

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final style = m.theme.textTheme.label.copyWith(
      color: m.figures(lit: lit),
      fontSize: 15,
      fontWeight: FontWeight.w600,
      height: 1.3,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return StreamlinePaint(
      painter: _Glass(m, streamlineSeated(context, kind)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: widest.isEmpty
              ? 0
              : widestLabel(context, widest, style, _pad.horizontal),
        ),
        child: Padding(
          padding: _pad,
          child: DefaultTextStyle.merge(
            style: style,
            textAlign: TextAlign.center,
            child: child,
          ),
        ),
      ),
    );
  }
}

class _Glass extends CustomPainter {
  _Glass(this.m, this.seated);

  final Metal m;
  final bool seated;

  @override
  void paint(Canvas c, Size s) =>
      m.instrument(c, rr(Offset.zero & s, m.corner(9)), seated);

  @override
  bool shouldRepaint(_Glass old) => old.m != m || old.seated != seated;
}

/// Draws a chrome knob whose pointer is turned by [turn] radians, clockwise
/// from the top.
void _knob(Metal m, Canvas c, Offset o, double r, double turn, PV v) {
  if (v.focus > 0) {
    // The lamp stands under the knob's foot: its light comes out below,
    // deepest at the foot, and stops short of the scale's marks.
    final down = m.night ? 3.0 : 5.0, out = m.night ? 7.0 : 3.5;
    final lamp = o + Offset(0, down);
    c.disc(
      lamp,
      r + out,
      radial(
        lamp,
        r + out,
        [
          withA(m.focusCore, v.focus),
          withA(m.focusCore, v.focus),
          if (m.night)
            withA(m.accent, 0.6 * v.focus)
          else
            withA(m.focusLamp, 0.7 * v.focus),
          withA(m.night ? m.accent : m.focusLamp, 0),
        ],
        [0, (r - 1.5) / (r + out), (r + 1) / (r + out), 1],
      ),
    );
  }
  final size = r / 26;
  final lift = -0.8 * v.press;
  final face = stadium(Rect.fromCircle(center: o, radius: r));
  c.blurred(
    Outline.round(face.shift(Offset(0, (2.8 + 1.6 * lift) * size))),
    (3 + 1.4 * lift) * size,
    // In dark mode the lamp outshines the knob's shade.
    Color.fromRGBO(0, 0, 0, m.night ? 0.6 * (1 - 0.85 * v.focus) : 0.34),
  );
  c.disc(
    o,
    r,
    radial(o - Offset(r * 0.3, r * 0.4), r * 1.5, [
      m.chrome[1],
      m.chrome[2],
      m.chrome[3],
    ]),
  );
  final cap = r * 0.76;
  final ribs = 2 * (r * 0.8).round();
  final rib = Paint()..strokeWidth = math.pi * r / ribs;
  for (var i = 0; i < ribs; i++) {
    final b = i * math.pi * 2 / ribs + turn;
    final d = Offset(math.sin(b), -math.cos(b));
    // Each rib's flank toward the lamp is lit, the other falls into shade.
    final facing = (1 + math.cos(b + 0.7)) / 2;
    rib.color = i.isEven
        ? Color.fromRGBO(0, 0, 0, 0.36 - 0.12 * facing)
        : withA(m.spec, 0.12 + (m.night ? 0.3 : 0.5) * facing);
    c.drawLine(o + d * (cap + 1), o + d * (r - 0.8), rib);
  }
  c.disc(o, r - 0.5, Ink(const Color(0x66101418)), stroke: 1);
  // The skirt falls away from the cap's edge.
  c.blurred(
    Outline.round(
      stadium(
        Rect.fromCircle(center: o + Offset(0, 1.2 * size), radius: cap + 0.6),
      ),
    ),
    1.6 * size,
    const Color(0x59000000),
  );
  m.spun(c, o, cap);
  c.disc(o, cap, Ink(const Color(0x40000000)), stroke: 1);
  m.streak(c, face, v);
  final d = Offset(math.sin(turn), -math.cos(turn));
  final groove = Paint()
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 2.2 * math.sqrt(size)
    ..color = m.night ? const Color(0xB3000000) : const Color(0xA6FFFFFF);
  final from = o + d * (cap * 0.3);
  final to = o + d * (cap * 0.8);
  // Cut into the cap: one lip lit, the groove filled with the legend's ink.
  c
    ..drawLine(from + const Offset(0, 0.9), to + const Offset(0, 0.9), groove)
    ..drawLine(from, to, groove..color = m.engraveInk)
    ..disc(
      o + d * (cap * 0.8),
      2.5 * math.sqrt(size),
      Ink(m.night ? m.accent : darken(m.accent, 0.05)),
    );
}

/// The scale round a knob: the places of its marks and numbers.
@immutable
class _DialScale {
  const _DialScale({
    required this.details,
    required this.every,
    required this.steps,
    required this.style,
    required this.direction,
  });

  final RawDialDetails details;

  /// Whether every long mark has a number; if not, only the first and the last
  /// have one.
  final bool every;

  /// How many steps have a mark; 0 when there are too many for marks.
  final int steps;
  final TextStyle style;
  final TextDirection direction;

  /// The space from the knob to the numbers, for the marks.
  static const double marks = 20;

  TextPainter words(RawScaleTick t) => TextPainter(
    text: TextSpan(text: t.label, style: style),
    textDirection: direction,
    maxLines: 1,
  )..layout();

  /// How far a box of size [s] reaches from its centre at [angle].
  static double reach(Size s, double angle) =>
      (math.cos(angle) * s.width / 2).abs() +
      (math.sin(angle) * s.height / 2).abs();

  /// Whether the mark [t] has a number.
  bool named(RawScaleTick t) =>
      every || t == details.ticks.first || t == details.ticks.last;

  /// The radius of the knob in a square of half the width [r], with [foot] left
  /// free for the value below. It is as large as the numbers of the scale
  /// allow.
  double knobRadius(double r, double foot) {
    var most = math.min(r * 0.54, r - foot - 5);
    for (final t in details.ticks) {
      if (!named(t)) continue;
      final p = words(t);
      final angle = details.angleOf(t.value);
      final x = math.cos(angle).abs(), y = math.sin(angle).abs();
      // How far out the figure's middle can stand.
      final out = math.min(
        x < 1e-6 ? double.infinity : (r - p.width / 2) / x,
        y < 1e-6 ? double.infinity : (r - p.height / 2) / y,
      );
      most = math.min(most, out - reach(p.size, angle) - marks);
      p.dispose();
    }
    return math.max(most, r * 0.28);
  }

  bool same(_DialScale o) =>
      o.details.startAngle == details.startAngle &&
      o.details.sweepAngle == details.sweepAngle &&
      o.details.min == details.min &&
      o.details.max == details.max &&
      listEquals(o.details.ticks, details.ticks) &&
      o.every == every &&
      o.steps == steps &&
      o.style == style &&
      o.direction == direction;
}

class _ScalePainter extends CustomPainter {
  _ScalePainter(this.scale, this.knob, Set<WidgetState> states)
    : off = states.contains(WidgetState.disabled);

  final _DialScale scale;
  final double knob;
  final bool off;

  @override
  void paint(Canvas c, Size s) {
    final o = s.center(Offset.zero);
    final d = scale.details;
    final ink = withA(scale.style.color!, off ? 0.78 : 1);
    final line = Paint()..strokeCap = StrokeCap.butt;
    void mark(double angle, double length, double weight) {
      final at = Offset(math.cos(angle), math.sin(angle));
      c.drawLine(
        o + at * (knob + 8),
        o + at * (knob + 8 + length),
        line
          ..strokeWidth = weight
          ..color = ink,
      );
    }

    final majors = {for (final t in d.ticks) d.angleOf(t.value)};
    // Too many steps to see have no marks of their own.
    if (scale.steps > 0) {
      for (var i = 0; i <= scale.steps; i++) {
        final a = d.startAngle + d.sweepAngle * i / scale.steps;
        if (!majors.any((m) => (m - a).abs() < 1e-3)) mark(a, 4, 1);
      }
    }
    for (final t in d.ticks) {
      final a = d.angleOf(t.value);
      mark(a, 7, 1.8);
      if (!scale.named(t)) continue;
      final p = scale.words(t);
      final at = knob + _DialScale.marks + _DialScale.reach(p.size, a);
      final middle = o + Offset(math.cos(a), math.sin(a)) * at;
      if (off) {
        p.text = TextSpan(
          text: t.label,
          style: scale.style.copyWith(color: ink),
        );
        p.layout();
      }
      p
        ..paint(c, middle - Offset(p.width / 2, p.height / 2))
        ..dispose();
    }
  }

  @override
  bool shouldRepaint(_ScalePainter old) =>
      !old.scale.same(scale) || old.knob != knob || old.off != off;
}

/// A ruler that slides under a needle to choose a value, with the value above
/// it.
///
/// Drag or throw it, or use the arrow keys; it comes to rest at a [step].
///
/// ```dart
/// StreamlineRulerPicker(
///   value: weight,
///   min: 30,
///   max: 200,
///   format: (v, l) => '${l.formatDecimal(v)} kg',
///   onChanged: (v) => setState(() => weight = v),
///   semanticLabel: 'Weight',
/// )
/// ```
///
/// {@category Inputs}
class StreamlineRulerPicker extends StatelessWidget {
  /// A ruler from [min] to [max], at [value].
  const StreamlineRulerPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.step = 1,
    this.majorEvery = 10,
    this.format,
    this.semanticLabel,
    this.onChangeStart,
    this.onChangeEnd,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The value under the needle.
  final double value;

  /// Called with each new value; null disables it.
  final ValueChanged<double>? onChanged;

  /// The least value.
  final double min;

  /// The largest value.
  final double max;

  /// The distance between two values it can have, from [min] on.
  final double step;

  /// How many steps there are from one long mark with a number to the next.
  final int majorEvery;

  /// Writes a value for the ruler, for the box above it and for a screen
  /// reader.
  final String Function(double value, RawWidgetsLocalizations localizations)?
  format;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Called when a drag or a key begins to change the value.
  final ValueChanged<double>? onChangeStart;

  /// Called when the ruler has come to rest.
  final ValueChanged<double>? onChangeEnd;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  static const double _between = 10;

  // From the glass's top: the air, the marks, the air under them.
  static const double _air = 9;
  static const double _mark = 20;
  static const double _under = 5;

  /// Its style, over [StreamlineThemeData.rulerPickerStyle]. Uses
  /// `backgroundColor` for the needle, `foregroundColor`, `textStyle` and its
  /// effects ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    StreamlineTheme.of(context).rulerPickerStyle,
  ], _build);

  Widget _build(BuildContext context) =>
      LayoutBuilder(builder: (context, box) => _ruler(context, box.maxWidth));

  Widget _ruler(BuildContext context, double width) {
    final m = Metal.of(context);
    final c = m.colors;
    final seated = streamlineSeated(context, StreamlineRulerPicker);
    final words = RawWidgetsLocalizations.of(context);
    final enabled = onChanged != null;
    final figures = m.theme.textTheme.small.copyWith(
      fontSize: 12.5,
      height: 1.2,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    String write(double v) => format?.call(v, words) ?? words.formatDecimal(v);
    // How far from the needle a figure stands whole behind the glass; past
    // it, it has gone under with the curve of the scale.
    final whole =
        width / 2 -
        _frame -
        widestLabel(context, [write(min), write(max)], figures, 0) / 2;
    final strip =
        _frame * 2 +
        _air +
        _mark +
        _under +
        MediaQuery.textScalerOf(context).scale(12.5) * 1.2 +
        6;
    final ruler = RawRulerPicker(
      value: value,
      onChanged: onChanged,
      min: min,
      max: max,
      step: step,
      majorEvery: majorEvery,
      spacing: _between,
      format: format,
      semanticLabel: semanticLabel,
      onChangeStart: onChangeStart,
      onChangeEnd: onChangeEnd,
      focusNode: focusNode,
      autofocus: autofocus,
      tickBuilder: (context, tick) {
        final i = ((tick.value - min) / step).round() % majorEvery;
        final half = majorEvery.isEven && i == majorEvery ~/ 2;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: _air),
            SizedBox(
              height: _mark,
              child: Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  width: tick.isMajor ? 1.8 : 1,
                  height: tick.isMajor
                      ? 15
                      : half
                      ? 11
                      : 7,
                  child: ColoredBox(color: tick.isMajor ? c.ink : c.inkSoft),
                ),
              ),
            ),
            if (tick.isMajor && tick.distance.abs() < whole) ...[
              const SizedBox(height: _under),
              // A figure may be wider than the marks it stands between.
              Expanded(
                child: OverflowBox(
                  alignment: Alignment.topCenter,
                  maxWidth: double.infinity,
                  child: Text(
                    tick.label,
                    maxLines: 1,
                    softWrap: false,
                    style: figures.copyWith(
                      color: withA(
                        c.ink,
                        math.min(1, (whole - tick.distance.abs()) / 8),
                      ),
                      fontWeight: tick.isSelected
                          ? FontWeight.w600
                          : FontWeight.w400,
                    ),
                  ),
                ),
              ),
            ],
          ],
        );
      },
      builder: (context, d, scale) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ReadingWindow(
            kind: StreamlineRulerPicker,
            lit: enabled,
            widest: [write(min), write(max)],
            child: Text(d.label, maxLines: 1, softWrap: false),
          ),
          const Gap(9),
          SizedBox(
            height: strip,
            child: StreamlinePaint(
              foregroundPainter: _Needle(m),
              child: MetalPart(
                // Turned off, the whole part is drained below, frame and all.
                states: d.states.difference({
                  WidgetState.disabled,
                  WidgetState.pressed,
                  WidgetState.dragged,
                }),
                reactive: enabled,
                travel: (_) => 0,
                paint: (cv, s, v) {
                  final r = rr(Offset.zero & s, m.corner(_corner));
                  m
                    ..window(cv, r, PV(focus: v.focus), seated)
                    // The scale is what a mouse takes hold of, not the glass.
                    ..spot(cv, r.deflate(_frame), v);
                },
                child: Padding(
                  padding: const EdgeInsets.all(_frame),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(
                      math.max(0, m.corner(_corner) - _frame),
                    ),
                    child: StreamlinePaint(
                      foregroundPainter: _ScaleShade(m),
                      child: scale,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    if (enabled) return ruler;
    return ColorFiltered(
      colorFilter: ColorFilter.matrix(unlit(m.night ? 0.58 : 0.84)),
      child: ruler,
    );
  }

  static const double _frame = 3.4;
  static const double _corner = 12;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min))
      ..add(DoubleProperty('max', max))
      ..add(DoubleProperty('step', step));
  }
}

/// Draws the shadow at both ends of a ruler.
class _ScaleShade extends CustomPainter {
  _ScaleShade(this.m);

  final Metal m;

  @override
  void paint(Canvas c, Size s) {
    final k = m.night ? 1.0 : 0.72;
    Color dark(double a) => Color.fromRGBO(0, 0, 0, a * k);
    final deep = math.min(54.0, s.width * 0.2);
    void end(Rect r, Alignment from, Alignment to) => c.rect(
      r,
      Ink.along(
        from.withinRect(r),
        to.withinRect(r),
        [dark(0.72), dark(0.26), dark(0.06), dark(0)],
        const [0, 0.36, 0.7, 1],
      ),
    );
    end(
      Rect.fromLTWH(0, 0, deep, s.height),
      Alignment.centerLeft,
      Alignment.centerRight,
    );
    end(
      Rect.fromLTWH(s.width - deep, 0, deep, s.height),
      Alignment.centerRight,
      Alignment.centerLeft,
    );
  }

  @override
  bool hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_ScaleShade old) => old.m != m;
}

/// Draws the needle of a ruler, over the marks and above the numbers.
class _Needle extends CustomPainter {
  _Needle(this.m);

  final Metal m;

  @override
  void paint(Canvas c, Size s) {
    final x = s.width / 2;
    const foot =
        StreamlineRulerPicker._frame +
        StreamlineRulerPicker._air +
        StreamlineRulerPicker._mark;
    final rod = Rect.fromLTRB(x - 1.2, 8, x + 1.2, foot);
    m.needle(c, rod, const Offset(1.6, 1.4));
    _chromePoint(c, m, AxisDirection.down, Rect.fromLTRB(x - 7, 3, x + 7, 13));
  }

  @override
  bool hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_Needle old) => old.m != m;
}

/// Draws a chrome point in [box] on the edge, where the value is read. It points
/// [to] the text.
void _chromePoint(Canvas c, Metal m, AxisDirection to, Rect box) {
  Path point(Rect box) => Path()
    ..addPolygon([
      ...switch (to) {
        AxisDirection.down => [box.topLeft, box.bottomCenter, box.topRight],
        AxisDirection.up => [box.bottomLeft, box.topCenter, box.bottomRight],
        AxisDirection.right => [box.topLeft, box.centerRight, box.bottomLeft],
        AxisDirection.left => [box.topRight, box.centerLeft, box.bottomRight],
      },
    ], true);
  softShape(
    c,
    to,
    box.shift(const Offset(0, 1.4)),
    point,
    sigma: 1.4,
    color: const Color(0x80000000),
  );
  c
    ..drawPath(point(box), m.chromePaint(box).paint)
    ..drawPath(
      point(box),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = m.night ? const Color(0x66F6DFA4) : const Color(0x80101418),
    );
}

/// A wheel of a [StreamlineWheelPicker]: how many items it has and the text of
/// each.
typedef StreamlineWheelColumn = RawPickerColumn;

/// Wheels to choose from, as the hours and the minutes of a time. Two points on
/// the edge mark the chosen row.
///
/// Drag or throw a wheel, or use the arrow keys on the one with the focus.
///
/// The wheels stand in reading order. Hours come before minutes in every
/// language, so for a time put the picker in a left-to-right [Directionality].
///
/// ```dart
/// StreamlineWheelPicker(
///   columns: [
///     StreamlineWheelColumn(itemCount: 24, itemLabel: (i) => '$i'),
///     StreamlineWheelColumn(itemCount: 60, itemLabel: (i) => '$i'),
///   ],
///   selection: [hour, minute],
///   onChanged: (s) => setState(() {
///     hour = s[0];
///     minute = s[1];
///   }),
///   semanticLabel: 'Departure time',
/// )
/// ```
///
/// {@category Inputs}
class StreamlineWheelPicker extends StatelessWidget {
  /// A picker with [columns], at [selection].
  const StreamlineWheelPicker({
    super.key,
    required this.columns,
    required this.selection,
    required this.onChanged,
    this.semanticLabel,
    this.visibleItemCount = 5,
    this.autofocus = false,
    this.style,
  });

  /// The wheels.
  final List<StreamlineWheelColumn> columns;

  /// The index each wheel is at.
  final List<int> selection;

  /// Called with each new selection; null disables it.
  final ValueChanged<List<int>>? onChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// How many items of a wheel show; 3 suits a small space.
  final int visibleItemCount;

  /// Whether the first wheel takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [StreamlineThemeData.wheelPickerStyle]. Uses
  /// `foregroundColor`, `textStyle` and its effects
  /// ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    StreamlineTheme.of(context).wheelPickerStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final m = Metal.of(context);
    final c = m.colors;
    final seated = streamlineSeated(context, StreamlineWheelPicker);
    final enabled = onChanged != null;
    final extent = math.max(
      40.0,
      MediaQuery.textScalerOf(context).scale(17) * 1.3 + 16,
    );
    final drums = RawPicker(
      columns: (_) => columns,
      selection: selection,
      onChanged: onChanged,
      itemExtent: extent,
      visibleItemCount: visibleItemCount,
      // A wide drum: the rows at the window's edge still read.
      diameterRatio: 1.5,
      semanticLabel: semanticLabel,
      autofocus: autofocus,
      itemBuilder: (context, item) => Center(
        child: Text(
          item.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: m.theme.textTheme.body.copyWith(
            fontSize: 17,
            height: 1.3,
            // Turned off, the drum still says what it stands at.
            color: item.enabled || item.selected
                ? c.ink
                : withA(c.inkSoft, 0.6),
            fontWeight: item.selected ? FontWeight.w600 : FontWeight.w400,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
      columnBuilder: (context, details, wheel) => StreamlinePaint(
        foregroundPainter: _DrumShade(m),
        child: MetalPart(
          // Turned off, the whole window is drained below, frame and all.
          states: details.states.difference({WidgetState.disabled}),
          reactive: enabled,
          paint: (cv, s, v) => _drum(m, cv, rr(Offset.zero & s, 4), v),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: wheel,
          ),
        ),
      ),
      layoutBuilder: (context, list) => StreamlinePaint(
        painter: _DrumCase(m, seated),
        foregroundPainter: _ReadingPoints(m),
        child: Padding(
          padding: const EdgeInsets.all(3.4 + _drumGap),
          child: Row(
            children: [
              for (final (i, drum) in list.indexed) ...[
                if (i > 0) const Gap(_drumGap + 1),
                Expanded(child: drum),
              ],
            ],
          ),
        ),
      ),
    );
    if (enabled) return drums;
    return ColorFiltered(
      colorFilter: ColorFilter.matrix(unlit(m.night ? 0.58 : 0.84)),
      child: drums,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<int>('selection', selection))
      ..add(IntProperty('visibleItemCount', visibleItemCount));
  }
}

// The dark round a drum, inside its case.
const double _drumGap = 2.6;

/// Draws a wheel. With the keyboard focus, a light behind it shows round the
/// chosen row.
void _drum(Metal m, Canvas c, RRect r, PV v) {
  final lamp = m.night ? m.accent : m.focusLamp;
  if (v.focus > 0) {
    final out = r.inflate(_drumGap);
    c.rrect(
      out,
      vgrad(
        out.outerRect,
        [
          withA(m.focusLamp, 0),
          withA(m.focusLamp, (m.night ? 0.55 : 1) * v.focus),
          withA(m.focusLamp, 0),
        ],
        const [0.16, 0.5, 0.84],
      ),
    );
  }
  c.rrect(r, Ink(m.colors.dial));
  if (v.focus > 0) {
    c.rrect(
      r,
      vgrad(
        r.outerRect,
        [
          withA(lamp, 0),
          withA(lamp, (m.night ? 0.5 : 0.62) * v.focus),
          withA(lamp, (m.night ? 0.5 : 0.62) * v.focus),
          withA(lamp, 0),
        ],
        const [0.12, 0.42, 0.58, 0.88],
      ),
    );
  }
  m.spot(c, r, v);
}

/// Draws the dark box the wheels stand in.
class _DrumCase extends CustomPainter {
  _DrumCase(this.m, this.seated);

  final Metal m;
  final bool seated;

  @override
  void paint(Canvas c, Size s) {
    final face = m.frame(c, rr(Offset.zero & s, m.corner(12)), 3.4, seated);
    c.rrect(face, Ink(m.colors.well));
  }

  @override
  bool shouldRepaint(_DrumCase old) => old.m != m || old.seated != seated;
}

/// Draws the shadows at the top and the bottom of a wheel.
class _DrumShade extends CustomPainter {
  _DrumShade(this.m);

  final Metal m;

  @override
  void paint(Canvas c, Size s) {
    final r = rr(Offset.zero & s, 4);
    final k = m.night ? 1.0 : 0.8;
    Color dark(double a) => Color.fromRGBO(0, 0, 0, a * k);
    c.rrect(
      r,
      vgrad(
        r.outerRect,
        [
          dark(0.78),
          dark(0.3),
          dark(0.07),
          dark(0),
          dark(0),
          dark(0.07),
          dark(0.3),
          dark(0.78),
        ],
        const [0, 0.14, 0.3, 0.42, 0.58, 0.7, 0.86, 1],
      ),
    );
    innerShadowAll(c, r, 1.6, dark(0.5));
  }

  @override
  bool hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_DrumShade old) => old.m != m;
}

/// Draws the points on both sides of the chosen row.
class _ReadingPoints extends CustomPainter {
  _ReadingPoints(this.m);

  final Metal m;

  @override
  void paint(Canvas c, Size s) {
    final y = s.height / 2;
    final box = Rect.fromLTWH(3, y - 7, 10, 14);
    _chromePoint(c, m, AxisDirection.right, box);
    _chromePoint(
      c,
      m,
      AxisDirection.left,
      box.shift(Offset(s.width - box.left - box.right, 0)),
    );
  }

  @override
  bool hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_ReadingPoints old) => old.m != m;
}
