import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/metal.dart';
import '../material/paint.dart';
import '../material/part.dart';
import '../material/touch.dart';
import 'common.dart';

// A finger holding a knob presses it as a key is pressed.
Set<WidgetState> _held(Set<WidgetState> states) => {
  ...states,
  if (states.contains(WidgetState.dragged)) WidgetState.pressed,
};

/// A value picked by turning a chrome knob: a ribbed skirt round a turned
/// cap, its engraved pointer standing at the value on a scale printed round
/// it. The value reads in a small window at the dial's foot.
///
/// Drag it round, or step it with the arrow keys: it clicks from one [step]
/// to the next. Keyboard focus lights the lamp under the knob. It turns
/// clockwise for more in every language, as a knob does.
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
  /// A dial from [min] to [max] standing at [value].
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
  });

  /// The value the knob points to.
  final double value;

  /// Called with each new value; null turns the dial off.
  final ValueChanged<double>? onChanged;

  /// The least value.
  final double min;

  /// The greatest value.
  final double max;

  /// The values it clicks to: every [step] from [min].
  final double step;

  /// About how many figures the scale prints.
  final int tickCount;

  /// The dial's width and height; it grows with the reader's text, to 160 %.
  /// Below 150 the scale prints only its least and greatest figures.
  final double size;

  /// How a value reads, on the scale, in the window and to a screen reader.
  final String Function(double value, RawWidgetsLocalizations localizations)?
  format;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Called as a drag or a key starts changing the value.
  final ValueChanged<double>? onChangeStart;

  /// Called as a drag ends, or after a key changed the value.
  final ValueChanged<double>? onChangeEnd;

  /// The focus node.
  final FocusNode? focusNode;

  /// Whether it takes the focus when first shown.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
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
                  child: CustomPaint(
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

/// The small window a picker's value is lit behind.
class ReadingWindow extends StatelessWidget {
  /// A window showing [child], in figures of even width.
  const ReadingWindow({
    super.key,
    required this.child,
    this.lit = true,
    this.widest = const [],
  });

  /// The value, a [Text].
  final Widget child;

  /// Whether the lamp behind it is on.
  final bool lit;

  /// The longest values it shows: it is as wide as the widest, so that it
  /// keeps still as the value changes.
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
    return CustomPaint(
      painter: _Glass(m, Seated.of(context)),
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
      m.instrument(c, rr(Offset.zero & s, 9), seated);

  @override
  bool shouldRepaint(_Glass old) => old.m != m || old.seated != seated;
}

/// A chrome knob from above: a ribbed skirt, a turned cap and an engraved
/// pointer at [turn] radians clockwise from straight up. Pressed, it sits
/// closer to its plate.
void _knob(Metal m, Canvas c, Offset o, double r, double turn, PV v) {
  if (v.focus > 0) {
    // The lamp stands under the knob's foot: its light comes out below,
    // deepest at the foot, and stops short of the scale's marks.
    final down = m.night ? 3.0 : 5.0, out = m.night ? 7.0 : 3.5;
    final lamp = o + Offset(0, down);
    c.drawCircle(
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
  c.drawCircle(
    o + Offset(0, (2.8 + 1.6 * lift) * size),
    r,
    Paint()
      // By night the lamp outshines the knob's shade.
      ..color = Color.fromRGBO(
        0,
        0,
        0,
        m.night ? 0.6 * (1 - 0.85 * v.focus) : 0.34,
      )
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, (3 + 1.4 * lift) * size),
  );
  final face = stadium(Rect.fromCircle(center: o, radius: r));
  c.drawCircle(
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
  c.drawCircle(
    o,
    r - 0.5,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = const Color(0x66101418),
  );
  // The skirt falls away from the cap's edge.
  c.drawCircle(
    o + Offset(0, 1.2 * size),
    cap + 0.6,
    Paint()
      ..color = const Color(0x59000000)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 1.6 * size),
  );
  m.spun(c, o, cap);
  c.drawCircle(
    o,
    cap,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = const Color(0x40000000),
  );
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
    ..drawCircle(
      o + d * (cap * 0.8),
      2.5 * math.sqrt(size),
      fill(m.night ? m.accent : darken(m.accent, 0.05)),
    );
}

/// A dial's printed scale: where its marks and figures go round a knob.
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

  /// Whether every long mark has its figure; only the two ends when false.
  final bool every;

  /// How many steps the scale marks; 0 for too many to print.
  final int steps;
  final TextStyle style;
  final TextDirection direction;

  /// From the knob's edge to a figure: the marks and the air round them.
  static const double marks = 20;

  TextPainter words(RawScaleTick t) => TextPainter(
    text: TextSpan(text: t.label, style: style),
    textDirection: direction,
    maxLines: 1,
  )..layout();

  /// How far a box of [s] reaches out from its middle along [angle].
  static double reach(Size s, double angle) =>
      (math.cos(angle) * s.width / 2).abs() +
      (math.sin(angle) * s.height / 2).abs();

  /// Whether the mark at [t] has its figure.
  bool named(RawScaleTick t) =>
      every || t == details.ticks.first || t == details.ticks.last;

  /// The knob's radius in a dial of half-width [r]: as large as leaves every
  /// figure inside the dial's square, and [foot] clear for the value's
  /// window.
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
    for (var i = 0; i <= scale.steps; i++) {
      final a = d.startAngle + d.sweepAngle * i / scale.steps;
      if (!majors.any((m) => (m - a).abs() < 1e-3)) mark(a, 4, 1);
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

/// A value picked on a radio's tuning dial: a printed scale that slides
/// behind a window's glass, under a needle that stands still. The value
/// reads in a small window above it.
///
/// Drag the scale, fling it, or step it with the arrow keys; it settles on a
/// [step]. It curves away into the dark at both ends. Keyboard focus lights
/// the lamp behind the window.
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
  /// A scale from [min] to [max] standing at [value].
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
  });

  /// The value under the needle.
  final double value;

  /// Called with each new value; null turns the ruler off.
  final ValueChanged<double>? onChanged;

  /// The least value.
  final double min;

  /// The greatest value.
  final double max;

  /// The values it settles on: every [step] from [min].
  final double step;

  /// How many steps from one long, numbered mark to the next.
  final int majorEvery;

  /// How a value reads, on the scale, in the window and to a screen reader.
  final String Function(double value, RawWidgetsLocalizations localizations)?
  format;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Called as a drag or a key starts changing the value.
  final ValueChanged<double>? onChangeStart;

  /// Called once the value has settled.
  final ValueChanged<double>? onChangeEnd;

  /// The focus node.
  final FocusNode? focusNode;

  /// Whether it takes the focus when first shown.
  final bool autofocus;

  static const double _between = 10;

  // From the glass's top: the air, the marks, the air under them.
  static const double _air = 9;
  static const double _mark = 20;
  static const double _under = 5;

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, box) => _ruler(context, box.maxWidth));

  Widget _ruler(BuildContext context, double width) {
    final m = Metal.of(context);
    final c = m.colors;
    final seated = Seated.of(context);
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
            lit: enabled,
            widest: [write(min), write(max)],
            child: Text(d.label, maxLines: 1, softWrap: false),
          ),
          const Gap(9),
          SizedBox(
            height: strip,
            child: CustomPaint(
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
                  final r = rr(Offset.zero & s, _corner);
                  m
                    ..window(cv, r, PV(focus: v.focus), seated)
                    // The scale is what a mouse takes hold of, not the glass.
                    ..spot(cv, r.deflate(_frame), v);
                },
                child: Padding(
                  padding: const EdgeInsets.all(_frame),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(_corner - _frame),
                    child: CustomPaint(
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

/// A ruler's scale curving away into the dark at both ends.
class _ScaleShade extends CustomPainter {
  _ScaleShade(this.m);

  final Metal m;

  @override
  void paint(Canvas c, Size s) {
    final k = m.night ? 1.0 : 0.72;
    Color dark(double a) => Color.fromRGBO(0, 0, 0, a * k);
    final deep = math.min(54.0, s.width * 0.2);
    void end(Rect r, Alignment from, Alignment to) => c.drawRect(
      r,
      Paint()
        ..shader = LinearGradient(
          begin: from,
          end: to,
          colors: [dark(0.72), dark(0.26), dark(0.06), dark(0)],
          stops: const [0, 0.36, 0.7, 1],
        ).createShader(r),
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

/// A ruler's needle: it hangs from a chrome point on the frame, over the
/// marks, and stops short of the figures.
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
    c
      ..drawRect(
        rod.shift(const Offset(1.6, 1.4)),
        Paint()
          ..color = Color.fromRGBO(0, 0, 0, m.night ? 0.6 : 0.26)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2),
      )
      ..drawRect(rod, fill(m.accent));
    _chromePoint(
      c,
      m,
      Path()
        ..moveTo(x - 7, 3)
        ..lineTo(x, 13)
        ..lineTo(x + 7, 3)
        ..close(),
    );
  }

  @override
  bool hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_Needle old) => old.m != m;
}

/// A chrome point on a window's frame, where it reads.
void _chromePoint(Canvas c, Metal m, Path point) => c
  ..drawPath(
    point.shift(const Offset(0, 1.4)),
    Paint()
      ..color = const Color(0x80000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.4),
  )
  ..drawPath(point, m.chromePaint(point.getBounds()))
  ..drawPath(
    point,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = m.night ? const Color(0x66F6DFA4) : const Color(0x80101418),
  );

/// A wheel picker's drum, as [StreamlineWheelPicker] takes it: how many
/// items it has and how each reads.
typedef StreamlineWheelColumn = RawPickerColumn;

/// Choices printed on drums behind a window, as on an odometer: flung,
/// dragged, or stepped with the arrow keys on the drum that has the focus.
/// Two chrome points on the window's frame mark the row it reads.
///
/// The drums curve away into the dark above and below. Keyboard focus lights
/// the lamp behind its drum. They stand in reading order; for a time, whose
/// hours come before its minutes in every language, put the picker in a
/// left-to-right [Directionality].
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
  /// Drums of [columns] standing at [selection].
  const StreamlineWheelPicker({
    super.key,
    required this.columns,
    required this.selection,
    required this.onChanged,
    this.semanticLabel,
    this.visibleItemCount = 5,
    this.autofocus = false,
  });

  /// The drums.
  final List<StreamlineWheelColumn> columns;

  /// Each drum's chosen index.
  final List<int> selection;

  /// Called with each new choice; null turns it off.
  final ValueChanged<List<int>>? onChanged;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// How many items each drum shows: 3 for a narrow window.
  final int visibleItemCount;

  /// Whether the first drum takes the focus when first shown.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final c = m.colors;
    final seated = Seated.of(context);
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
      columnBuilder: (context, details, wheel) => CustomPaint(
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
      layoutBuilder: (context, list) => CustomPaint(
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

/// A drum's printed face; keyboard focus lights it from behind, round the
/// row it reads: through the face, and out past its sides into the case.
void _drum(Metal m, Canvas c, RRect r, PV v) {
  final lamp = m.night ? m.accent : m.focusLamp;
  if (v.focus > 0) {
    final out = r.inflate(_drumGap);
    c.drawRRect(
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
  c.drawRRect(r, fill(m.colors.dial));
  if (v.focus > 0) {
    c.drawRRect(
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

/// The dark case the drums turn in, in a chrome bezel or a seat.
class _DrumCase extends CustomPainter {
  _DrumCase(this.m, this.seated);

  final Metal m;
  final bool seated;

  @override
  void paint(Canvas c, Size s) {
    final face = m.frame(c, rr(Offset.zero & s, 12), 3.4, seated);
    c.drawRRect(face, fill(m.colors.well));
  }

  @override
  bool shouldRepaint(_DrumCase old) => old.m != m || old.seated != seated;
}

/// A drum curving away into the case's dark, above and below.
class _DrumShade extends CustomPainter {
  _DrumShade(this.m);

  final Metal m;

  @override
  void paint(Canvas c, Size s) {
    final r = rr(Offset.zero & s, 4);
    final k = m.night ? 1.0 : 0.8;
    Color dark(double a) => Color.fromRGBO(0, 0, 0, a * k);
    c.drawRRect(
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

/// The chrome points on the frame, either side of the row it reads.
class _ReadingPoints extends CustomPainter {
  _ReadingPoints(this.m);

  final Metal m;

  @override
  void paint(Canvas c, Size s) {
    final y = s.height / 2;
    for (final side in const [1.0, -1.0]) {
      final x = side > 0 ? 3.0 : s.width - 3;
      _chromePoint(
        c,
        m,
        Path()
          ..moveTo(x, y - 7)
          ..lineTo(x + side * 10, y)
          ..lineTo(x, y + 7)
          ..close(),
      );
    }
  }

  @override
  bool hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_ReadingPoints old) => old.m != m;
}
