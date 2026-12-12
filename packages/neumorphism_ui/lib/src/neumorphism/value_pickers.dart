part of 'data_views.dart';

/// A value picked on a ruler in a sunk well: creased ticks, a numbered one
/// every [majorEvery] steps, the value written over the scale and a raised
/// pill in the pigment standing over the middle.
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
/// NeumorphicRulerPicker(
///   value: weight,
///   min: 30,
///   max: 200,
///   label: 'Weight',
///   valueFormat: const RawChartValueFormat(suffix: ' kg'),
///   onChanged: (next) => setState(() => weight = next),
/// )
/// ```
class NeumorphicRulerPicker extends StatelessWidget {
  /// A ruler picking [value] from [min] to [max] in steps of [step].
  const NeumorphicRulerPicker({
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
    final ink = _NeumorphicDataInk.of(context);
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
        _NeumorphicRulerTick._sizeOf(context, text, style);
    final caption = sizeOf(ends.join(' '), ink.caption).height;
    // A number at every so many long ticks, so the widest keeps clear of the
    // next.
    final widest = ends
        .map((number) => sizeOf(number, ink.caption).width)
        .reduce(math.max);
    final every =
        ((widest + _NeumorphicRulerTick._gap) / (ink.tickSpacing * majorEvery))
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
          tickBuilder: (context, tick) => _NeumorphicRulerTick(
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
                            painter: _NeumorphicRulerPlate(ink),
                            foregroundPainter: _NeumorphicRulerIndicator(
                              ink,
                              error: error,
                              focused: ruler.states.contains(
                                WidgetState.focused,
                              ),
                            ),
                            child: ink.rulerFade
                                ? _NeumorphicRulerFade(child: scale)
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
class _NeumorphicRulerTick extends StatelessWidget {
  const _NeumorphicRulerTick({
    required this.tick,
    required this.ink,
    required this.number,
    required this.numbered,
    required this.height,
    required this.room,
  });

  final RawRulerTickDetails tick;
  final _NeumorphicDataInk ink;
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
        neumorphicOwnSize(
          width: ink.tickSpacing,
          height: ink.tickLength(major: tick.isMajor),
          child: CustomPaint(
            painter: _NeumorphicTickPainter(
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

class _NeumorphicTickPainter extends CustomPainter {
  _NeumorphicTickPainter(
    this.ink, {
    required this.major,
    required this.distance,
  });

  final _NeumorphicDataInk ink;
  final bool major;
  final double distance;

  @override
  void paint(Canvas canvas, Size size) =>
      ink.paintTick(canvas, size, major: major, distance: distance);

  @override
  bool shouldRepaint(_NeumorphicTickPainter old) =>
      old.ink != ink || old.major != major || old.distance != distance;
}

class _NeumorphicRulerPlate extends CustomPainter {
  _NeumorphicRulerPlate(this.ink);

  final _NeumorphicDataInk ink;

  @override
  void paint(Canvas canvas, Size size) =>
      ink.paintPlot(canvas, Offset.zero & size);

  @override
  bool shouldRepaint(_NeumorphicRulerPlate old) => old.ink != ink;
}

class _NeumorphicRulerIndicator extends CustomPainter {
  _NeumorphicRulerIndicator(
    this.ink, {
    required this.error,
    required this.focused,
  });

  final _NeumorphicDataInk ink;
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
  bool shouldRepaint(_NeumorphicRulerIndicator old) =>
      old.ink != ink || old.error != error || old.focused != focused;
}

// The scale fading out toward its ends.
class _NeumorphicRulerFade extends StatelessWidget {
  const _NeumorphicRulerFade({required this.child});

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
