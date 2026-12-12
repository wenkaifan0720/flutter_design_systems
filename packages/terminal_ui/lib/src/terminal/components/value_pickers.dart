part of 'data_views.dart';

/// A value picked on a ruler set on the grid: a 1 px rule a cell, a whole
/// line tall where a number stands every [majorEvery] steps, the value over
/// the scale and the block cursor over the middle.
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
/// TermRulerPicker(
///   value: weight,
///   min: 30,
///   max: 200,
///   label: 'Weight',
///   valueFormat: const RawChartValueFormat(suffix: ' kg'),
///   onChanged: (next) => setState(() => weight = next),
/// )
/// ```
class TermRulerPicker extends StatelessWidget {
  /// A ruler picking [value] from [min] to [max] in steps of [step].
  const TermRulerPicker({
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
    final ink = _TermDataInk.of(context);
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
        _TermRulerTick._sizeOf(context, text, style);
    final caption = sizeOf(ends.join(' '), ink.caption).height;
    // A number at every so many long ticks, so the widest keeps clear of the
    // next.
    final widest = ends
        .map((number) => sizeOf(number, ink.caption).width)
        .reduce(math.max);
    final every =
        ((widest + _TermRulerTick._gap) / (ink.tickSpacing * majorEvery))
            .ceil();

    // The scale: the long ticks, their numbers under them and room round them.
    final scaleHeight = ink.tickLength(major: true) + caption + ink.gap;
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
          tickBuilder: (context, tick) => _TermRulerTick(
            tick: tick,
            ink: ink,
            number: numbers.format(tick.value, words),
            height: ink.tickLength(major: true) + caption,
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
                            painter: _TermRulerPlate(ink),
                            foregroundPainter: _TermRulerIndicator(
                              ink,
                              error: error,
                              focused: ruler.states.contains(
                                WidgetState.focused,
                              ),
                            ),
                            child: ink.rulerFade
                                ? _TermRulerFade(child: scale)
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
class _TermRulerTick extends StatelessWidget {
  const _TermRulerTick({
    required this.tick,
    required this.ink,
    required this.number,
    required this.numbered,
    required this.height,
    required this.room,
  });

  final RawRulerTickDetails tick;
  final _TermDataInk ink;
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
          painter: _TermTickPainter(
            ink,
            major: tick.isMajor,
            distance: tick.distance,
          ),
        ),
        if (numbered && _fits(context))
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
    ),
  );
}

class _TermTickPainter extends CustomPainter {
  _TermTickPainter(this.ink, {required this.major, required this.distance});

  final _TermDataInk ink;
  final bool major;
  final double distance;

  @override
  void paint(Canvas canvas, Size size) =>
      ink.paintTick(canvas, size, major: major, distance: distance);

  @override
  bool shouldRepaint(_TermTickPainter old) =>
      old.ink != ink || old.major != major || old.distance != distance;
}

class _TermRulerPlate extends CustomPainter {
  _TermRulerPlate(this.ink);

  final _TermDataInk ink;

  @override
  void paint(Canvas canvas, Size size) =>
      ink.paintPlot(canvas, Offset.zero & size);

  @override
  bool shouldRepaint(_TermRulerPlate old) => old.ink != ink;
}

class _TermRulerIndicator extends CustomPainter {
  _TermRulerIndicator(this.ink, {required this.error, required this.focused});

  final _TermDataInk ink;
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
  bool shouldRepaint(_TermRulerIndicator old) =>
      old.ink != ink || old.error != error || old.focused != focused;
}

// The scale fading out toward its ends.
class _TermRulerFade extends StatelessWidget {
  const _TermRulerFade({required this.child});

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

/// A value picked on a dial drawn in the screen's cells: a ring of braille
/// dots round three quarters of a turn, dim on the track and lit from the
/// least value to the picked one, the picked cell in inverse video, and the reading in brackets
/// in the middle (`[21.5 °C]`) with [label] under it. The scale's ends stand
/// under the ring's ends. While the keyboard's focus is on it the reading
/// stands in inverse video, as a terminal selection does.
///
/// The dial is ui_core's [RawDialPicker]: a press or a drag anywhere on it
/// points the value at the pointer's angle (past the ring's ends, the nearer
/// end), snapped to [step]. It is one Tab stop: the arrows move a step,
/// Page Up and Page Down [pageStep] (a tenth of the scale when null), Home
/// and End the ends. A screen reader hears a slider: [semanticLabel] (else
/// [label]) and the value as [valueFormat] writes it. Inside a field in error
/// it takes the error ink. The ring runs from the reading start, the other
/// way round right to left.
///
/// ```dart
/// TermDialPicker(
///   value: celsius,
///   min: 10,
///   max: 30,
///   step: 0.5,
///   label: 'Thermostat',
///   valueFormat: const RawChartValueFormat(suffix: ' °C', fractionDigits: 1),
///   onChanged: (next) => setState(() => celsius = next),
/// )
/// ```
class TermDialPicker extends StatelessWidget {
  /// A dial picking [value] from [min] to [max] in steps of [step].
  const TermDialPicker({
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
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final scaler = MediaQuery.textScalerOf(context);
    final words = RawWidgetsLocalizations.of(context);
    final format = valueFormat;
    final label = this.label;
    final ends = format == null
        ? (words.formatDecimal(min), words.formatDecimal(max))
        : (format.format(min, words), format.format(max, words));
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
      builder: (context, dial) {
        final error = dial.states.contains(WidgetState.error);
        final focused = dial.states.contains(WidgetState.focused);
        final ink = error ? theme.danger : theme.accent;
        return Opacity(
          opacity: dial.states.contains(WidgetState.disabled) ? 0.5 : 1,
          child: _TermDialSquare(
            side: scaler.scale(size),
            child: CustomPaint(
              painter: _TermDialPainter(
                dial: dial,
                theme: theme,
                grid: grid,
                scaler: scaler,
                ends: ends,
                ink: ink,
              ),
              // The words stand inside the ring: a line of cells and the ring's two
              // dots in from the box, and clear of its curve.
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: grid.lineHeight * 1.75,
                  vertical: grid.lineHeight * 1.5,
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // The reading in brackets; in inverse video while the
                      // keyboard's focus is on the dial.
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: ColoredBox(
                            color: focused ? ink : const Color(0x00000000),
                            child: Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: '[',
                                    style: focused
                                        ? theme.textStyle.copyWith(
                                            color: theme.background,
                                          )
                                        : theme.dimStyle,
                                  ),
                                  TextSpan(
                                    text: dial.label,
                                    style: theme.boldStyle.copyWith(
                                      color: focused ? theme.background : ink,
                                    ),
                                  ),
                                  TextSpan(
                                    text: ']',
                                    style: focused
                                        ? theme.textStyle.copyWith(
                                            color: theme.background,
                                          )
                                        : theme.dimStyle,
                                  ),
                                ],
                              ),
                              maxLines: 1,
                            ),
                          ),
                        ),
                      ),
                      // The label keeps the reader's size: a long one ends in an
                      // ellipsis. A second line would reach the ring's curve.
                      if (label != null)
                        Text(
                          label,
                          style: theme.dimStyle,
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

// The dial's ring in braille: every braille dot of the box's cells (two
// across, four down a cell) that lies on a band two dots deep round the
// scale, dim on the track and in the ink up to the value; the value's cell
// in inverse video, its dots punched out of the block. The scale's ends are
// written under the ring's ends.
class _TermDialPainter extends CustomPainter {
  _TermDialPainter({
    required this.dial,
    required this.theme,
    required this.grid,
    required this.scaler,
    required this.ends,
    required this.ink,
  });

  final RawDialDetails dial;
  final TermThemeData theme;
  final TermGrid grid;
  final TextScaler scaler;
  final (String, String) ends;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = Size(grid.cellWidth, grid.lineHeight);
    final cols = (size.width / cell.width).floor();
    final rows = (size.height / cell.height).floor();
    if (cols < 3 || rows < 3) return;
    final origin = Offset(
      ((size.width - cols * cell.width) / 2).roundToDouble(),
      ((size.height - rows * cell.height) / 2).roundToDouble(),
    );
    final centre = size.center(Offset.zero);
    final pitch = Size(cell.width / 2, cell.height / 4);
    final deep = 2 * math.max(pitch.width, pitch.height);
    // The ring stands a line inside the box, room under its ends for their
    // words.
    final radius = size.shortestSide / 2 - cell.height;
    if (radius <= deep) return;
    final sweep = dial.sweepAngle;
    final span = dial.max - dial.min;
    final reading = span <= 0 ? 0.0 : (dial.value - dial.min) / span;
    // How far round the scale [p] stands, 0 at the least value; null off it.
    double? along(Offset p) {
      final d = p - centre;
      var turn = (math.atan2(d.dy, d.dx) - dial.startAngle) % (2 * math.pi);
      if (sweep < 0) turn = turn == 0 ? 0 : turn - 2 * math.pi;
      final t = turn / sweep;
      return t < 0 || t > 1 ? null : t;
    }

    // The value's cell: the one under the band's middle at the reading.
    final at =
        centre +
        RawGaugeDetails.offsetOf(
          dial.startAngle + sweep * reading,
          radius - deep / 2,
        ) -
        origin;
    final picked =
        origin +
            Offset(
              (at.dx / cell.width).floorToDouble() * cell.width,
              (at.dy / cell.height).floorToDouble() * cell.height,
            ) &
        cell;
    canvas.drawRect(picked, Paint()..color = ink);
    final dot = math.min(pitch.width, pitch.height) * .3;
    final track = Paint()..color = theme.rule;
    final lit = Paint()..color = ink;
    final punched = Paint()..color = theme.background;
    for (var r = 0; r < rows * 4; r++) {
      for (var c = 0; c < cols * 2; c++) {
        final p =
            origin + Offset((c + .5) * pitch.width, (r + .5) * pitch.height);
        final off = (p - centre).distance - radius;
        if (off > 0 || off < -deep) continue;
        final t = along(p);
        if (t == null) continue;
        final paint = picked.contains(p)
            ? punched
            : t <= reading
            ? lit
            : track;
        canvas.drawCircle(p, dot, paint);
      }
    }
    // The scale's ends under the ring's ends.
    for (final (t, written) in [(0.0, ends.$1), (1.0, ends.$2)]) {
      final end =
          centre +
          RawGaugeDetails.offsetOf(dial.startAngle + sweep * t, radius);
      final text = TextPainter(
        text: TextSpan(text: written, style: theme.dimStyle),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      text.paint(
        canvas,
        Offset(
          clampDouble(
            end.dx - text.width / 2,
            0,
            math.max(0.0, size.width - text.width),
          ),
          math.min(end.dy + pitch.height, size.height - text.height),
        ),
      );
      text.dispose();
    }
  }

  @override
  bool shouldRepaint(_TermDialPainter old) =>
      old.dial != dial ||
      old.theme != theme ||
      old.grid != grid ||
      old.scaler != scaler ||
      old.ends != ends ||
      old.ink != ink;
}

// A square [side] across, smaller in a narrower box, at the start of a wider
// one.
class _TermDialSquare extends StatelessWidget {
  const _TermDialSquare({required this.side, required this.child});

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
