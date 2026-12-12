part of 'data_views.dart';

/// A value picked on a ruler: 1 px ticks, a numbered one every [majorEvery]
/// steps, the value written over the scale and a platinum slider grip over
/// the middle.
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
/// RetroDesktopRulerPicker(
///   value: weight,
///   min: 30,
///   max: 200,
///   label: 'Weight',
///   valueFormat: const RawChartValueFormat(suffix: ' kg'),
///   onChanged: (next) => setState(() => weight = next),
/// )
/// ```
class RetroDesktopRulerPicker extends StatelessWidget {
  /// A ruler picking [value] from [min] to [max] in steps of [step].
  const RetroDesktopRulerPicker({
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
    final ink = _RetroDesktopDataInk.of(context);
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
        _RetroDesktopRulerTick._sizeOf(context, text, style);
    final caption = sizeOf(ends.join(' '), ink.caption).height;
    // A number at every so many long ticks, so the widest keeps clear of the
    // next.
    final widest = ends
        .map((number) => sizeOf(number, ink.caption).width)
        .reduce(math.max);
    final every =
        ((widest + _RetroDesktopRulerTick._gap) /
                (ink.tickSpacing * majorEvery))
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
          tickBuilder: (context, tick) => _RetroDesktopRulerTick(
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
                            painter: _RetroDesktopRulerPlate(ink),
                            foregroundPainter: _RetroDesktopRulerIndicator(
                              ink,
                              error: error,
                              focused: ruler.states.contains(
                                WidgetState.focused,
                              ),
                            ),
                            child: ink.rulerFade
                                ? _RetroDesktopRulerFade(child: scale)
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
class _RetroDesktopRulerTick extends StatelessWidget {
  const _RetroDesktopRulerTick({
    required this.tick,
    required this.ink,
    required this.number,
    required this.numbered,
    required this.height,
    required this.room,
  });

  final RawRulerTickDetails tick;
  final _RetroDesktopDataInk ink;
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
        retroDesktopOwnSize(
          width: ink.tickSpacing,
          height: ink.tickLength(major: tick.isMajor),
          child: CustomPaint(
            painter: _RetroDesktopTickPainter(
              ink,
              major: tick.isMajor,
              distance: tick.distance,
            ),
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

class _RetroDesktopTickPainter extends CustomPainter {
  _RetroDesktopTickPainter(
    this.ink, {
    required this.major,
    required this.distance,
  });

  final _RetroDesktopDataInk ink;
  final bool major;
  final double distance;

  @override
  void paint(Canvas canvas, Size size) =>
      ink.paintTick(canvas, size, major: major, distance: distance);

  @override
  bool shouldRepaint(_RetroDesktopTickPainter old) =>
      old.ink != ink || old.major != major || old.distance != distance;
}

class _RetroDesktopRulerPlate extends CustomPainter {
  _RetroDesktopRulerPlate(this.ink);

  final _RetroDesktopDataInk ink;

  @override
  void paint(Canvas canvas, Size size) =>
      ink.paintPlot(canvas, Offset.zero & size);

  @override
  bool shouldRepaint(_RetroDesktopRulerPlate old) => old.ink != ink;
}

class _RetroDesktopRulerIndicator extends CustomPainter {
  _RetroDesktopRulerIndicator(
    this.ink, {
    required this.error,
    required this.focused,
  });

  final _RetroDesktopDataInk ink;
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
  bool shouldRepaint(_RetroDesktopRulerIndicator old) =>
      old.ink != ink || old.error != error || old.focused != focused;
}

// The scale fading out toward its ends.
class _RetroDesktopRulerFade extends StatelessWidget {
  const _RetroDesktopRulerFade({required this.child});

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

/// A value picked round the gauge's paper dial, as [RetroDesktopGauge] reads
/// one: the needle to the value with a platinum grip at its tip (its bevel
/// turned in while held) and the value under the hub.
///
/// The dial is ui_core's [RawDialPicker]: a press or a drag anywhere on it
/// points the value at the pointer's angle (past the arc's ends, the nearer
/// end), snapped to [step]. It is one Tab stop: the arrows move a step,
/// Page Up and Page Down [pageStep] (a tenth of the scale when null), Home
/// and End the ends. A screen reader hears a slider: [semanticLabel] (else
/// [label]) and the value as [valueFormat] writes it. The arc runs from the
/// reading start, the other way round right to left.
///
/// ```dart
/// RetroDesktopDialPicker(
///   value: celsius,
///   min: 10,
///   max: 30,
///   step: 0.5,
///   label: 'Thermostat',
///   valueFormat: const RawChartValueFormat(suffix: ' °C', fractionDigits: 1),
///   onChanged: (next) => setState(() => celsius = next),
/// )
/// ```
class RetroDesktopDialPicker extends StatelessWidget {
  /// A dial picking [value] from [min] to [max] in steps of [step].
  const RetroDesktopDialPicker({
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

  /// The dial's width and height.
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
    final ink = _RetroDesktopDataInk.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final words = RawWidgetsLocalizations.of(context);
    final format = valueFormat;
    final label = this.label;
    final ends = format == null
        ? (words.formatDecimal(min), words.formatDecimal(max))
        : (format.format(min, words), format.format(max, words));
    // The dial keeps its own square: a stretching parent places it at its
    // start.
    return retroDesktopOwnSize(
      width: size,
      height: size,
      child: RawDialPicker(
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
        builder: (context, dial) {
          // The look's gauge draws the dial's track and its reading.
          final gauge = RawGaugeDetails(
            value: dial.value,
            min: dial.min,
            max: dial.max,
            low: dial.min,
            high: dial.max,
            optimum: dial.min,
            startAngle: dial.startAngle,
            sweepAngle: dial.sweepAngle,
            ticks: dial.ticks,
            valueLabel: dial.label,
          );
          final error = dial.states.contains(WidgetState.error);
          return Opacity(
            opacity: dial.states.contains(WidgetState.disabled)
                ? ink.offOpacity
                : 1,
            child: SizedBox.square(
              dimension: size,
              child: ink.focusFrame(
                context,
                focused: dial.states.contains(WidgetState.focused),
                // The well stands inside the dial's own square.
                frame: (Offset.zero & Size.square(size)).deflate(
                  _RetroDesktopDataInk._margin,
                ),
                child: CustomPaint(
                  painter: _RetroDesktopDialPainter(
                    gauge,
                    dial.states,
                    ink,
                    scaler,
                    ends,
                  ),
                  child: Padding(
                    padding: ink.gaugeInner(size),
                    child: _RetroDesktopArcWords(
                      reading: dial.label,
                      readingStyle: error
                          ? ink.rulerReading(error: true)
                          : ink.readingOf(gauge),
                      label: label,
                      labelStyle: ink.caption,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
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

class _RetroDesktopDialPainter extends CustomPainter {
  _RetroDesktopDialPainter(
    this.gauge,
    this.states,
    this.ink,
    this.scaler,
    this.ends,
  );

  final RawGaugeDetails gauge;
  final Set<WidgetState> states;
  final _RetroDesktopDataInk ink;
  final TextScaler scaler;

  /// The scale's least and greatest values, written.
  final (String, String) ends;

  @override
  void paint(Canvas canvas, Size size) {
    ink.paintGauge(canvas, size, gauge);
    final centre = size.center(Offset.zero);
    final radius = ink.gaugeRadius(size);
    // The ends keep off the plate's edge.
    const rim = 4.0;
    // Both at one size: large text that would run the two into each other is
    // drawn as large as fits, each in its half of the box.
    final texts = [
      for (final written in [ends.$1, ends.$2])
        TextPainter(
          text: TextSpan(text: written, style: ink.figure),
          textDirection: TextDirection.ltr,
          textScaler: scaler,
          maxLines: 1,
        )..layout(),
    ];
    final half = (size.width - ink.gap) / 2 - rim;
    final widest = math.max(texts[0].width, texts[1].width);
    if (widest > half) {
      final own = ink.figure.fontSize ?? 14;
      final fit = TextScaler.linear(scaler.scale(own) / own * half / widest);
      for (final text in texts) {
        text
          ..textScaler = fit
          ..layout();
      }
    }
    for (final (value, text) in [
      (gauge.min, texts[0]),
      (gauge.max, texts[1]),
    ]) {
      final end =
          centre + RawGaugeDetails.offsetOf(gauge.angleOf(value), radius);
      final at = Offset(
        clampDouble(
          end.dx - text.width / 2,
          rim,
          math.max(rim, size.width - text.width - rim),
        ),
        math.min(end.dy + ink.gap, size.height - text.height - rim),
      );
      text
        ..paint(canvas, at)
        ..dispose();
    }
    ink.paintKnob(canvas, centre, radius, gauge.valueAngle, states);
  }

  @override
  bool shouldRepaint(_RetroDesktopDialPainter old) =>
      old.gauge != gauge ||
      !setEquals(old.states, states) ||
      old.ink != ink ||
      old.scaler != scaler ||
      old.ends != ends;
}
