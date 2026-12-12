part of 'data_views.dart';

/// A value picked on a ruler: ruled ticks, a numbered one every [majorEvery]
/// steps, the value written over the scale in the ledger's figures and a
/// double rule in the accent over the middle, as under a total.
///
/// The picker is ui_core's [RawRulerPicker]. A drag moves the scale, a fling
/// coasts on and settles on a step, a mouse wheel or a trackpad scrolls it,
/// and each step crossed is felt where the platform gives feedback. It is one
/// Tab stop: the arrows move a step (Right and Up raise it; Left in right to
/// left), Page Up and Page Down [majorEvery] steps, Home and End the ends. A
/// screen reader hears a slider: [semanticLabel] (else [label]) and the value
/// as [valueFormat] writes it. Inside a field in error it reads as invalid and
/// takes the error ink. Right to left, the values grow to the left.
///
/// It fills the width it is given and stands as tall as its words need, the
/// ticks' numbers written without the unit the value carries.
///
/// ```dart
/// LedgerRulerPicker(
///   value: weight,
///   min: 30,
///   max: 200,
///   label: 'Weight',
///   valueFormat: const RawChartValueFormat(suffix: ' kg'),
///   onChanged: (next) => setState(() => weight = next),
/// )
/// ```
class LedgerRulerPicker extends StatelessWidget {
  /// A ruler picking [value] from [min] to [max] in steps of [step].
  const LedgerRulerPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.step = 1,
    this.majorEvery = 10,
    this.label,
    this.valueFormat,
    this.semanticLabel,
    this.onChangeStart,
    this.onChangeEnd,
    this.focusNode,
    this.autofocus = false,
  }) : assert(min < max, 'min reaches max'),
       assert(step > 0, 'a step moves'),
       assert(majorEvery > 0, 'a major tick comes round');

  /// The value under the indicator, from [min] to [max].
  final double value;

  /// Called with each step the scale settles on; null turns the picker off.
  final ValueChanged<double>? onChanged;

  /// The scale's least value.
  final double min;

  /// The scale's greatest value.
  final double max;

  /// The step the scale settles on.
  final double step;

  /// How many steps from one labelled tick to the next.
  final int majorEvery;

  /// What it sets, over the value; also its screen reader name when
  /// [semanticLabel] is null.
  final String? label;

  /// How the value and the ticks are written, with their unit; null, the
  /// reader's numbers.
  final RawChartValueFormat? valueFormat;

  /// What a screen reader calls it; null, [label].
  final String? semanticLabel;

  /// Called with the value when a drag or a key starts to move it.
  final ValueChanged<double>? onChangeStart;

  /// Called with the value the scale settles on when a move ends.
  final ValueChanged<double>? onChangeEnd;

  /// The picker's focus node.
  final FocusNode? focusNode;

  /// Whether it takes the focus when first built.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final ink = _LedgerDataInk.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final format = valueFormat;
    final label = this.label;
    // The ticks' numbers, without the unit.
    final numbers = RawChartValueFormat(fractionDigits: format?.fractionDigits);
    // The numbers the scale starts with and its last, the widest among them.
    final ends = {
      for (var i = 0; i < 4; i++)
        numbers.format(math.min(max, min + i * majorEvery * step), words),
      numbers.format(max, words),
    };
    Size sizeOf(String text, TextStyle style) =>
        _LedgerRulerTick._sizeOf(context, text, style);
    final caption = sizeOf(ends.join(' '), ink.caption).height;
    // A number at every so many long ticks, so the widest keeps clear of the
    // next.
    final widest = ends
        .map((number) => sizeOf(number, ink.caption).width)
        .reduce(math.max);
    final every =
        ((widest + _LedgerRulerTick._gap) / (ink.tickSpacing * majorEvery))
            .ceil();

    // The scale: the long ticks, their numbers under them and room round them.
    final scaleHeight = ink.numberTop + caption + ink.gap;
    // The reading's line, in the script the scale is written in.
    final reading = format == null
        ? ends.join(' ')
        : '${format.format(min, words)} ${format.format(max, words)}';
    // Room the look's frame takes round the scale.
    final outset = ink.frameOutset;
    final height =
        (label == null ? 0 : sizeOf(label, ink.caption).height) +
        sizeOf(reading, ink.rulerReading(error: false)).height +
        ink.gap / 2 +
        scaleHeight +
        2 * outset;
    return LayoutBuilder(
      builder: (context, box) => SizedBox(
        height: height,
        child: RawRulerPicker(
          value: value,
          onChanged: onChanged,
          min: min,
          max: max,
          step: step,
          majorEvery: majorEvery,
          spacing: ink.tickSpacing,
          format: format?.format,
          semanticLabel: semanticLabel ?? label,
          onChangeStart: onChangeStart,
          onChangeEnd: onChangeEnd,
          focusNode: focusNode,
          autofocus: autofocus,
          tickBuilder: (context, tick) => _LedgerRulerTick(
            tick: tick,
            ink: ink,
            number: numbers.format(tick.value, words),
            height: ink.numberTop + caption,
            numbered:
                tick.isMajor &&
                ((tick.value - min) / (step * majorEvery)).round() % every == 0,
            // Without the fade a number the scale's ends would cut is left out.
            room: ink.rulerFade ? double.infinity : box.maxWidth / 2 - outset,
          ),
          builder: (context, ruler, scale) {
            final error = ruler.states.contains(WidgetState.error);
            final off = ruler.states.contains(WidgetState.disabled);
            return Opacity(
              opacity: off ? ink.offOpacity : 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (label != null)
                    Text(
                      label,
                      style: ink.caption,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      ruler.label,
                      style: ink.rulerReading(error: error),
                      maxLines: 1,
                    ),
                  ),
                  SizedBox(height: ink.gap / 2),
                  Padding(
                    padding: EdgeInsets.all(outset),
                    child: SizedBox(
                      height: scaleHeight,
                      child: LayoutBuilder(
                        builder: (context, box) => ink.focusFrame(
                          context,
                          focused: ruler.states.contains(WidgetState.focused),
                          frame: Offset.zero & box.biggest,
                          child: CustomPaint(
                            painter: _LedgerRulerPlate(ink),
                            foregroundPainter: _LedgerRulerIndicator(
                              ink,
                              error: error,
                              focused: ruler.states.contains(
                                WidgetState.focused,
                              ),
                            ),
                            child: ink.rulerFade
                                ? _LedgerRulerFade(child: scale)
                                : ClipRect(child: scale),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has('onChanged', onChanged),
      )
      ..add(DoubleProperty('min', min, defaultValue: 0.0))
      ..add(DoubleProperty('max', max, defaultValue: 100.0))
      ..add(DoubleProperty('step', step, defaultValue: 1.0))
      ..add(IntProperty('majorEvery', majorEvery, defaultValue: 10))
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(
        DiagnosticsProperty<RawChartValueFormat>(
          'valueFormat',
          valueFormat,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has(
          'onChangeStart',
          onChangeStart,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has(
          'onChangeEnd',
          onChangeEnd,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

// One tick of the scale, centred in its slot: a long one with its value
// under it every major step.
class _LedgerRulerTick extends StatelessWidget {
  const _LedgerRulerTick({
    required this.tick,
    required this.ink,
    required this.number,
    required this.numbered,
    required this.height,
    required this.room,
  });

  final RawRulerTickDetails tick;
  final _LedgerDataInk ink;
  final String number;

  // Whether its number is written: on every long tick while they fit, else on
  // every second, third...
  final bool numbered;

  // Every tick stands as tall as a numbered one, so all hang from one edge.
  final double height;

  // How far from the middle a number may reach.
  final double room;

  // The least room between two numbers.
  static const double _gap = 8;

  // [text] on one line at the reader's text size, under the page's line
  // height rules.
  static Size _sizeOf(BuildContext context, String text, TextStyle style) {
    final ambient = DefaultTextStyle.of(context);
    final painter = TextPainter(
      text: TextSpan(text: text, style: ambient.style.merge(style)),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
      textHeightBehavior:
          DefaultTextHeightBehavior.maybeOf(context) ??
          ambient.textHeightBehavior,
    )..layout();
    final size = painter.size;
    painter.dispose();
    return size;
  }

  bool _fits(BuildContext context) =>
      room == double.infinity ||
      tick.distance.abs() +
              (_sizeOf(context, number, ink.caption).width + _gap) / 2 <=
          room;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: Column(
      children: [
        CustomPaint(
          size: Size(ink.tickSpacing, ink.tickLength(major: tick.isMajor)),
          painter: _LedgerTickPainter(
            ink,
            major: tick.isMajor,
            distance: tick.distance,
          ),
        ),
        if (numbered && _fits(context)) ...[
          SizedBox(height: ink.numberTop - ink.tickLength(major: true)),
          // Past its slot where the number is wider.
          OverflowBox(
            maxWidth: double.infinity,
            fit: OverflowBoxFit.deferToChild,
            child: Text(
              number,
              style: ink.caption,
              maxLines: 1,
              softWrap: false,
            ),
          ),
        ],
      ],
    ),
  );
}

class _LedgerTickPainter extends CustomPainter {
  _LedgerTickPainter(this.ink, {required this.major, required this.distance});

  final _LedgerDataInk ink;
  final bool major;
  final double distance;

  @override
  void paint(Canvas canvas, Size size) =>
      ink.paintTick(canvas, size, major: major, distance: distance);

  @override
  bool shouldRepaint(_LedgerTickPainter old) =>
      old.ink != ink || old.major != major || old.distance != distance;
}

class _LedgerRulerPlate extends CustomPainter {
  _LedgerRulerPlate(this.ink);

  final _LedgerDataInk ink;

  @override
  void paint(Canvas canvas, Size size) =>
      ink.paintPlot(canvas, Offset.zero & size);

  @override
  bool shouldRepaint(_LedgerRulerPlate old) => old.ink != ink;
}

class _LedgerRulerIndicator extends CustomPainter {
  _LedgerRulerIndicator(this.ink, {required this.error, required this.focused});

  final _LedgerDataInk ink;
  final bool error;
  final bool focused;

  @override
  void paint(Canvas canvas, Size size) => ink.paintIndicator(
    canvas,
    Offset.zero & size,
    error: error,
    focused: focused,
  );

  @override
  bool shouldRepaint(_LedgerRulerIndicator old) =>
      old.ink != ink || old.error != error || old.focused != focused;
}

// The scale fading out toward its ends.
class _LedgerRulerFade extends StatelessWidget {
  const _LedgerRulerFade({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ShaderMask(
    blendMode: BlendMode.dstIn,
    shaderCallback: (bounds) => const LinearGradient(
      colors: [
        Color(0x00000000),
        Color(0xFF000000),
        Color(0xFF000000),
        Color(0x00000000),
      ],
      stops: [0, 0.18, 0.82, 1],
    ).createShader(bounds),
    child: ClipRect(child: child),
  );
}

/// A value picked on a printed instrument dial: a fine-ruled scale round
/// two thirds of a turn (a hairline a step, a longer one at each
/// labelled tick, its figure inside it in Ledger's numerals), a band outside
/// the rules hatched from the least value to the picked one, and a hairline
/// needle from a ringed hub. The value stands in Ledger's figures in the
/// scale's open foot, [label] under it. While the keyboard's focus is on it a
/// double rule stands under the value, as under a focused field.
///
/// The dial is ui_core's [RawDialPicker]: a press or a drag anywhere on it
/// points the value at the pointer's angle (past the scale's ends, the
/// nearer end), snapped to [step]. It is one Tab stop: the arrows move a
/// step, Page Up and Page Down [pageStep] (a tenth of the scale when null),
/// Home and End the ends. A screen reader hears a slider: [semanticLabel]
/// (else [label]) and the value as [valueFormat] writes it. Inside a field in
/// error the needle and the value take the error ink. The scale runs from the
/// reading start, the other way round right to left.
///
/// ```dart
/// LedgerDialPicker(
///   value: celsius,
///   min: 10,
///   max: 30,
///   step: 0.5,
///   label: 'Thermostat',
///   valueFormat: const RawChartValueFormat(suffix: ' °C', fractionDigits: 1),
///   onChanged: (next) => setState(() => celsius = next),
/// )
/// ```
class LedgerDialPicker extends StatelessWidget {
  /// A dial picking [value] from [min] to [max] in steps of [step].
  const LedgerDialPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.step = 1,
    this.pageStep,
    this.label,
    this.valueFormat,
    this.tickCount = 5,
    this.size = 180,
    this.semanticLabel,
    this.onChangeStart,
    this.onChangeEnd,
    this.focusNode,
    this.autofocus = false,
  }) : assert(min < max, 'min reaches max'),
       assert(step > 0, 'a step moves');

  /// The value the dial points at, from [min] to [max].
  final double value;

  /// Called with each step the dial is pointed at; null turns it off.
  final ValueChanged<double>? onChanged;

  /// The scale's least value.
  final double min;

  /// The scale's greatest value.
  final double max;

  /// The step the dial snaps to.
  final double step;

  /// How far Page Up and Page Down move it; null, a tenth of the scale.
  final double? pageStep;

  /// What it sets, under the value; also its screen reader name when
  /// [semanticLabel] is null.
  final String? label;

  /// How the value and the scale's ends are written, with their unit; null,
  /// the reader's numbers.
  final RawChartValueFormat? valueFormat;

  /// How many labelled ticks stand round the scale, its ends included.
  final int tickCount;

  /// The dial's width and height at the reader's text size; it grows with
  /// the text, as the figures round it do, and stands smaller in a narrower
  /// box.
  final double size;

  /// What a screen reader calls it; null, [label].
  final String? semanticLabel;

  /// Called with the value when a drag or a key starts to move it.
  final ValueChanged<double>? onChangeStart;

  /// Called with the value when a move ends.
  final ValueChanged<double>? onChangeEnd;

  /// The dial's focus node.
  final FocusNode? focusNode;

  /// Whether it takes the focus when first built.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final ink = _LedgerDataInk.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final format = valueFormat;
    final label = this.label;
    // The ticks' figures, without the unit.
    final numbers = RawChartValueFormat(fractionDigits: format?.fractionDigits);
    final words = RawWidgetsLocalizations.of(context);
    return RawDialPicker(
      value: value,
      onChanged: onChanged,
      min: min,
      max: max,
      step: step,
      pageStep: pageStep,
      tickCount: tickCount,
      format: format?.format,
      semanticLabel: semanticLabel ?? label,
      onChangeStart: onChangeStart,
      onChangeEnd: onChangeEnd,
      focusNode: focusNode,
      autofocus: autofocus,
      // Two thirds of a turn, as a printed instrument's scale runs, the foot
      // open for the value.
      startAngle: 5 * math.pi / 6,
      sweepAngle: 4 * math.pi / 3,
      builder: (context, dial) {
        final error = dial.states.contains(WidgetState.error);
        final focused = dial.states.contains(WidgetState.focused);
        return Opacity(
          opacity: dial.states.contains(WidgetState.disabled)
              ? ink.offOpacity
              : 1,
          child: _LedgerDialSquare(
            side: scaler.scale(size),
            child: CustomPaint(
              painter: _LedgerDialPainter(
                dial: dial,
                t: ink.t,
                figure: ink.figure,
                scaler: scaler,
                numbers: [
                  for (final tick in dial.ticks)
                    numbers.format(tick.value, words),
                ],
                error: error,
              ),
              child: Align(
                // The value and the label stand in the scale's open foot.
                alignment: Alignment.bottomCenter,
                child: FractionallySizedBox(
                  widthFactor: .6,
                  heightFactor: .31,
                  child: Column(
                    children: [
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: IntrinsicWidth(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  dial.label,
                                  style: ink.t.figureSmall.copyWith(
                                    color: error
                                        ? ink.t.danger
                                        : ink.t.textPrimary,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                ),
                                // The focused field's double rule, under the
                                // value.
                                SizedBox(
                                  height: LedgerSpacing.s4,
                                  child: focused
                                      ? CustomPaint(
                                          painter: _LedgerFocusRule(
                                            ink.t.textPrimary,
                                          ),
                                        )
                                      : null,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (label != null)
                        Text(
                          label,
                          style: ink.caption,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
              ),
            ),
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
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has('onChanged', onChanged),
      )
      ..add(DoubleProperty('min', min, defaultValue: 0.0))
      ..add(DoubleProperty('max', max, defaultValue: 100.0))
      ..add(DoubleProperty('step', step, defaultValue: 1.0))
      ..add(DoubleProperty('pageStep', pageStep, defaultValue: null))
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(
        DiagnosticsProperty<RawChartValueFormat>(
          'valueFormat',
          valueFormat,
          defaultValue: null,
        ),
      )
      ..add(IntProperty('tickCount', tickCount, defaultValue: 5))
      ..add(DoubleProperty('size', size, defaultValue: 180.0))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has(
          'onChangeStart',
          onChangeStart,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has(
          'onChangeEnd',
          onChangeEnd,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

// The printed dial: the hatched band, the ruled scale with its figures, the
// needle and its hub.
class _LedgerDialPainter extends CustomPainter {
  _LedgerDialPainter({
    required this.dial,
    required this.t,
    required this.figure,
    required this.scaler,
    required this.numbers,
    required this.error,
  });

  final RawDialDetails dial;
  final LedgerThemeData t;
  final TextStyle figure;
  final TextScaler scaler;

  /// Each labelled tick's figure, in the ticks' order.
  final List<String> numbers;
  final bool error;

  // The band's width, outside the rules.
  static const double _band = 7;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final outer = size.shortestSide / 2 - 2;
    final inner = outer - _band;
    if (inner <= 12) return;
    final page = t.textPrimary;
    final start = dial.startAngle;
    final sweep = dial.sweepAngle;
    final span = dial.max - dial.min;
    final reading = span <= 0 ? 0.0 : (dial.value - dial.min) / span;
    Rect ring(double r) => Rect.fromCircle(center: centre, radius: r);
    // The band: a faint frame round the whole scale, hatched and edged in
    // the ink to the value.
    final faint = ledgerStroke(ledgerWithOpacity(page, .22), .7);
    canvas
      ..drawArc(ring(outer), start, sweep, false, faint)
      ..drawArc(ring(inner), start, sweep, false, faint);
    for (final end in [start, start + sweep]) {
      canvas.drawLine(
        centre + RawGaugeDetails.offsetOf(end, inner),
        centre + RawGaugeDetails.offsetOf(end, outer),
        faint,
      );
    }
    if (reading > 0) {
      final to = sweep * reading;
      bool inside(double x, double y) {
        final d = Offset(x, y) - centre;
        final r = d.distance;
        if (r < inner || r > outer) return false;
        var turn = (math.atan2(d.dy, d.dx) - start) % (2 * math.pi);
        if (sweep < 0) turn = turn == 0 ? 0 : turn - 2 * math.pi;
        final along = turn / sweep;
        return along >= 0 && along <= reading;
      }

      final box = ring(outer);
      canvas.drawPath(
        ledgerHatch(
          inside,
          box.left,
          box.top,
          box.right,
          box.bottom,
          3.3,
          angle: 60,
        ),
        ledgerStroke(ledgerWithOpacity(page, .8), .75),
      );
      final edge = ledgerStroke(page, .9);
      canvas
        ..drawArc(ring(outer), start, to, false, edge)
        ..drawArc(ring(inner), start, to, false, edge)
        ..drawLine(
          centre + RawGaugeDetails.offsetOf(start, inner),
          centre + RawGaugeDetails.offsetOf(start, outer),
          edge,
        );
    }
    // The rules: a hairline at each fifth of a labelled step, a longer
    // one in the ink at each labelled tick, its figure inside it.
    final ticks = dial.ticks;
    final rule = inner - 2;
    final hair = ledgerStroke(ledgerWithOpacity(page, .55), .6);
    for (var i = 0; i + 1 < ticks.length; i++) {
      final a = ticks[i].position;
      final b = ticks[i + 1].position;
      for (var k = 1; k < 5; k++) {
        final angle = a + (b - a) * k / 5;
        canvas.drawLine(
          centre + RawGaugeDetails.offsetOf(angle, rule),
          centre + RawGaugeDetails.offsetOf(angle, rule - 4),
          hair,
        );
      }
    }
    final major = ledgerStroke(page, 1);
    for (final (i, tick) in ticks.indexed) {
      canvas.drawLine(
        centre + RawGaugeDetails.offsetOf(tick.position, rule),
        centre + RawGaugeDetails.offsetOf(tick.position, rule - 8),
        major,
      );
      if (i >= numbers.length) continue;
      final text = TextPainter(
        text: TextSpan(
          text: numbers[i],
          style: figure.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      // Set inside the rule, its middle on the tick's line.
      final reach = rule - 8 - 3 - math.max(text.width, text.height) / 2;
      final at = centre + RawGaugeDetails.offsetOf(tick.position, reach);
      text.paint(canvas, at - Offset(text.width / 2, text.height / 2));
      text.dispose();
    }
    // The needle: a hairline from the hub to the rules, the hub ringed.
    final ink = error ? t.danger : page;
    final angle = dial.startAngle + sweep * reading;
    canvas
      ..drawLine(
        centre,
        centre + RawGaugeDetails.offsetOf(angle, rule - 1),
        ledgerStroke(ink, 1),
      )
      ..drawCircle(centre, 3.5, Paint()..color = t.background)
      ..drawCircle(centre, 3.5, ledgerStroke(ink, 1));
  }

  @override
  bool shouldRepaint(_LedgerDialPainter old) =>
      old.dial != dial ||
      old.t != t ||
      old.figure != figure ||
      old.scaler != scaler ||
      !listEquals(old.numbers, numbers) ||
      old.error != error;
}

// A square [side] across, smaller in a narrower box, at the start of a wider
// one.
class _LedgerDialSquare extends StatelessWidget {
  const _LedgerDialSquare({required this.side, required this.child});

  final double side;
  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.topStart,
    widthFactor: 1,
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: BoxConstraints.loose(Size.square(side)),
      child: AspectRatio(aspectRatio: 1, child: child),
    ),
  );
}
