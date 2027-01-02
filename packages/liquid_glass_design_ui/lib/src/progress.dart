import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawButton,
        RawCapCenter,
        RawChartFormat,
        RawLoop,
        RawMeter,
        RawMeterPart,
        RawPartWords,
        RawValueSemantics,
        RawWidgetsLocalizations;

import 'built_in_words.dart';
import 'faint.dart';
import 'glass.dart';
import 'hover.dart';
import 'parts_meter.dart';
import 'press_reach.dart';
import 'ring.dart';
import 'run.dart';
import 'sizes.dart';
import 'tones.dart';
import 'window_active.dart' show calmAt, calmProgress;

// Apple's secondary words: #3C3C43 and, in the dark, #EBEBF5 at 60 %; 80 % and 70 % with more contrast ('Loading' and '60 %': 133, 141,
// 96 and 164 on the page).
const _second = Tones(
  Color(0x993C3C43),
  Color(0x99EBEBF5),
  Color(0xCC3C3C43),
  Color(0xB3EBEBF5),
);

// A thin bar's track: #787880 at 20 % and, in the dark, 36 %; 29 % and 44 % with more contrast (218, 43, 207 and 52 on the page).
const _thin = Tones(
  Color(0x33787880),
  Color(0x5C787880),
  Color(0x4A787880),
  Color(0x70787880),
);

// A gauge's thick bar: #767680 at 12 % and, in the dark, 24 %; 20 % and 32 % with more contrast (227, 28, 217 and 38).
const _thick = Tones(
  Color(0x1F767680),
  Color(0x3D767680),
  Color(0x33767680),
  Color(0x52767680),
);

// A ring's track: the words' colour at 35 %, also with more contrast (157 on the page, 89 on black).
const _ringTrack = Tones(
  Color(0x59000000),
  Color(0x59FFFFFF),
  Color(0x59000000),
  Color(0x59FFFFFF),
);

// What stands for words and pictures while they are coming: the words' colour at 16 %, also with more contrast (203 on 243, 41 on
// black).
const _block = Tones(
  Color(0x29000000),
  Color(0x29FFFFFF),
  Color(0x29000000),
  Color(0x29FFFFFF),
);

// A spinner's spoke: #3C3C43 and, in the dark, #EBEBF5, at 51 % where it leads and 16.5 % four steps behind; with more contrast 68 % and
// 21 %, 59 % and 19 % in the dark (the eight spokes of the large spinner).
const _lead = Tones(
  Color(0x823C3C43),
  Color(0x82EBEBF5),
  Color(0xAD3C3C43),
  Color(0x96EBEBF5),
);
const _rest = Tones(
  Color(0x2A3C3C43),
  Color(0x29EBEBF5),
  Color(0x363C3C43),
  Color(0x31EBEBF5),
);

// The fill: the system's blue as Apple's bars have it (0088FF, 0091FF, 1E6EF4 and 5CB8FF), or the page's own accent.
// Apple's line of words of [size] points: 1.12 times it and 3.1 points more (22 at 17), its baseline 78 % of the way down (labels, bars and
// values put round their middles where Apple's are).
double _line(double size) => 1.12 * size + 3.1;

Widget _onLine(double size, Widget child, AlignmentGeometry align) =>
    ConstrainedBox(
      constraints: BoxConstraints(minHeight: _line(size)),
      child: Baseline(
        baseline: .782 * _line(size),
        baselineType: TextBaseline.alphabetic,
        child: Align(alignment: align, child: child),
      ),
    );

Widget _words(Widget child, double size, Color color) => DefaultTextStyle.merge(
  style: TextStyle(fontSize: size, color: color, fontWeight: FontWeight.w400),
  child: child,
);

String _percent(BuildContext context, double share) =>
    RawWidgetsLocalizations.of(context).formatPercent(share);

/// A bar that fills as a task goes on, as iOS shows a ProgressView.
///
/// ```dart
/// GlassProgressBar(value: .6, label: const Text('Downloading'), valueLabel: const Text('60 %'))
/// ```
///
/// It is the page's blue on the system's grey, 4 points high, and fills from the side the words start on. A new [value] comes at a steady
/// pace, the whole bar in a second, as Apple's does also with Reduce Motion; where nothing may move it is there at once. Apple's looks the
/// same where it can't be used, so this has no such state. The [label] stands above it, the [valueLabel] below in the secondary grey.
class GlassProgressBar extends StatefulWidget {
  /// Creates it.
  const GlassProgressBar({
    super.key,
    required this.value,
    this.label,
    this.valueLabel,
    this.semanticLabel,
    this.brightness,
  }) : assert(value >= 0 && value <= 1);

  /// How much is done, from 0 to 1.
  final double value;

  /// What is going on, above the bar.
  final Widget? label;

  /// How far it is, below the bar, smaller and grey.
  final Widget? valueLabel;

  /// What a screen reader says for it, before the [label]. Without a [valueLabel] it also says the share done.
  final String? semanticLabel;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  State<GlassProgressBar> createState() => _GlassProgressBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

class _GlassProgressBarState extends State<GlassProgressBar>
    with SingleTickerProviderStateMixin {
  late final _shown = AnimationController(vsync: this, value: widget.value);

  @override
  void didUpdateWidget(GlassProgressBar old) {
    super.didUpdateWidget(old);
    if (widget.value == old.value) return;
    if (Moves.of(context) == Moves.none) {
      _shown.value = widget.value;
      return;
    }
    // Apple's bar goes to a new value at 6.7 points a frame on 408, the whole of it in a second, also with Reduce Motion.
    final seconds = (widget.value - _shown.value).abs();
    _shown.animateTo(
      widget.value,
      duration: Duration(microseconds: (seconds * 1e6).round()),
      curve: Curves.linear,
    );
  }

  @override
  void dispose() {
    _shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context), sizes = Sizes.of(context);
    return TonesChange(
      brightness: widget.brightness,
      builder: (context, dark, strong) => RawValueSemantics(
        container: true,
        label: widget.semanticLabel,
        value: widget.valueLabel == null
            ? _percent(context, widget.value)
            : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Apple's: the label's baseline 8 points above the bar at text of 17, 17 at 53; the value's 15.7 below it.
            if (widget.label case final label?) ...[
              _onLine(
                scaler.scale(sizes.body),
                _words(label, sizes.body, pageInk(context).at(dark, strong)),
                AlignmentDirectional.centerStart,
              ),
              const SizedBox(height: 2.6),
            ],
            SizedBox(
              height: 4,
              // It moves every frame while a new value comes: in a layer of its own, so glass painted after it needs no new capture.
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _BarPainter(
                    _shown,
                    _thin.at(dark, strong),
                    calmAt(context)
                        ? calmProgress
                        : controlTone(context, dark, strong),
                    Directionality.of(context),
                  ),
                ),
              ),
            ),
            if (widget.valueLabel case final value?) ...[
              const SizedBox(height: 1.9),
              _onLine(
                scaler.scale(sizes.note),
                _words(value, sizes.note, _second.at(dark, strong)),
                AlignmentDirectional.centerStart,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// A capsule track and, from the side the words start on, a capsule fill of the share shown (the fill ends at the share of the width,
// rounded). How much of the line after step [line] the accent covers, read from the step progress as it runs.
class _Along extends Animation<double> with AnimationWithParentMixin<double> {
  _Along(this.parent, this.at, this.line);

  @override
  final Animation<double> parent;
  final double Function() at;
  final int line;

  @override
  double get value => (at() - line).clamp(0.0, 1.0);
}

class _BarPainter extends CustomPainter {
  _BarPainter(this.shown, this.track, this.fill, this.way, {this.round = true})
    : super(repaint: shown);

  final Animation<double> shown;
  final Color track, fill;
  final TextDirection way;

  // Capsule ends, or square ones for a line between two steps.
  final bool round;

  @override
  void paint(Canvas canvas, Size size) {
    final ends = round ? Radius.circular(size.height / 2) : Radius.zero,
        wide = size.width * shown.value.clamp(0.0, 1.0);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, ends),
      Paint()..color = track,
    );
    if (wide <= 0) return;
    final left = way == TextDirection.rtl ? size.width - wide : 0.0;
    canvas.drawRRect(
      RRect.fromLTRBR(left, 0, left + wide, size.height, ends),
      Paint()..color = fill,
    );
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.shown != shown ||
      old.track != track ||
      old.fill != fill ||
      old.way != way ||
      old.round != round;
}

/// How big a [GlassSpinner] is.
enum GlassSpinnerSize {
  /// 14 points across at the usual text size.
  small,

  /// 20 points across.
  regular,

  /// 35 points across; Apple's extra large is no larger.
  large,
}

// Across, at text of 17, 23, 28, 40 and 53 points: Apple's spinners grow with the text.
const _texts = [17.0, 23.0, 28.0, 40.0, 53.0];
const _across = {
  GlassSpinnerSize.small: [14.0, 18.33, 21.67, 30.67, 39.33],
  GlassSpinnerSize.regular: [20.0, 26.33, 31.0, 43.67, 56.33],
  GlassSpinnerSize.large: [34.67, 48.67, 57.33, 80.67, 104.33],
};

double _acrossAt(GlassSpinnerSize size, double text) {
  final across = _across[size]!;
  if (text <= _texts.first) return across.first * text / _texts.first;
  for (var i = 1; i < _texts.length; i++) {
    if (text <= _texts[i]) {
      return across[i - 1] +
          (across[i] - across[i - 1]) *
              (text - _texts[i - 1]) /
              (_texts[i] - _texts[i - 1]);
    }
  }
  return across.last * text / _texts.last;
}

/// Eight spokes going round while something is on its way, as iOS shows a ProgressView without a value.
///
/// ```dart
/// GlassSpinner(label: const Text('Loading'))
/// ```
///
/// As Apple's, the darkest spoke goes round clockwise, a spoke every tenth of a second, and each fades back over the next four, in steps of a
/// twentieth: it paints 20 times a second, in a layer of its own. Out of sight it stands still, and it comes back turned as far as it would
/// have by then. It keeps going with Reduce Motion, and looks the same where it can't be used, as Apple's does. It grows with the text, and a
/// [label] stands under it in the secondary grey.
class GlassSpinner extends StatefulWidget {
  /// Creates it.
  const GlassSpinner({
    super.key,
    this.size = GlassSpinnerSize.regular,
    this.label,
    this.semanticLabel,
    this.brightness,
  });

  /// How big it is.
  final GlassSpinnerSize size;

  /// What is coming, under it.
  final Widget? label;

  /// What a screen reader says for it; "In progress", in the app's language, without it or a [label].
  final String? semanticLabel;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// When set, every spinner shows this step of its turn and stays still: for pictures that must match. A turn has 16 steps.
  @internal
  static int? debugStep;

  @override
  State<GlassSpinner> createState() => _GlassSpinnerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty('size', size, defaultValue: GlassSpinnerSize.regular))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

class _GlassSpinnerState extends State<GlassSpinner>
    with SingleTickerProviderStateMixin {
  // Apple's spinner changes 20 times a second (each tone holds 3 frames of 60), the darkest spoke moving on every other time. Out of sight it
  // stands still, and it comes back turned as far as it would have by then.
  late final _turn = RawLoop(
    vsync: this,
    time: const Duration(milliseconds: 800),
    steps: 16,
  );

  @override
  void initState() {
    super.initState();
    if (GlassSpinner.debugStep == null) _turn.start();
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The spinner stays as large as a phone's; its words are a Mac's there.
    final sizes = Sizes.of(context),
        scaler = MediaQuery.textScalerOf(context),
        text = scaler.scale(sizes.body),
        across = _acrossAt(widget.size, scaler.scale(17));
    return TonesChange(
      brightness: widget.brightness,
      builder: (context, dark, strong) {
        Widget spinner = SizedBox.square(
          dimension: across,
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _SpokesPainter(
                _turn,
                widget.size,
                _lead.at(dark, strong),
                _rest.at(dark, strong),
              ),
            ),
          ),
        );
        if (widget.label case final label?) {
          // Apple's: the label's baseline 22.7 points under a spinner of 20, 31 under one of 26.3 at text of 23 ('Loading').
          spinner = Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              spinner,
              SizedBox(height: 5.36 + .51 * (text - 17)),
              _onLine(
                text,
                _words(label, sizes.body, _second.at(dark, strong)),
                AlignmentDirectional.center,
              ),
            ],
          );
        }
        return Semantics(
          label:
              widget.semanticLabel ??
              (widget.label == null
                  ? BuiltInWords.of(context).inProgress
                  : null),
          child: spinner,
        );
      },
    );
  }
}

class _SpokesPainter extends CustomPainter {
  _SpokesPainter(this.turn, this.size, this.lead, this.rest)
    : super(repaint: turn);

  final RawLoop turn;
  final GlassSpinnerSize size;
  final Color lead, rest;

  @override
  void paint(Canvas canvas, Size box) {
    // Where a spoke starts and how wide it is, in parts of the half width: 3.13 and 2 of 7, 3.33 and 2.67 of 10, 5.83 and 5 of 17.3.
    final (from, wide) = switch (size) {
      GlassSpinnerSize.small => (.447, .286),
      GlassSpinnerSize.regular => (.333, .267),
      GlassSpinnerSize.large => (.336, .288),
    };
    final half = box.shortestSide / 2,
        middle = box.center(Offset.zero),
        width = wide * half;
    final near = from * half + width / 2,
        far = half - width / 2,
        now = GlassSpinner.debugStep ?? turn.step,
        lead = (now ~/ 2) % 8;
    final pen = Paint()
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    for (var k = 0; k < 8; k++) {
      final age = ((lead - k) % 8) * 2 + now % 2,
          turn = -math.pi / 2 + k * math.pi / 4,
          way = Offset(math.cos(turn), math.sin(turn));
      pen.color = Color.lerp(this.lead, rest, math.min(1, age / 8))!;
      canvas.drawLine(middle + way * near, middle + way * far, pen);
    }
  }

  @override
  bool shouldRepaint(_SpokesPainter old) =>
      old.turn != turn ||
      old.size != size ||
      old.lead != lead ||
      old.rest != rest;
}

/// How a [GlassGauge] shows its value: Apple's gauge styles.
enum GlassGaugeStyle {
  /// A bar 16 points high that fills with the page's blue: the label above, the value below, the least and most values beside it.
  linearCapacity,

  /// A bar 8 points high in the words' colour with a dot at the value, the label not shown.
  accessoryLinear,

  /// A bar 4 points high that fills with the page's blue, the label above it at the start.
  accessoryLinearCapacity,

  /// A ring 58 points across, open at the foot, with a dot at the value: the value inside, the label under it.
  accessoryCircular,

  /// A closed ring 58 points across that fills round from the top, the value inside.
  accessoryCircularCapacity,
}

/// A value in its range, as iOS shows a Gauge.
///
/// ```dart
/// GlassGauge(value: 40, max: 100, label: const Text('Battery'), valueLabel: const Text('40 %'), minLabel: const Text('0'), maxLabel: const Text('100'))
/// ```
///
/// A new [value] comes with SwiftUI's own spring, without a bounce, in about half a second; where nothing may move it is there at once.
/// Apple's looks the same where it can't be used, so this has no such state. The bars fill from the side the words start on, the rings
/// mirror; the rings keep their size at every text size, as Apple's do.
class GlassGauge extends StatefulWidget {
  /// Creates it.
  const GlassGauge({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 1,
    this.label,
    this.valueLabel,
    this.minLabel,
    this.maxLabel,
    this.style = GlassGaugeStyle.linearCapacity,
    this.semanticLabel,
    this.brightness,
  }) : assert(min < max);

  /// The value, from [min] to [max].
  final double value;

  /// The least value.
  final double min;

  /// The most value.
  final double max;

  /// What it measures.
  final Widget? label;

  /// The value in words.
  final Widget? valueLabel;

  /// The least value in words, at the start of the bar of [GlassGaugeStyle.linearCapacity].
  final Widget? minLabel;

  /// The most value in words, at its end.
  final Widget? maxLabel;

  /// How it shows the value.
  final GlassGaugeStyle style;

  /// What a screen reader says for it, before the [label]. Without a [valueLabel] it also says the share.
  final String? semanticLabel;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  State<GlassGauge> createState() => _GlassGaugeState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: 0.0))
      ..add(DoubleProperty('max', max, defaultValue: 1.0))
      ..add(
        EnumProperty(
          'style',
          style,
          defaultValue: GlassGaugeStyle.linearCapacity,
        ),
      );
  }
}

// SwiftUI's own spring, as a gauge's new value comes: no bounce, half a second (.36 of the way at .1 s, .73 at .2, .89 at .3).
final _spring = SpringDescription(
  mass: 1,
  stiffness: math.pow(2 * math.pi / .5, 2).toDouble(),
  damping: 4 * math.pi / .5,
);

class _GlassGaugeState extends State<GlassGauge>
    with SingleTickerProviderStateMixin {
  late final _shown = AnimationController.unbounded(
    vsync: this,
    value: _share(widget),
  );

  double _share(GlassGauge gauge) =>
      ((gauge.value - gauge.min) / (gauge.max - gauge.min)).clamp(0.0, 1.0);

  @override
  void didUpdateWidget(GlassGauge old) {
    super.didUpdateWidget(old);
    final to = _share(widget);
    if (to == _share(old)) return;
    if (Moves.of(context) == Moves.none) {
      _shown.value = to;
    } else {
      _shown.animateWith(
        SpringSimulation(_spring, _shown.value, to, _shown.velocity),
      );
    }
  }

  @override
  void dispose() {
    _shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sizes = Sizes.of(context),
        text = MediaQuery.textScalerOf(context).scale(sizes.body),
        way = Directionality.of(context);
    return TonesChange(
      brightness: widget.brightness,
      builder: (context, dark, strong) {
        final ink = pageInk(context).at(dark, strong),
            thick = 16 + .8 * (text - 17);
        Widget words(Widget child, AlignmentGeometry align) =>
            _onLine(text, _words(child, sizes.body, ink), align);
        final body = switch (widget.style) {
          // Apple's: the label's baseline 14 points above the bar's row, the value's 22 below it; the least and most values 8 points from the
          // bar, which grows with the text: 16 points high at 17, 24.7 at 28, 29 at 33, 45 at 53. The space round it grows faster: the
          // label's baseline 16.7, 28.3 and 33.3 points above the bar at 17, 28 and 33, the value's 25.3, 42 and about 48 below it.
          GlassGaugeStyle.linearCapacity => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.label case final label?) ...[
                words(label, AlignmentDirectional.center),
                SizedBox(height: 8.56 + .703 * (text - 17)),
              ],
              SizedBox(
                height: widget.minLabel == null && widget.maxLabel == null
                    ? thick
                    : math.max(thick, _line(text)),
                child: Row(
                  children: [
                    if (widget.minLabel case final least?) ...[
                      ExcludeSemantics(
                        child: words(least, AlignmentDirectional.center),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: Center(
                        child: SizedBox(
                          height: thick,
                          child: RepaintBoundary(
                            child: CustomPaint(
                              size: Size.infinite,
                              painter: _BarPainter(
                                _shown,
                                _thick.at(dark, strong),
                                controlTone(context, dark, strong),
                                way,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (widget.maxLabel case final most?) ...[
                      const SizedBox(width: 8),
                      ExcludeSemantics(
                        child: words(most, AlignmentDirectional.center),
                      ),
                    ],
                  ],
                ),
              ),
              if (widget.valueLabel case final value?) ...[
                SizedBox(height: 5.7 + .34 * (text - 17)),
                words(value, AlignmentDirectional.center),
              ],
            ],
          ),
          // Apple's grows with the text too: 8 points high at 17, 10.7 at 28, 12 at 33.
          GlassGaugeStyle.accessoryLinear => SizedBox(
            height: 8 + .25 * (text - 17),
            child: RepaintBoundary(
              child: CustomPaint(painter: _MarkedBarPainter(_shown, ink, way)),
            ),
          ),
          // Apple's: the label's baseline 7.7 points above the bar.
          GlassGaugeStyle.accessoryLinearCapacity => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.label case final label?) ...[
                words(label, AlignmentDirectional.centerStart),
                const SizedBox(height: 2.8),
              ],
              SizedBox(
                height: 4,
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _BarPainter(
                      _shown,
                      _thin.at(dark, strong),
                      controlTone(context, dark, strong),
                      way,
                    ),
                  ),
                ),
              ),
            ],
          ),
          GlassGaugeStyle.accessoryCircular ||
          GlassGaugeStyle.accessoryCircularCapacity => _ring(
            ink,
            dark,
            strong,
            way,
          ),
        };
        return RawValueSemantics(
          container: true,
          label: widget.semanticLabel,
          value: widget.valueLabel == null
              ? _percent(context, _share(widget))
              : null,
          child: body,
        );
      },
    );
  }

  // Apple's rings: 58 points across with a line of 5.5, the value's digits 17.7 high round the middle, the label's baseline 23 under it; they
  // keep their size at every text size.
  Widget _ring(Color ink, double dark, double strong, TextDirection way) {
    final open = widget.style == GlassGaugeStyle.accessoryCircular;
    Widget at(double baseline, Widget child, double size) => Positioned(
      left: -20,
      right: -20,
      top: 0,
      child: Baseline(
        baseline: baseline,
        baselineType: TextBaseline.alphabetic,
        child: Center(child: _words(child, size, ink)),
      ),
    );
    // The ring moves every frame while a new value comes: in a layer of its own, as the bars are, so glass painted after it needs no new capture.
    return MediaQuery.withNoTextScaling(
      child: RepaintBoundary(
        child: SizedBox.square(
          dimension: 58,
          child: CustomPaint(
            painter: _RingPainter(
              _shown,
              open: open,
              ink: ink,
              track: _ringTrack.at(dark, strong),
              way: way,
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                if (widget.valueLabel case final value?)
                  at(open ? 37 : 38, value, 25),
                if (open)
                  if (widget.label case final label?) at(52, label, 11.3),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// A bar in the words' colour with a dot at the value, cut free of it by a gap as wide as the bar is high; the dot keeps inside the ends
// (the dot 8 across at 180 on 16 to 424 for .4, the gap 172 to 188).
class _MarkedBarPainter extends CustomPainter {
  _MarkedBarPainter(this.shown, this.ink, this.way) : super(repaint: shown);

  final Animation<double> shown;
  final Color ink;
  final TextDirection way;

  @override
  void paint(Canvas canvas, Size size) {
    final high = size.height,
        half = high / 2,
        along = half + shown.value.clamp(0.0, 1.0) * (size.width - high);
    final dot = Offset(
          way == TextDirection.rtl ? size.width - along : along,
          half,
        ),
        paint = Paint()..color = ink;
    final bar = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(half)),
      );
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        bar,
        Path()..addOval(Rect.fromCircle(center: dot, radius: high)),
      ),
      paint,
    );
    canvas.drawCircle(dot, half, paint);
  }

  @override
  bool shouldRepaint(_MarkedBarPainter old) =>
      old.shown != shown || old.ink != ink || old.way != way;
}

// The open ring: 270 degrees from the lower left over the top, its ends round, a dot at the value cut free by a gap of 2 points; the closed
// one: a track all round and the share filled clockwise from the top. Both mirror for right-to-left words.
class _RingPainter extends CustomPainter {
  _RingPainter(
    this.shown, {
    required this.open,
    required this.ink,
    required this.track,
    required this.way,
  }) : super(repaint: shown);

  final Animation<double> shown;
  final bool open;
  final Color ink, track;
  final TextDirection way;

  // Apple's gauge ring: 58 across at every text size, its line 5.5 wide.
  static const _radius = 26.2, _line = 5.5;

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.center(Offset.zero),
        ring = Rect.fromCircle(center: middle, radius: _radius),
        share = shown.value.clamp(0.0, 1.0);
    final turn = way == TextDirection.rtl ? -1.0 : 1.0;
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _line
      ..strokeCap = StrokeCap.round
      ..color = ink;
    if (open) {
      final from = math.pi / 2 + turn * math.pi / 4,
          sweep = turn * 1.5 * math.pi,
          at = from + sweep * share;
      final dot = middle + Offset(math.cos(at), math.sin(at)) * _radius;
      canvas.saveLayer(ring.inflate(_line), Paint());
      canvas.drawArc(ring, from, sweep, false, pen);
      canvas.drawCircle(
        dot,
        _line / 2 + 2.1,
        Paint()..blendMode = BlendMode.clear,
      );
      canvas.restore();
      canvas.drawCircle(dot, _line / 2, Paint()..color = ink);
    } else {
      canvas.drawCircle(
        middle,
        _radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = _line
          ..color = track,
      );
      if (share > 0) {
        canvas.drawArc(
          ring,
          -math.pi / 2,
          turn * 2 * math.pi * share,
          false,
          pen,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.shown != shown ||
      old.open != open ||
      old.ink != ink ||
      old.track != track ||
      old.way != way;
}

/// Shows grey blocks where its words and pictures are, while they are coming, as SwiftUI's redacted placeholder does.
///
/// ```dart
/// GlassRedacted(redacted: loading, child: GlassListRow(title: Text(trip.name), subtitle: Text(trip.dates)))
/// ```
///
/// Each line of words becomes a block from the top of its capitals to its baseline, as long as the line, with corners of 2 points; a picture
/// ([Image], or an icon from an icon font) a block as big as it is. The blocks are the words' colour at 16 %; nothing else of [child] is
/// painted, so wrap the content and not its surface. While [redacted], a screen reader hears only [semanticLabel]. It can still be used.
class GlassRedacted extends StatelessWidget {
  /// Creates it.
  const GlassRedacted({
    super.key,
    this.redacted = true,
    this.semanticLabel,
    this.brightness,
    required this.child,
  });

  /// Whether the blocks stand in for [child].
  final bool redacted;

  /// What a screen reader says while [redacted], such as 'Loading'.
  final String? semanticLabel;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// What it stands for.
  final Widget child;

  @override
  Widget build(BuildContext context) => TonesChange(
    brightness: brightness,
    builder: (context, dark, strong) => Semantics(
      label: redacted ? semanticLabel : null,
      child: _Redact(
        on: redacted,
        color: _block.at(dark, strong),
        child: ExcludeSemantics(excluding: redacted, child: child),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      FlagProperty('redacted', value: redacted, ifTrue: 'redacted'),
    );
  }
}

class _Redact extends SingleChildRenderObjectWidget {
  const _Redact({required this.on, required this.color, super.child});

  final bool on;
  final Color color;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderRedact(on, color);

  @override
  void updateRenderObject(BuildContext context, _RenderRedact renderObject) =>
      renderObject
        ..on = on
        ..color = color;
}

class _RenderRedact extends RenderProxyBox {
  _RenderRedact(this._on, this._color);

  bool _on;
  set on(bool value) {
    if (value == _on) return;
    _on = value;
    markNeedsPaint();
  }

  Color _color;
  set color(Color value) {
    if (value == _color) return;
    _color = value;
    if (_on) markNeedsPaint();
  }

  // Apple's capitals stand 0.705 of the size above the baseline (blocks 12, 10.7 and 8.7 high for 17, 15 and 12 points).
  static const _capitals = .705;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!_on) return super.paint(context, offset);
    final blocks = <RRect>[];
    if (child case final child?) _gather(child, blocks);
    final paint = Paint()..color = _color;
    for (final block in blocks) {
      context.canvas.drawRRect(block.shift(offset), paint);
    }
  }

  void _gather(RenderObject node, List<RRect> blocks) {
    if (node is RenderBox && !node.hasSize) return;
    if (node is RenderImage) {
      return blocks.add(
        RRect.fromRectAndRadius(
          _within(node, Offset.zero & node.size),
          Radius.zero,
        ),
      );
    }
    if (node is RenderParagraph) return _lines(node, blocks);
    // What isn't shown (an offstage child, one that has faded out, a page of an IndexedStack behind another) is passed over as a screen
    // reader passes it over; what only keeps its words from one is not.
    if (node is RenderExcludeSemantics) {
      return node.visitChildren((child) => _gather(child, blocks));
    }
    node.visitChildrenForSemantics((child) => _gather(child, blocks));
  }

  Rect _within(RenderObject node, Rect rect) =>
      MatrixUtils.transformRect(node.getTransformTo(this), rect);

  void _lines(RenderParagraph words, List<RRect> blocks) {
    final text = words.text.toPlainText(includeSemanticsLabels: false);
    if (text.isEmpty) return;
    final glyph =
        text.runes.length == 1 &&
        text.runes.first >= 0xE000 &&
        text.runes.first <= 0xF8FF;
    if (glyph) {
      return blocks.add(
        RRect.fromRectAndRadius(
          _within(words, Offset.zero & words.size),
          Radius.zero,
        ),
      );
    }
    final size = words.textScaler.scale(words.text.style?.fontSize ?? 14),
        capitals = _capitals * size;
    var inline = false;
    words.text.visitChildren((span) => !(inline = span is PlaceholderSpan));
    if (inline) {
      // Widgets among the words: each line is where its boxes are, its baseline a quarter of the size above their foot.
      final lines = <double, Rect>{};
      for (final box in words.getBoxesForSelection(
        TextSelection(baseOffset: 0, extentOffset: text.length),
      )) {
        final top = (box.top * 2).roundToDouble() / 2;
        lines[top] = lines[top]?.expandToInclude(box.toRect()) ?? box.toRect();
      }
      for (final line in lines.values) {
        _block(
          words,
          blocks,
          line.left,
          line.right,
          line.bottom - .25 * size,
          capitals,
        );
      }
      return;
    }
    // The words laid out once more as the paragraph lays them out, for where each line starts, ends and stands.
    final again = TextPainter(
      text: words.text,
      textAlign: words.textAlign,
      textDirection: words.textDirection,
      textScaler: words.textScaler,
      maxLines: words.maxLines,
      ellipsis: words.overflow == TextOverflow.ellipsis ? '…' : null,
      locale: words.locale,
      strutStyle: words.strutStyle,
      textWidthBasis: words.textWidthBasis,
      textHeightBehavior: words.textHeightBehavior,
    )..layout(minWidth: words.size.width, maxWidth: words.size.width);
    for (final line in again.computeLineMetrics()) {
      _block(
        words,
        blocks,
        line.left,
        line.left + line.width,
        line.baseline,
        capitals,
      );
    }
    again.dispose();
  }

  void _block(
    RenderParagraph words,
    List<RRect> blocks,
    double left,
    double right,
    double baseline,
    double capitals,
  ) {
    if (right <= left) return;
    blocks.add(
      RRect.fromRectAndRadius(
        _within(
          words,
          Rect.fromLTRB(left, baseline - capitals, right, baseline),
        ),
        const Radius.circular(2),
      ),
    );
  }
}

// A level's colours, the system's green, yellow and red as Apple's charts have them, deeper or lighter with more contrast.
const _levelGreen = Tones(
  Color(0xFF34C759),
  Color(0xFF30D158),
  Color(0xFF008932),
  Color(0xFF4AD968),
);
const _levelYellow = Tones(
  Color(0xFFFFCC00),
  Color(0xFFFFD600),
  Color(0xFFA16A00),
  Color(0xFFFEDF43),
);
const _levelRed = Tones(
  Color(0xFFFF383C),
  Color(0xFFFF4245),
  Color(0xFFE9152D),
  Color(0xFFFF6165),
);

/// A level on a known scale, as a Mac's level indicator shows one: a disk's fill, a battery's charge, a password's strength.
///
/// ```dart
/// GlassMeter(
///   value: 59,
///   max: 128,
///   warningValue: 96,
///   criticalValue: 115,
///   label: const Text('Storage'),
///   valueLabel: const Text('59 GB of 128 GB'),
///   caption: const Text('Plenty of room'),
/// )
/// ```
///
/// A capsule bar 8 points high fills from the side the words start on: green, yellow from [warningValue] and red from [criticalValue]. With
/// a [criticalValue] below the [warningValue] it is the other way round, as for a battery: yellow at the [warningValue] and under it, red
/// at the [criticalValue] and under it. Say the same in words with [caption], so that colour is never all there is. The [label] stands
/// above it at the start, the [valueLabel] at the end; the words grow with the text and the bar keeps its height.
///
/// It isn't a control, and as Apple's it looks the same where it can't be used. A new [value] slides there in a third of a second; where
/// nothing may move it is there at once. A screen reader hears it as one: the words, then the share of the scale (or [semanticValue]).
///
/// For work under way, see [GlassProgressBar].
class GlassMeter extends StatefulWidget {
  /// Creates it.
  const GlassMeter({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 1,
    this.warningValue,
    this.criticalValue,
    this.label,
    this.valueLabel,
    this.caption,
    this.semanticLabel,
    this.semanticValue,
    this.brightness,
  }) : assert(min < max);

  /// A meter whose level has several [parts], each in a colour of its own: what fills a phone, where a budget goes.
  ///
  /// ```dart
  /// GlassMeter.parts(
  ///   semanticLabel: 'Storage',
  ///   parts: const [RawMeterPart('Apps', 62), RawMeterPart('Photos', 61), RawMeterPart('Messages', 15)],
  ///   total: 256,
  ///   freeLabel: 'Free',
  ///   formatValue: (value) => '${value.round()} GB',
  ///   label: const Text('iPhone'),
  ///   valueLabel: const Text('138 GB of 256 GB used'),
  /// )
  /// ```
  ///
  /// It is the bar of an iPhone's storage: the parts side by side, 21 high, their names under it ([legend]), and in what is left how much
  /// that is. With a Mac's sizes ([GlassDevice]) it is the Finder's for a phone that is plugged in. A part has the colour the app gives it,
  /// or one of the system's in turn.
  ///
  /// A pointer over a part or its name, a tap or a finger along the bar picks it: a callout of glass over it says its name and how much it
  /// takes, and on a phone and an iPad the others stand back. [onActivePartChanged] hears which, by its place in [parts], or [parts]' length
  /// for what is free, or null. For the keyboard it is one stop: the arrows go from part to part. A screen reader hears [semanticLabel] and
  /// every part with its share.
  ///
  /// The whole is [total], or the parts together where they are more. [freeLabel] names what is left, which makes it a part to pick as well.
  /// New values slide there; where nothing may move they are there at once.
  const factory GlassMeter.parts({
    Key? key,
    required List<RawMeterPart> parts,
    required String semanticLabel,
    double? total,
    String? freeLabel,
    RawChartFormat? formatValue,
    GlassMeterLegend legend,
    ValueChanged<int?>? onActivePartChanged,
    FocusNode? focusNode,
    bool autofocus,
    Widget? label,
    Widget? valueLabel,
    Widget? caption,
    Brightness? brightness,
  }) = PartsMeter;

  /// The level, from [min] to [max] (held between them).
  final double value;

  /// The least level.
  final double min;

  /// The most level.
  final double max;

  /// Where it turns yellow; never when null.
  final double? warningValue;

  /// Where it turns red; never when null.
  final double? criticalValue;

  /// What it measures, above the bar at the start, in semibold.
  final Widget? label;

  /// The level in words, above the bar at the end, smaller and grey.
  final Widget? valueLabel;

  /// What the level means, under the bar, smaller and grey: "Plenty of room", "Almost full".
  final Widget? caption;

  /// What a screen reader says for it, before the words.
  final String? semanticLabel;

  /// What a screen reader hears as its level; the share of the scale when null.
  final String? semanticValue;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  State<GlassMeter> createState() => _GlassMeterState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    // Its parts are its value.
    if (this is PartsMeter) return;
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: 0.0))
      ..add(DoubleProperty('max', max, defaultValue: 1.0))
      ..add(DoubleProperty('warningValue', warningValue, defaultValue: null))
      ..add(DoubleProperty('criticalValue', criticalValue, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('semanticValue', semanticValue, defaultValue: null));
  }
}

class _GlassMeterState extends State<GlassMeter>
    with SingleTickerProviderStateMixin {
  late final _shown = AnimationController(vsync: this, value: 1);
  late final _eased = CurvedAnimation(
    parent: _shown,
    curve: Curves.easeInOutCubic,
  );
  late double _from = _level, _to = _level;

  double get _level =>
      ((widget.value - widget.min) / (widget.max - widget.min)).clamp(0.0, 1.0);

  // The share shown now, 0 to 1.
  double get _at => _from + (_to - _from) * _eased.value;

  @override
  void didUpdateWidget(GlassMeter old) {
    super.didUpdateWidget(old);
    if (_level == _to) return;
    _from = _at;
    _to = _level;
    if (Moves.of(context) == Moves.none) {
      _shown.value = 1;
    } else {
      _shown
        ..duration = const Duration(milliseconds: 350)
        ..forward(from: 0);
    }
  }

  @override
  void dispose() {
    _eased.dispose();
    _shown.dispose();
    super.dispose();
  }

  // The colour of [share] of the scale.
  Tones _tones(double share) {
    final w = widget,
        v = w.min + share * (w.max - w.min),
        warning = w.warningValue,
        critical = w.criticalValue;
    final falling = warning != null && critical != null && critical < warning;
    bool past(double? mark) =>
        mark != null && (falling ? v <= mark : v >= mark);
    return past(critical)
        ? _levelRed
        : (past(warning) ? _levelYellow : _levelGreen);
  }

  @override
  Widget build(BuildContext context) {
    final w = widget, sizes = Sizes.of(context);
    return TonesChange(
      brightness: w.brightness,
      builder: (context, dark, strong) {
        final second = _second.at(dark, strong);
        // One node: the words, and the level as RawMeter gives it.
        return MergeSemantics(
          child: Semantics(
            label: w.semanticLabel,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                if (w.label != null || w.valueLabel != null)
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.end,
                    spacing: 12,
                    children: [
                      if (w.label case final label?)
                        DefaultTextStyle.merge(
                          style: TextStyle(
                            fontSize: sizes.words,
                            height: wordsLineHeight,
                            leadingDistribution: TextLeadingDistribution.even,
                            fontWeight: FontWeight.w600,
                            color: pageInk(context).at(dark, strong),
                          ),
                          child: label,
                        ),
                      if (w.valueLabel case final value?)
                        DefaultTextStyle.merge(
                          style: TextStyle(
                            fontSize: sizes.note,
                            height: 1.3,
                            leadingDistribution: TextLeadingDistribution.even,
                            color: second,
                          ),
                          child: value,
                        ),
                    ],
                  ),
                RawMeter(
                  value: w.value,
                  min: w.min,
                  max: w.max,
                  semanticValue: w.semanticValue,
                  builder: (context, _) => SizedBox(
                    height: 8,
                    // It moves every frame while a new value comes: in a layer of its own.
                    child: RepaintBoundary(
                      child: AnimatedBuilder(
                        animation: _eased,
                        builder: (context, _) {
                          final at = _at;
                          return CustomPaint(
                            painter: _BarPainter(
                              AlwaysStoppedAnimation(at),
                              _thin.at(dark, strong),
                              _tones(at).at(dark, strong),
                              Directionality.of(context),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                if (w.caption case final caption?)
                  DefaultTextStyle.merge(
                    style: TextStyle(
                      fontSize: sizes.note,
                      height: 1.3,
                      leadingDistribution: TextLeadingDistribution.even,
                      color: second,
                    ),
                    child: caption,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Where a task of a few steps has got to: numbered circles joined by a line, a step that is done an accent circle with a tick, the step now
/// an accent ring round its number, and the steps to come grey. Each is named under its circle; where the names don't fit, as with large
/// text, only the step now is named, under the row ("Step 3 of 4: Payment").
///
/// ```dart
/// GlassStepProgress(
///   steps: const ['Cart', 'Address', 'Payment', 'Done'],
///   index: index,
///   onStepPressed: (step) => setState(() => index = step),
/// )
/// ```
///
/// With [onStepPressed] a step that is done can be gone back to: on a desktop a pointer over it tints its circle faintly, darker in the light and lighter in the dark, a
/// press shades it more, and the keyboard's ring goes round it. While the task works, set [enabled] to false: it fades and takes no press. When
/// [index] moves on, the accent runs along the line to the next step; with Reduce Motion it is there at once. The steps run from the side the words
/// start on.
///
/// A screen reader hears each step as one: its name and where it stands ("Cart, 1 of 4"), the step now as selected, and a step that can be
/// gone back to as a button.
class GlassStepProgress extends StatefulWidget {
  /// Creates it.
  const GlassStepProgress({
    super.key,
    required this.steps,
    required this.index,
    this.onStepPressed,
    this.enabled = true,
    this.brightness,
  }) : assert(index >= 0);

  /// The steps' names, the first at the start.
  final List<String> steps;

  /// Which of [steps] is now; those before it are done. All are done, and none is now, at [steps]' length.
  final int index;

  /// Called with a step that is done when it is pressed, to go back to it; null when steps that are done can't be gone back to.
  final ValueChanged<int>? onStepPressed;

  /// Whether it can be used; false while the task works, and it fades.
  final bool enabled;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  State<GlassStepProgress> createState() => _GlassStepProgressState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<String>('steps', steps))
      ..add(IntProperty('index', index))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onStepPressed',
          onStepPressed,
        ),
      )
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

// A step's circle, 28 points across (20 on a Mac), and the line between two, 2 points high, through the circles' middles.
double _stepCircle(BuildContext context) => macSizesAt(context) ? 20 : 28;
const _stepLine = 2.0;

// The least length of the line between two steps whose names are shown.
const _stepGap = 16.0;

// A step that is to come: the words' colour at 7 %, and 14 % in the dark.
const _stepWash = Tones(
  Color(0x12000000),
  Color(0x24FFFFFF),
  Color(0x1F000000),
  Color(0x33FFFFFF),
);

class _GlassStepProgressState extends State<GlassStepProgress>
    with SingleTickerProviderStateMixin {
  late final _run = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 350),
    value: 1,
  );
  late final _eased = CurvedAnimation(
    parent: _run,
    curve: Curves.easeInOutCubic,
  );
  late double _from = widget.index.toDouble(), _to = widget.index.toDouble();

  @override
  void initState() {
    super.initState();
    assert(
      widget.steps.isNotEmpty && widget.index <= widget.steps.length,
      'index is a step, or the length of steps when all are done',
    );
  }

  // How far the accent has run along the line, in steps.
  double get _at => _from + (_to - _from) * _eased.value;

  @override
  void didUpdateWidget(GlassStepProgress old) {
    super.didUpdateWidget(old);
    final to = widget.index.toDouble();
    if (to == _to) return;
    _from = _at;
    _to = to;
    if (Moves.of(context) == Moves.none) {
      _run.value = 1;
    } else {
      _run.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _eased.dispose();
    _run.dispose();
    super.dispose();
  }

  // How far a step's name goes past its circle, on both sides together.
  double _beyond(
    BuildContext context,
    int step, {
    FontWeight weight = FontWeight.w600,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: widget.steps[step],
        style: DefaultTextStyle.of(context).style.merge(
          TextStyle(
            fontSize: Sizes.of(context).note,
            height: 1.3,
            leadingDistribution: TextLeadingDistribution.even,
            fontWeight: weight,
          ),
        ),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final beyond = math.max(0.0, painter.width - _stepCircle(context));
    painter.dispose();
    return beyond;
  }

  // Whether every step's name fits under its circle in [width].
  bool _named(BuildContext context, double width) {
    if (!width.isFinite) return true;
    final count = widget.steps.length;
    var used = _stepGap * (count - 1) + _stepCircle(context) * count;
    for (var i = 0; i < count; i++) {
      used += _beyond(context, i);
    }
    return used <= width;
  }

  @override
  Widget build(BuildContext context) {
    final steps = widget.steps,
        now = widget.index,
        words = RawWidgetsLocalizations.of(context);
    return Faint(
      off: !widget.enabled,
      child: TonesChange(
        brightness: widget.brightness,
        builder: (context, dark, strong) {
          final ink = pageInk(context).at(dark, strong),
              second = _second.at(dark, strong),
              track = _thin.at(dark, strong);
          final accent = controlTone(context, dark, strong),
              wash = _stepWash.at(dark, strong);
          return LayoutBuilder(
            builder: (context, room) {
              final named = _named(context, room.maxWidth);
              // A step is as wide as its name, and the line goes on over it to the circle.
              double over(int step) => named
                  ? _beyond(
                          context,
                          step,
                          weight: step == now
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ) /
                        2
                  : 0;
              final row = <Widget>[];
              for (var i = 0; i < steps.length; i++) {
                if (i > 0) {
                  row.add(
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          top: (_stepCircle(context) - _stepLine) / 2,
                        ),
                        child: SizedBox(
                          height: _stepLine,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              PositionedDirectional(
                                start: -over(i - 1),
                                end: -over(i),
                                top: 0,
                                bottom: 0,
                                // Painted again as the accent runs, never built again: a build inside the layout builder would lay out and
                                // paint the page around it, and every glass on the page would capture it again.
                                child: RepaintBoundary(
                                  child: CustomPaint(
                                    painter: _BarPainter(
                                      _Along(_eased, () => _at, i - 1),
                                      track,
                                      accent,
                                      Directionality.of(context),
                                      round: false,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }
                row.add(
                  _Step(
                    index: i,
                    count: steps.length,
                    name: steps[i],
                    named: named,
                    done: i < now,
                    here: i == now,
                    onPressed: widget.enabled && i < now
                        ? widget.onStepPressed
                        : null,
                    ink: ink,
                    second: second,
                    accent: accent,
                    wash: wash,
                    dark: dark,
                  ),
                );
              }
              final line = Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: row,
              );
              if (named || now >= steps.length) return line;
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  line,
                  // Already said by the step now's own node.
                  ExcludeSemantics(
                    child: Text(
                      '${words.tourStepLabel(now + 1, steps.length)}: ${steps[now]}',
                      style: TextStyle(
                        fontSize: Sizes.of(context).note,
                        height: 1.3,
                        leadingDistribution: TextLeadingDistribution.even,
                        fontWeight: FontWeight.w600,
                        color: ink,
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _Step extends StatefulWidget {
  const _Step({
    required this.index,
    required this.count,
    required this.name,
    required this.named,
    required this.done,
    required this.here,
    required this.onPressed,
    required this.ink,
    required this.second,
    required this.accent,
    required this.wash,
    required this.dark,
  });

  final int index, count;
  final String name;
  final bool named, done, here;
  final ValueChanged<int>? onPressed;
  final Color ink, second, accent, wash;
  final double dark;

  @override
  State<_Step> createState() => _StepState();
}

class _StepState extends State<_Step> with TickerProviderStateMixin, Hovers {
  Set<WidgetState> _states = const {};

  void _changed(Set<WidgetState> states) {
    follow(states);
    if (!setEquals(states, _states)) setState(() => _states = {...states});
  }

  Widget _face(BuildContext context) {
    final w = widget,
        across = _stepCircle(context),
        small = Sizes.of(context).note;
    Widget circle = Container(
      width: across,
      height: across,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: w.done ? w.accent : (w.here ? null : w.wash),
        border: w.here ? Border.all(color: w.accent, width: 2) : null,
      ),
      child: w.done
          ? CustomPaint(
              size: Size.square(across * 12 / 28),
              painter: const _StepTick(),
            )
          : RawCapCenter(
              child: Text(
                RawWidgetsLocalizations.of(context).formatDecimal(w.index + 1),
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontSize: small,
                  height: 1,
                  leadingDistribution: TextLeadingDistribution.even,
                  fontWeight: FontWeight.w600,
                  color: w.here ? w.accent : w.second,
                ),
              ),
            ),
    );
    if (w.onPressed != null) {
      circle = Eased(
        to: _states.contains(WidgetState.pressed) ? 1 : 0,
        seconds: Moves.of(context) == Moves.none ? 0 : .1,
        curve: Curves.easeOut,
        builder: (context, press, child) => AnimatedBuilder(
          animation: hover,
          builder: (context, child) => DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Color.alphaBlend(
                const Color(0xFF000000).withValues(alpha: .14 * press),
                pointed(w.dark, hover.value),
              ),
            ),
            child: child,
          ),
          child: child,
        ),
        child: Ring(
          shown: _states.contains(WidgetState.focused),
          child: circle,
        ),
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: small < 13 ? 4 : 6,
      children: [
        circle,
        if (w.named)
          Text(
            w.name,
            maxLines: 1,
            style: TextStyle(
              fontSize: small,
              height: 1.3,
              leadingDistribution: TextLeadingDistribution.even,
              color: w.here ? w.ink : w.second,
              fontWeight: w.here ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = widget,
        place = RawWidgetsLocalizations.of(context)
            .positionLabel(w.index + 1, w.count);
    if (w.onPressed case final pressed?) {
      return RawButton(
        reach: rowReach,
        onPressed: () => pressed(w.index),
        onStatesChanged: _changed,
        semanticLabel: w.name,
        semanticValue: place,
        excludeSemantics: true,
        builder: (context, states, _) => _face(context),
      );
    }
    return RawValueSemantics(
      container: true,
      label: w.name,
      value: place,
      selected: w.here ? true : null,
      child: ExcludeSemantics(child: _face(context)),
    );
  }
}

class _StepTick extends CustomPainter {
  const _StepTick();

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    Path()
      ..moveTo(size.width * .1, size.height * .55)
      ..lineTo(size.width * .4, size.height * .82)
      ..lineTo(size.width * .92, size.height * .2),
    Paint()
      ..color = const Color(0xFFFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round,
  );

  @override
  bool shouldRepaint(_StepTick old) => false;
}
