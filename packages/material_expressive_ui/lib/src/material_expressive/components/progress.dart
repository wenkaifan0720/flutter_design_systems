/// Progress bars and rings, and meters.
library;

import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../component_themes.dart';
import '../elevation.dart';
import '../parts/shape/graphics/graphics.dart';
import '../internal/tokens/behavior.g.dart';
import '../internal/tokens/circular_progress_indicator_tokens.g.dart';
import '../internal/tokens/linear_progress_indicator_tokens.g.dart';
import '../internal/tokens/progress_indicator_tokens.g.dart';
import '../motion.dart';
import '../parts/style_side.dart';
import '../spacing.dart';
import '../strings.dart';
import '../theme.dart';
import '../parts/style_layers.dart';
import '../parts/child_widgets.dart';

import 'package:ui_core/ui_core.dart';

import '../glyphs.dart';
import '../parts/change.dart';
import '../parts/corners.dart';
import '../parts/part_colors.dart';
import '../parts/state_container.dart';

export 'package:ui_core/ui_core.dart' show RawMeterPart;

// ---------------------------------------------------------------------------
// The indeterminate timelines (ProgressIndicator.kt's keyframes)
// ---------------------------------------------------------------------------

/// The value of a curve at [x].
double _bezier(double x1, double y1, double x2, double y2, double x) {
  if (x <= 0) return 0;
  if (x >= 1) return 1;
  double at(double t, double a, double b) =>
      3 * (1 - t) * (1 - t) * t * a + 3 * (1 - t) * t * t * b + t * t * t;
  var lo = 0.0;
  var hi = 1.0;
  var t = x;
  for (var i = 0; i < 32; i++) {
    t = (lo + hi) / 2;
    if (at(t, x1, x2) < x) {
      lo = t;
    } else {
      hi = t;
    }
  }
  return at(t, y1, y2);
}

double _emphasizedAccelerate(double x) => _bezier(
  ExpressiveProgressEasingBehavior.emphasizedAccelerateX1,
  ExpressiveProgressEasingBehavior.emphasizedAccelerateY1,
  ExpressiveProgressEasingBehavior.emphasizedAccelerateX2,
  ExpressiveProgressEasingBehavior.emphasizedAccelerateY2,
  x,
);

double _standard(double x) => _bezier(
  ExpressiveProgressEasingBehavior.standardX1,
  ExpressiveProgressEasingBehavior.standardY1,
  ExpressiveProgressEasingBehavior.standardX2,
  ExpressiveProgressEasingBehavior.standardY2,
  x,
);

double _ms(Duration elapsed) =>
    elapsed.inMicroseconds / Duration.microsecondsPerMillisecond;

/// Where one end of a moving line is.
double _lineEnd(double ms, int delay, int duration) {
  if (ms <= delay) return 0;
  if (ms >= delay + duration) return 1;
  return _emphasizedAccelerate((ms - delay) / duration);
}

/// Where the ends of the two moving lines are.
List<double> _linearIndeterminateEnds(Duration elapsed) {
  final ms = _ms(elapsed) % ExpressiveProgressIndicatorBehavior.linearDuration;
  return <double>[
    _lineEnd(
      ms,
      ExpressiveProgressIndicatorBehavior.firstLineHeadDelay,
      ExpressiveProgressIndicatorBehavior.firstLineHeadDuration,
    ),
    _lineEnd(
      ms,
      ExpressiveProgressIndicatorBehavior.firstLineTailDelay,
      ExpressiveProgressIndicatorBehavior.firstLineTailDuration,
    ),
    _lineEnd(
      ms,
      ExpressiveProgressIndicatorBehavior.secondLineHeadDelay,
      ExpressiveProgressIndicatorBehavior.secondLineHeadDuration,
    ),
    _lineEnd(
      ms,
      ExpressiveProgressIndicatorBehavior.secondLineTailDelay,
      ExpressiveProgressIndicatorBehavior.secondLineTailDuration,
    ),
  ];
}

/// The turn and the length of the moving arc.
({double rotation, double sweep}) _circularIndeterminateState(
  Duration elapsed,
) {
  const duration = ExpressiveProgressIndicatorBehavior.circularDuration;
  const delay = ExpressiveProgressIndicatorBehavior.circularRotationDelay;
  const step = ExpressiveProgressIndicatorBehavior.circularRotationDuration;
  final ms = _ms(elapsed) % duration;
  final global =
      ms /
      duration *
      ExpressiveProgressIndicatorBehavior.circularGlobalRotationTarget;
  final quarter =
      ExpressiveProgressIndicatorBehavior.circularRotationTarget /
      (duration ~/ delay);
  final k = ms ~/ delay;
  final within = ms - k * delay;
  final additional = k * quarter + math.min(1.0, within / step) * quarter;
  const min = ExpressiveProgressIndicatorBehavior.circularMinProgress;
  const max = ExpressiveProgressIndicatorBehavior.circularMaxProgress;
  final half = duration / 2;
  final sweep = ms < half
      ? min + (max - min) * (ms / half)
      : max + (min - max) * _standard((ms - half) / half);
  return (rotation: global + additional, sweep: sweep);
}

// ---------------------------------------------------------------------------
// The shared state: a frame clock for motion, a spring for the amplitude
// ---------------------------------------------------------------------------

/// The time since the animation has started.
class _TimelineOrigin {
  Duration? _origin;

  Duration elapsed(Duration ticker) => ticker - (_origin ??= ticker);

  void reset() => _origin = null;
}

/// The time and the height of the wave.
class _Clock extends ChangeNotifier {
  Duration elapsed = Duration.zero;
  double amplitude = 0;

  final _TimelineOrigin _origin = _TimelineOrigin();

  void tick(Duration value) {
    elapsed = _origin.elapsed(value);
    notifyListeners();
  }

  void restart() {
    _origin.reset();
    elapsed = Duration.zero;
    notifyListeners();
  }

  /// Stops the animation at [frame].
  void hold(Duration frame) {
    if (elapsed == frame) return;
    elapsed = frame;
    notifyListeners();
  }

  void setAmplitude(double value) {
    if (value == amplitude) return;
    amplitude = value;
    notifyListeners();
  }
}

abstract class _ProgressState<T extends StatefulWidget> extends State<T>
    with TickerProviderStateMixin {
  final _Clock clock = _Clock();
  Ticker? _ticker;
  late final AnimationController _amplitude = AnimationController(vsync: this)
    ..addListener(() => clock.setAmplitude(_amplitude.value));

  /// The value that is shown, or null when it isn't known.
  double? get value;

  /// Whether it is a wave.
  bool get wavy;

  /// The height of the wave for the [value].
  double get targetAmplitude {
    if (!wavy) return 0;
    final v = value;
    if (v == null) return 1;
    return v <= ExpressiveWavyProgressIndicatorBehavior.amplitudeLowProgress ||
            v >= ExpressiveWavyProgressIndicatorBehavior.amplitudeHighProgress
        ? 0
        : 1;
  }

  /// Whether it stands still because the device reduces motion.
  bool _still = false;

  /// Whether it has checked that already.
  bool _followed = false;

  /// Stops the animation when the device reduces motion.
  void _followReduceMotion() {
    final still = ExpressiveMotion.of(context).reduceMotion;
    if (_followed && still == _still) return;
    _followed = true;
    _still = still;
    _syncTicker();
  }

  bool get _moves => (value == null || wavy) && !_still;

  @override
  void initState() {
    super.initState();
    _amplitude.value = targetAmplitude;
    clock.amplitude = targetAmplitude;
  }

  void _syncTicker() {
    if (_moves && _ticker == null) {
      clock.restart();
      _ticker = createTicker(clock.tick)..start();
    } else if (!_moves && _ticker != null) {
      _ticker!.dispose();
      _ticker = null;
      clock.restart();
    }
    if (!_moves && _still && value == null) clock.hold(_stillFrame);
  }

  /// What it shows while it stands still.
  static const Duration _stillFrame = Duration(
    milliseconds: ExpressiveProgressIndicatorBehavior.firstLineTailDelay,
  );

  @override
  void didUpdateWidget(covariant T oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncTicker();
    final target = targetAmplitude;
    if (_amplitude.value != target || _amplitude.isAnimating) {
      _amplitude.springTo(
        target,
        ExpressiveMotion.of(context).spring(ExpressiveMotionKey.defaultEffects),
      );
    }
  }

  @override
  void dispose() {
    _ticker?.dispose();
    _amplitude.dispose();
    clock.dispose();
    super.dispose();
  }
}

/// Gives the progress its name and its value for a screen reader.
Widget _semantics(
  BuildContext context, {
  required double? value,
  required String? label,
  required Widget child,
}) => Semantics(
  label: label,
  value: value == null
      ? null
      : RawWidgetsLocalizations.of(context)
            .formatPercent(value.clamp(0.0, 1.0)),
  child: child,
);

/// Makes a bar higher for a screen reader.
class _VerticalSemanticsBounds extends SingleChildRenderObjectWidget {
  const _VerticalSemanticsBounds({required super.child});

  /// How much higher, in whole pixels of the screen.
  static double _padding(BuildContext context) {
    final ratio = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1;
    return (ExpressiveProgressIndicatorBehavior.verticalSemanticsBoundsPadding *
                ratio)
            .roundToDouble() /
        ratio;
  }

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderVerticalSemanticsBounds(_padding(context));

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderVerticalSemanticsBounds renderObject,
  ) => renderObject.padding = _padding(context);
}

class _RenderVerticalSemanticsBounds extends RenderProxyBox {
  _RenderVerticalSemanticsBounds(this._padding);

  double _padding;
  set padding(double value) {
    if (value == _padding) return;
    _padding = value;
    markNeedsSemanticsUpdate();
  }

  @override
  Rect get semanticBounds =>
      Rect.fromLTRB(0, -_padding, size.width, size.height + _padding);

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config
      ..isSemanticBoundary = true
      ..isMergingSemanticsOfDescendants = true;
  }
}

Paint _stroke(Color color, double width) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round
  ..isAntiAlias = true;

// ---------------------------------------------------------------------------
// Linear
// ---------------------------------------------------------------------------

/// A bar that shows how much of something is done, such as an upload. Without a
/// [value] it moves, to show that something is running.
///
/// ```dart
/// ExpressiveLinearProgressIndicator(value: 0.4, semanticLabel: 'Upload')
/// ```
class ExpressiveLinearProgressIndicator extends StatefulWidget {
  /// A bar that shows [value].
  const ExpressiveLinearProgressIndicator({
    this.value,
    this.wavy = false,
    this.expand = false,
    this.color,
    this.trackColor,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// Its style, over [ExpressiveThemeData.progressIndicatorTheme].
  ///
  /// Uses `foregroundColor` for the bar.
  final ExpressiveComponentThemeData? style;

  /// How much is done, from 0 to 1; null when that isn't known.
  final double? value;

  /// Whether it is a wave.
  final bool wavy;

  /// Whether it fills the width. If not, it is 240 wide.
  final bool expand;

  /// The colour; the theme's when null.
  final Color? color;

  /// The colour of what isn't done yet; the theme's when null.
  final Color? trackColor;

  /// The name for a screen reader, such as "Upload".
  final String? semanticLabel;

  @override
  State<ExpressiveLinearProgressIndicator> createState() =>
      _ExpressiveLinearProgressState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('value', value, defaultValue: null))
      ..add(FlagProperty('wavy', value: wavy, ifTrue: 'wavy'))
      ..add(FlagProperty('expand', value: expand, ifTrue: 'expand'))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(ColorProperty('trackColor', trackColor, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// A bar that shows how much of a [limit] is used, such as storage. Above the
/// limit it has the colour of errors.
///
/// With [ExpressiveMeter.parts] it shows what the amount is made of. For the
/// progress of a task, use an [ExpressiveLinearProgressIndicator].
///
/// ```dart
/// ExpressiveMeter(label: Text('Storage'), value: 148, limit: 200, note: Text('52 GB left'))
/// ```
class ExpressiveMeter extends StatelessWidget {
  /// A meter at [value] of [limit].
  const ExpressiveMeter({
    required this.label,
    required this.value,
    required this.limit,
    this.note,
    this.format,
    this.wavy = false,
    this.style,
    super.key,
  }) : assert(limit > 0, 'a meter measures against a positive limit'),
       parts = null,
       total = null,
       freeLabel = null,
       legend = false,
       onActivePartChanged = null,
       valueLabel = null,
       semanticLabel = null;

  /// A bar with several [parts], and their names and values below it.
  ///
  /// The pointer, a tap or the arrow keys pick a part.
  ///
  /// ```dart
  /// ExpressiveMeter.parts(const [RawMeterPart('Photos', 84.2), RawMeterPart('Videos', 61)], label: const Text('Storage'), total: 256, freeLabel: 'Free', format: (value) => '$value GB')
  /// ```
  const ExpressiveMeter.parts(
    List<RawMeterPart> this.parts, {
    required this.label,
    this.total,
    this.freeLabel,
    this.format,
    this.legend = true,
    this.onActivePartChanged,
    this.valueLabel,
    this.semanticLabel,
    this.note,
    this.style,
    super.key,
  }) : value = 0,
       limit = 1,
       wavy = false;

  /// The parts; null for a meter with one [value].
  final List<RawMeterPart>? parts;

  /// The value of the whole. When it is null or less than the sum of the
  /// [parts], the sum is the whole.
  final double? total;

  /// The label for what is left of [total], such as "Free"; null for none.
  final String? freeLabel;

  /// Whether the names and values of the [parts] are shown below the bar.
  final bool legend;

  /// Called with the index of the picked part, which is the length of [parts]
  /// for what is left, and with null when none is picked.
  final ValueChanged<int?>? onActivePartChanged;

  /// The value of a bar with [parts] as text, such as "7.2 of 10 GB"; null for
  /// none.
  final String? valueLabel;

  /// The name for a screen reader of a bar with [parts]; the text of [label]
  /// when null.
  final String? semanticLabel;

  /// Its style, over [ExpressiveThemeData.meterTheme].
  final ExpressiveComponentThemeData? style;

  /// What it measures.
  final Widget label;

  /// The value.
  final double value;

  /// The highest value.
  final double limit;

  /// A text below the bar; null for none.
  final Widget? note;

  /// Writes a value, such as with a unit; as a whole number when null.
  final String Function(double value)? format;

  /// Whether the bar is a wave.
  final bool wavy;

  String _figure(BuildContext context, double v) =>
      format?.call(v) ??
      RawWidgetsLocalizations.of(context).formatDecimal(v.round());

  @override
  Widget build(BuildContext context) {
    if (parts != null) return _PartsMeter(this);
    final t = context.expressiveTheme;
    final over = value > limit;
    final visual = t.meterTheme.layeredUnder(style);
    final states = <WidgetState>{if (over) WidgetState.error};
    final ink = visual.foregroundColor?.resolve(states);
    final typography = visual.textStyle?.resolve(states);
    final figure = '${_figure(context, value)} / ${_figure(context, limit)}';
    final note = this.note;
    return ExpressiveSurface(
      componentStyle: visual,
      states: states,
      shape: t.shapes.none,
      color: expressiveTransparent,
      padding: EdgeInsets.zero,
      child: Semantics(
        container: true,
        label: expressiveChildText(label),
        value: <String>[figure, ?expressiveChildText(note)].join(', '),
        child: ExcludeSemantics(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _MeterHead(
                label: label,
                labelStyle: t.type.bodyLarge
                    .merge(typography)
                    .copyWith(color: ink ?? t.colors.onSurface),
                amount: figure,
                amountStyle: t.type.labelLarge
                    .merge(typography)
                    .copyWith(
                      color:
                          ink ??
                          (over ? t.colors.error : t.colors.onSurfaceVariant),
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                    ),
                amountDirection: TextDirection.ltr,
              ),
              const SizedBox(height: ExpressiveSpacing.s8),
              ExpressiveLinearProgressIndicator(
                value: (value / limit).clamp(0, 1).toDouble(),
                wavy: wavy,
                expand: true,
                color: ink ?? (over ? t.colors.error : null),
              ),
              if (note != null) ...<Widget>[
                const SizedBox(height: ExpressiveSpacing.s4),
                expressiveTextChild(
                  note,
                  style: t.type.bodySmall
                      .merge(typography)
                      .copyWith(color: ink ?? t.colors.onSurfaceVariant),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('limit', limit))
      ..add(DiagnosticsProperty<Widget>('note', note, defaultValue: null))
      ..add(
        ObjectFlagProperty<String Function(double value)?>.has(
          'format',
          format,
        ),
      )
      ..add(FlagProperty('wavy', value: wavy, ifTrue: 'wavy'))
      ..add(IterableProperty<RawMeterPart>('parts', parts, defaultValue: null))
      ..add(DoubleProperty('total', total, defaultValue: null))
      ..add(StringProperty('freeLabel', freeLabel, defaultValue: null))
      ..add(FlagProperty('legend', value: legend, ifTrue: 'legend'))
      ..add(
        ObjectFlagProperty<ValueChanged<int?>>.has(
          'onActivePartChanged',
          onActivePartChanged,
        ),
      )
      ..add(StringProperty('valueLabel', valueLabel, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

// A meter's name and its amount, on one line where both fit, or one under the
// other.
class _MeterHead extends StatelessWidget {
  const _MeterHead({
    required this.label,
    required this.labelStyle,
    required this.amount,
    required this.amountStyle,
    this.amountDirection,
  });

  final Widget label;
  final TextStyle labelStyle;
  final String amount;
  final TextStyle amountStyle;
  final TextDirection? amountDirection;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final title = expressiveTextChild(label, style: labelStyle);
      final said = Text(
        amount,
        style: amountStyle,
        textDirection: amountDirection,
      );
      final direction = Directionality.of(context);
      TextPainter measure(
        String text,
        TextStyle style,
        TextDirection direction,
      ) => TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: direction,
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final titleSize = measure(
        expressiveChildText(label) ?? ' ',
        labelStyle,
        direction,
      );
      final amountSize = measure(
        amount,
        amountStyle,
        amountDirection ?? direction,
      );
      final required =
          titleSize.minIntrinsicWidth +
          amountSize.width +
          ExpressiveSpacing.s12;
      titleSize.dispose();
      amountSize.dispose();
      if (constraints.maxWidth < required) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [title, said],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(child: title),
          const SizedBox(width: ExpressiveSpacing.s12),
          said,
        ],
      );
    },
  );
}

// Several amounts in one track, as a slider's two sides: rounded pieces with a
// gap between them, square where they meet and round at the ends.
class _PartsMeter extends StatelessWidget {
  const _PartsMeter(this.meter);

  final ExpressiveMeter meter;

  // The track, a picked piece, the gap between two, their inner corners, and
  // the least a part is drawn at.
  static const double _track = 16,
      _picked = 24,
      _gap = 4,
      _inner = 2,
      _least = 4;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final c = t.colors;
    final visual = t.meterTheme.layeredUnder(meter.style);
    const states = <WidgetState>{};
    final ink = visual.foregroundColor?.resolve(states);
    final typography = visual.textStyle?.resolve(states);
    final given = meter.parts!;
    final nameStyle = t.type.bodyLarge
        .merge(typography)
        .copyWith(color: ink ?? c.onSurface);
    return ExpressiveSurface(
      componentStyle: visual,
      shape: t.shapes.none,
      color: expressiveTransparent,
      padding: EdgeInsets.zero,
      clipBehavior: Clip.none,
      child: RawPartsMeter(
        parts: [
          for (final (i, part) in given.indexed)
            RawMeterPart(
              part.label,
              part.value,
              color: part.color ?? expressivePartColor(c, i),
            ),
        ],
        total: meter.total,
        freeLabel: meter.freeLabel,
        formatValue: meter.format,
        onActivePartChanged: meter.onActivePartChanged,
        semanticLabel:
            meter.semanticLabel ?? expressiveChildText(meter.label) ?? '',
        motion: expressiveMotionOf(context, ExpressiveMotionKey.fastSpatial),
        builder: (context, details) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (meter.valueLabel case final said?)
              _MeterHead(
                label: meter.label,
                labelStyle: nameStyle,
                amount: said,
                amountStyle: t.type.labelLarge
                    .merge(typography)
                    .copyWith(color: ink ?? c.onSurfaceVariant),
              )
            else
              expressiveTextChild(meter.label, style: nameStyle),
            const SizedBox(height: ExpressiveSpacing.s4),
            RawPartsMeterBar(
              child: SizedBox(height: _picked, child: _bar(context, details)),
            ),
            if (meter.legend)
              Wrap(
                spacing: ExpressiveSpacing.s4,
                children: [
                  for (var i = 0; i < details.parts.length; i++)
                    _entry(context, details, i),
                  if (details.free != null)
                    _entry(context, details, details.parts.length),
                ],
              ),
            if (meter.note case final note?) ...[
              const SizedBox(height: ExpressiveSpacing.s4),
              expressiveTextChild(
                note,
                style: t.type.bodySmall
                    .merge(typography)
                    .copyWith(color: ink ?? c.onSurfaceVariant),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _bar(BuildContext context, RawPartsMeterDetails details) {
    final t = context.expressiveTheme;
    final active = details.active;
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth;
        final pieces = <(int?, double, double, Color)>[];
        var from = 0.0;
        for (final (i, part) in details.parts.indexed) {
          if (part.share <= 0) continue;
          final start = math.max(from, part.start * width);
          final end = math.max(
            start + _least,
            math.min((part.start + part.share) * width - _gap, width),
          );
          from = end + _gap;
          pieces.add((i, start, end, part.color!));
        }
        // What is free, or only empty, is the track after them.
        if (width - from > _least) {
          pieces.add((
            details.free == null ? null : details.parts.length,
            from,
            width,
            t.colors.secondaryContainer,
          ));
        }
        return Stack(
          clipBehavior: Clip.none,
          children: [
            for (final (n, (index, start, end, color)) in pieces.indexed)
              PositionedDirectional(
                key: ValueKey(index ?? -1),
                start: start,
                width: math.max(0, end - start),
                top: 0,
                bottom: 0,
                child: ExpressiveSpringValue(
                  value: active != null && active == index ? 1 : 0,
                  motion: ExpressiveMotionKey.fastSpatial,
                  builder: (context, up, _) => ExpressiveSpringValue(
                    value: active == null || active == index ? 1 : .38,
                    motion: ExpressiveMotionKey.fastEffects,
                    builder: (context, shown, _) => Center(
                      child: Opacity(
                        opacity: shown.clamp(0.0, 1.0),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadiusDirectional.horizontal(
                              start: Radius.circular(
                                n == 0 ? _track / 2 : _inner,
                              ),
                              end: Radius.circular(
                                n == pieces.length - 1 ? _track / 2 : _inner,
                              ),
                            ),
                          ),
                          child: SizedBox(
                            width: double.infinity,
                            height: _track + (_picked - _track) * up,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  // A part's sample, name and amount under the bar: a chip, chosen while the
  // part is.
  Widget _entry(BuildContext context, RawPartsMeterDetails details, int i) {
    final t = context.expressiveTheme;
    final c = t.colors;
    final free = i == details.parts.length;
    final part = free ? details.free! : details.parts[i];
    final picked = details.active == i;
    final sample = MediaQuery.textScalerOf(context).scale(12);
    final ink = picked ? c.onSecondaryContainer : c.onSurface;
    return RawPartsMeterItem(
      index: i,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: RawTapTargets.of(context).sizeOn().height,
        ),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: ExpressiveStateContainer(
            states: {
              if (picked && details.states.contains(WidgetState.focused))
                WidgetState.focused,
            },
            shape: t.shapes.small,
            color: picked
                ? c.secondaryContainer
                : c.secondaryContainer.withAlpha(0),
            contentColor: ink,
            padding: const EdgeInsets.symmetric(
              horizontal: ExpressiveSpacing.s8,
              vertical: ExpressiveSpacing.s6,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: ExpressiveSpacing.s8,
              children: [
                Container(
                  width: sample,
                  height: sample,
                  decoration: ShapeDecoration(
                    color: free ? c.secondaryContainer : part.color,
                    shape: CircleBorder(
                      side: free
                          ? BorderSide(color: c.outline)
                          : BorderSide.none,
                    ),
                  ),
                ),
                Flexible(
                  child: Wrap(
                    spacing: ExpressiveSpacing.s8,
                    children: [
                      Text(
                        part.label,
                        style: t.type.labelLarge.copyWith(color: ink),
                      ),
                      Text(
                        part.valueText,
                        style: t.type.labelLarge.copyWith(
                          color: picked ? ink : c.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ExpressiveLinearProgressState
    extends _ProgressState<ExpressiveLinearProgressIndicator> {
  final _LinearWavyCache _cache = _LinearWavyCache();

  @override
  double? get value => widget.value;

  @override
  bool get wavy => widget.wavy;

  @override
  Widget build(BuildContext context) {
    _followReduceMotion();
    final t = context.expressiveTheme;
    final visual = t.progressIndicatorTheme.layeredUnder(widget.style);
    const states = <WidgetState>{};
    final color =
        visual.foregroundColor?.resolve(states) ??
        widget.color ??
        t.colors.role(ExpressiveProgressIndicatorTokens.activeIndicatorColor);
    final track =
        widget.trackColor ??
        t.colors.role(ExpressiveProgressIndicatorTokens.trackColor);
    final height = widget.wavy
        ? ExpressiveLinearProgressIndicatorTokens.waveHeight
        : ExpressiveLinearProgressIndicatorTokens.height;
    final direction = Directionality.of(context);
    return ExpressiveSurface(
      componentStyle: visual,
      clipBehavior: Clip.none,
      shape: t.shapes.none,
      color: expressiveTransparent,
      padding: EdgeInsets.zero,
      child: _VerticalSemanticsBounds(
        child: _semantics(
          context,
          value: widget.value,
          label: widget.semanticLabel,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = widget.expand && constraints.hasBoundedWidth
                  ? constraints.maxWidth
                  : math.min(
                      ExpressiveProgressIndicatorBehavior.linearWidth,
                      constraints.maxWidth,
                    );
              // Its own layer: an indeterminate or wavy bar repaints every
              // frame for as long as it shows, and nothing around it should.
              return RepaintBoundary(
                child: ClipRect(
                  child: CustomPaint(
                    size: Size(width, height),
                    painter: widget.wavy
                        ? _LinearWavyPainter(
                            clock: clock,
                            cache: _cache,
                            value: widget.value,
                            color: color,
                            trackColor: track,
                            direction: direction,
                          )
                        : _LinearPainter(
                            clock: clock,
                            value: widget.value,
                            color: color,
                            trackColor: track,
                            direction: direction,
                          ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Draws a bar.
class _LinearPainter extends CustomPainter {
  _LinearPainter({
    required this.clock,
    required this.value,
    required this.color,
    required this.trackColor,
    required this.direction,
  }) : super(repaint: clock);

  final _Clock clock;
  final double? value;
  final Color color;
  final Color trackColor;
  final TextDirection direction;

  void _line(Canvas canvas, Size size, double from, double to, Paint paint) {
    final width = size.width;
    final y = size.height / 2;
    final ltr = direction == TextDirection.ltr;
    final start = (ltr ? from : 1 - to) * width;
    final end = (ltr ? to : 1 - from) * width;
    final cap = paint.strokeWidth / 2;
    if ((to - from).abs() > 0) {
      canvas.drawLine(
        Offset(start.clamp(cap, width - cap), y),
        Offset(end.clamp(cap, width - cap), y),
        paint,
      );
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.height;
    final active = _stroke(color, stroke)..strokeCap = StrokeCap.round;
    final track = _stroke(trackColor, stroke)..strokeCap = StrokeCap.round;
    // Round caps: the gap grows by the stroke (Compose's adjustedGapSize).
    final gap =
        (ExpressiveLinearProgressIndicatorTokens.trackActiveSpace + stroke) /
        size.width;
    final v = value;
    if (v != null) {
      final p = v.clamp(0.0, 1.0);
      final trackStart = p + math.min(p, gap);
      if (trackStart <= 1) _line(canvas, size, trackStart, 1, track);
      _line(canvas, size, 0, p, active);
      _stop(canvas, size);
      return;
    }
    final ends = _linearIndeterminateEnds(clock.elapsed);
    final firstHead = ends[0];
    final firstTail = ends[1];
    final secondHead = ends[2];
    final secondTail = ends[3];
    if (firstHead < 1 - gap) {
      _line(canvas, size, firstHead > 0 ? firstHead + gap : 0, 1, track);
    }
    if (firstHead - firstTail > 0) {
      _line(canvas, size, firstTail, firstHead, active);
    }
    if (firstTail > gap) {
      final start = secondHead > 0 ? secondHead + gap : 0.0;
      final end = firstTail < 1 ? firstTail - gap : 1.0;
      _line(canvas, size, start, end, track);
    }
    if (secondHead - secondTail > 0) {
      _line(canvas, size, secondTail, secondHead, active);
    }
    if (secondTail > gap) {
      _line(canvas, size, 0, secondTail < 1 ? secondTail - gap : 1, track);
    }
  }

  /// Draws the dot at the end of the bar.
  void _stop(Canvas canvas, Size size) {
    final stop = math.min(
      ExpressiveLinearProgressIndicatorTokens.stopSize,
      size.height,
    );
    final offset = math.min(
      (size.height - stop) / 2,
      ExpressiveProgressIndicatorBehavior.stopTrailingSpace,
    );
    final radius = stop / 2;
    final x = size.width - radius - offset;
    final y = size.height / 2;
    canvas.drawCircle(
      Offset(direction == TextDirection.ltr ? x : size.width - x, y),
      radius,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_LinearPainter old) =>
      old.value != value ||
      old.color != color ||
      old.trackColor != trackColor ||
      old.direction != direction;
}

/// Keeps the wave of a bar until its size changes.
class _LinearWavyCache {
  Size? _size;
  bool? _waved;
  double? _wavelength;
  PathMetric? _metric;
  double _scale = 1;

  void update(Size size, double amplitude, double stroke, double wavelength) {
    final waved = amplitude != 0;
    if (_size == size && _waved == waved && _wavelength == wavelength) return;
    _size = size;
    _waved = waved;
    _wavelength = wavelength;
    final path = Path()..moveTo(0, 0);
    if (!waved) {
      path.lineTo(size.width, 0);
    } else {
      final half = wavelength / 2;
      var anchorX = half;
      var controlX = half / 2;
      var controlY = size.height - stroke;
      final end = size.width + wavelength * 2;
      while (anchorX <= end) {
        path.quadraticBezierTo(controlX, controlY, anchorX, 0);
        anchorX += half;
        controlX += half;
        controlY = -controlY;
      }
    }
    final baseline = size.height / 2;
    final full = path.shift(Offset(0, baseline));
    _metric = full.computeMetrics().first;
    _scale = _metric!.length / (full.getBounds().width + 0.00000001);
  }

  Path segment(double from, double to) =>
      _metric!.extractPath(from * _scale, to * _scale);
}

/// Draws a bar with a wave.
class _LinearWavyPainter extends CustomPainter {
  _LinearWavyPainter({
    required this.clock,
    required this.cache,
    required this.value,
    required this.color,
    required this.trackColor,
    required this.direction,
  }) : super(repaint: clock);

  final _Clock clock;
  final _LinearWavyCache cache;
  final double? value;
  final Color color;
  final Color trackColor;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = ExpressiveLinearProgressIndicatorTokens.activeThickness;
    const trackStroke = ExpressiveLinearProgressIndicatorTokens.trackThickness;
    final amplitude = clock.amplitude.clamp(0.0, 1.0);
    final v = value;
    final wavelength = v == null
        ? ExpressiveLinearProgressIndicatorTokens
              .indeterminateActiveWaveWavelength
        : ExpressiveLinearProgressIndicatorTokens.activeWaveWavelength;
    cache.update(size, amplitude, stroke, wavelength);
    // One wavelength per second (waveSpeed = wavelength).
    final offset = amplitude > 0
        ? (clock.elapsed.inMicroseconds % Duration.microsecondsPerSecond) /
              Duration.microsecondsPerSecond
        : 0.0;
    final List<double> fractions;
    if (v == null) {
      final e = _linearIndeterminateEnds(clock.elapsed);
      // (start, end) pairs: each line's tail, then its head.
      fractions = <double>[e[1], e[0], e[3], e[2]];
    } else {
      fractions = <double>[0, v.clamp(0.0, 1.0)];
    }
    final width = size.width;
    final half = size.height / 2;
    final cap = math.max(stroke / 2, trackStroke / 2);
    double gap = ExpressiveLinearProgressIndicatorTokens.trackActiveSpace;
    var visible = false;
    var nextEnd = width - cap;
    final trackPath = Path()..moveTo(nextEnd, half);
    final active = <Path>[];
    for (var i = 0; i < fractions.length ~/ 2; i++) {
      final tail = fractions[i * 2] * width;
      final head = fractions[i * 2 + 1] * width;
      if (i == 0) {
        gap = head < cap
            ? 0
            : math.min(
                head - cap,
                ExpressiveLinearProgressIndicatorTokens.trackActiveSpace,
              );
        visible = head >= cap;
      }
      final adjustedHead = head.clamp(cap, width - cap);
      final adjustedTail = tail.clamp(cap, width - cap);
      if ((fractions[i * 2 + 1] - fractions[i * 2]).abs() > 0) {
        final shift = amplitude != 0 ? offset * wavelength : 0.0;
        final matrix = Matrix4.identity()
          ..translateByDouble(-shift, (1 - amplitude) * half, 0, 1)
          ..scaleByDouble(1, amplitude == 0 ? 1 : amplitude, 1, 1);
        active.add(
          cache
              .segment(adjustedTail + shift, adjustedHead + shift)
              .transform(matrix.storage),
        );
      }
      final spacing = visible ? gap + cap * 2 : gap;
      if (nextEnd > adjustedHead + spacing) {
        trackPath.lineTo(math.max(cap, adjustedHead + spacing), half);
      }
      if (head > tail) {
        nextEnd = math.max(cap, adjustedTail - spacing);
        trackPath.moveTo(nextEnd, half);
      }
    }
    if (nextEnd > cap) trackPath.lineTo(cap, half);

    canvas.save();
    if (direction == TextDirection.rtl) {
      canvas
        ..translate(size.width, size.height)
        ..rotate(math.pi);
    }
    canvas.drawPath(
      trackPath,
      _stroke(trackColor, trackStroke)..strokeCap = StrokeCap.round,
    );
    final paint = _stroke(color, stroke)..strokeCap = StrokeCap.round;
    for (final path in active) {
      canvas.drawPath(path, paint);
    }
    if (v != null) _stop(canvas, size, fractions[1], cap, trackStroke);
    canvas.restore();
  }

  /// Draws the dot at the end, which gets smaller when the wave reaches it.
  void _stop(
    Canvas canvas,
    Size size,
    double end,
    double insets,
    double trackStroke,
  ) {
    double stop = math.min(
      trackStroke,
      ExpressiveLinearProgressIndicatorTokens.stopSize,
    );
    final inset = stop == trackStroke ? 0.0 : trackStroke / 4;
    var x = size.width - stop - inset;
    final progressX = size.width * end + insets;
    if (x <= progressX) {
      stop = math.max(0, stop - (progressX - x));
      x = progressX;
    }
    if (stop > 0) {
      final radius = stop / 2;
      final y = size.height / 2;
      canvas.drawCircle(Offset(x + radius, y), radius, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_LinearWavyPainter old) =>
      old.value != value ||
      old.color != color ||
      old.trackColor != trackColor ||
      old.direction != direction;
}

// ---------------------------------------------------------------------------
// Circular
// ---------------------------------------------------------------------------

/// A ring that turns while something loads. With a [value] it shows how much is
/// done.
///
/// ```dart
/// ExpressiveCircularProgressIndicator(semanticLabel: 'Syncing')
/// ```
class ExpressiveCircularProgressIndicator extends StatefulWidget {
  /// A ring that shows [value].
  const ExpressiveCircularProgressIndicator({
    this.value,
    this.wavy = false,
    this.color,
    this.trackColor,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// Its style, over [ExpressiveThemeData.progressIndicatorTheme].
  ///
  /// Uses `foregroundColor` for the ring and `iconSize` for its size.
  final ExpressiveComponentThemeData? style;

  /// How much is done, from 0 to 1; null when that isn't known.
  final double? value;

  /// Whether it is a wave.
  final bool wavy;

  /// The colour; the theme's when null.
  final Color? color;

  /// The colour of what isn't done yet; the theme's when null.
  final Color? trackColor;

  /// The name for a screen reader.
  final String? semanticLabel;

  @override
  State<ExpressiveCircularProgressIndicator> createState() =>
      _ExpressiveCircularProgressState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('value', value, defaultValue: null))
      ..add(FlagProperty('wavy', value: wavy, ifTrue: 'wavy'))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(ColorProperty('trackColor', trackColor, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

class _ExpressiveCircularProgressState
    extends _ProgressState<ExpressiveCircularProgressIndicator> {
  final _CircularWavyCache _cache = _CircularWavyCache();

  @override
  double? get value => widget.value;

  @override
  bool get wavy => widget.wavy;

  @override
  Widget build(BuildContext context) {
    _followReduceMotion();
    final t = context.expressiveTheme;
    final visual = t.progressIndicatorTheme.layeredUnder(widget.style);
    const states = <WidgetState>{};
    final color =
        visual.foregroundColor?.resolve(states) ??
        widget.color ??
        t.colors.role(ExpressiveProgressIndicatorTokens.activeIndicatorColor);
    final track =
        widget.trackColor ??
        (widget.value == null && !widget.wavy
            ? null
            : t.colors.role(ExpressiveProgressIndicatorTokens.trackColor));
    final side =
        visual.iconSize?.resolve(states) ??
        (widget.wavy
            ? ExpressiveCircularProgressIndicatorTokens.waveSize
            : ExpressiveCircularProgressIndicatorTokens.size);
    return ExpressiveSurface(
      componentStyle: visual,
      clipBehavior: visual.outlineIn(t, states) == null
          ? Clip.none
          : Clip.antiAlias,
      shape: t.shapes.none,
      color: expressiveTransparent,
      padding: EdgeInsets.zero,
      child: _semantics(
        context,
        value: widget.value,
        label: widget.semanticLabel,
        // Its own layer: a spinning or wavy ring repaints every frame.
        child: RepaintBoundary(
          child: CustomPaint(
            size: Size.square(side),
            painter: widget.wavy
                ? _CircularWavyPainter(
                    clock: clock,
                    cache: _cache,
                    value: widget.value,
                    color: color,
                    trackColor: track,
                  )
                : _CircularPainter(
                    clock: clock,
                    value: widget.value,
                    color: color,
                    trackColor: track,
                  ),
          ),
        ),
      ),
    );
  }
}

double _radians(double degrees) => degrees * math.pi / 180;

/// Draws a ring.
class _CircularPainter extends CustomPainter {
  _CircularPainter({
    required this.clock,
    required this.value,
    required this.color,
    required this.trackColor,
  }) : super(repaint: clock);

  final _Clock clock;
  final double? value;
  final Color color;
  final Color? trackColor;

  Paint _arcStroke(Color color, double width) =>
      _stroke(color, width)..strokeCap = StrokeCap.round;

  void _arc(Canvas canvas, Size size, double start, double sweep, Paint p) {
    final inset = p.strokeWidth / 2;
    final side = size.width - p.strokeWidth;
    canvas.drawArc(
      Offset(inset, inset) & Size.square(side),
      _radians(start),
      _radians(sweep),
      false,
      p,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = ExpressiveCircularProgressIndicatorTokens.trackThickness;
    final active = _arcStroke(color, stroke);
    final track = trackColor;
    // Round caps: the gap grows by the stroke, as a sweep of the circle.
    final gapSweep =
        (ExpressiveCircularProgressIndicatorTokens.trackActiveSpace + stroke) /
        (math.pi * size.width) *
        360;
    final v = value;
    if (v != null) {
      final sweep = v.clamp(0.0, 1.0) * 360;
      const start = 270.0;
      final gap = math.min(sweep, gapSweep);
      if (track != null) {
        _arc(
          canvas,
          size,
          start + sweep + gap,
          360 - sweep - gap * 2,
          _arcStroke(track, stroke),
        );
      }
      if (sweep > 0) _arc(canvas, size, start, sweep, active);
      return;
    }
    final state = _circularIndeterminateState(clock.elapsed);
    final sweep = state.sweep * 360;
    final gap = math.min(sweep, gapSweep);
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..rotate(_radians(state.rotation))
      ..translate(-size.width / 2, -size.height / 2);
    if (track != null) {
      _arc(
        canvas,
        size,
        sweep + gap,
        360 - sweep - gap * 2,
        _arcStroke(track, stroke),
      );
    }
    _arc(canvas, size, 0, sweep, active);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CircularPainter old) =>
      old.value != value || old.color != color || old.trackColor != trackColor;
}

/// Keeps the wave of a ring until its size changes.
class _CircularWavyCache {
  Size? _size;
  int _vertices = 0;
  ExpressiveRoundedPolygon? _circle;
  ExpressivePolygonMorph? _morph;
  double? _amplitude;
  PathMetric? _progress;
  PathMetric? _track;
  Rect _bounds = Rect.zero;

  int get vertices => _vertices;

  void update(Size size, double amplitude, double stroke) {
    if (_size != size) {
      final r = size.shortestSide / 2 - stroke / 2;
      final count = math.max(
        ExpressiveWavyProgressIndicatorBehavior.circularMinVertexCount.toInt(),
        (2 *
                math.pi *
                r /
                ExpressiveCircularProgressIndicatorTokens.activeWaveWavelength)
            .round(),
      );
      if (count != _vertices) {
        _vertices = count;
        _circle = ExpressiveRoundedPolygon.circle(numVertices: count)
            .normalized();
        final star = ExpressiveRoundedPolygon.star(
          numVerticesPerRadius: count,
          innerRadius: ExpressiveWavyProgressIndicatorBehavior.starInnerRadius,
          rounding: const ExpressiveCornerRounding(
            radius: ExpressiveWavyProgressIndicatorBehavior.starRounding,
            smoothing: ExpressiveWavyProgressIndicatorBehavior.starSmoothing,
          ),
          innerRounding: const ExpressiveCornerRounding(
            radius: ExpressiveWavyProgressIndicatorBehavior.starInnerRounding,
          ),
        ).normalized();
        _morph = ExpressivePolygonMorph(_circle!, star);
      }
      _size = size;
      _amplitude = null;
    }
    if (_amplitude == amplitude) return;
    _amplitude = amplitude;
    final scale = Matrix4.diagonal3Values(
      size.width - stroke,
      size.height - stroke,
      1,
    );
    Path place(Path p) {
      final scaled = p.transform(scale.storage);
      return scaled.shift(size.center(Offset.zero) - scaled.getBounds().center);
    }

    final progress = place(
      _pathFrom(_morph!.asCubics(amplitude), repeat: true),
    );
    _bounds = progress.getBounds();
    _progress = progress.computeMetrics(forceClosed: true).first;
    _track = place(_pathFrom(_circle!.cubics, repeat: false))
        .computeMetrics(forceClosed: true)
        .first;
  }

  /// Makes a path from curves, which begins at the top.
  static Path _pathFrom(
    List<ExpressiveShapeCubic> cubics, {
    required bool repeat,
  }) {
    final path = Path();
    for (var pass = 0; pass < (repeat ? 2 : 1); pass++) {
      for (var i = 0; i < cubics.length; i++) {
        final c = cubics[i];
        if (i == 0) {
          if (pass == 0) {
            path.moveTo(c.anchor0X, c.anchor0Y);
          } else {
            path.lineTo(c.anchor0X, c.anchor0Y);
          }
        }
        path.cubicTo(
          c.control0X,
          c.control0Y,
          c.control1X,
          c.control1Y,
          c.anchor1X,
          c.anchor1Y,
        );
      }
    }
    path.close();
    final first = cubics.first;
    const pivot = 0.5;
    final angle =
        math.atan2(first.anchor0Y - pivot, first.anchor0X - pivot) *
        180 /
        math.pi;
    return path.transform(Matrix4.rotationZ(_radians(270 - angle)).storage);
  }

  /// The part of the ring that is done.
  Path progress(double start, double end, double offset) {
    final lap = _progress!.length / 2;
    final shift = offset.clamp(0.0, 1.0) * lap;
    var path = _progress!.extractPath(start * lap + shift, end * lap + shift);
    final angle = offset * 360 % 360;
    if (angle != 0) {
      final c = _bounds.center;
      path = path
          .shift(-c)
          .transform(Matrix4.rotationZ(_radians(-angle)).storage)
          .shift(c);
    }
    return path;
  }

  /// The part of the ring that isn't done yet.
  Path track(double end, double gap, double cap) {
    final length = _track!.length;
    final stop = end * (_progress!.length / 2);
    final spacing = math.min(stop, cap) * 2 + math.min(stop, gap);
    return _track!.extractPath(end * length + spacing, length - spacing);
  }
}

/// Draws a ring with a wave.
class _CircularWavyPainter extends CustomPainter {
  _CircularWavyPainter({
    required this.clock,
    required this.cache,
    required this.value,
    required this.color,
    required this.trackColor,
  }) : super(repaint: clock);

  final _Clock clock;
  final _CircularWavyCache cache;
  final double? value;
  final Color color;
  final Color? trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = ExpressiveCircularProgressIndicatorTokens.activeThickness;
    const trackStroke =
        ExpressiveCircularProgressIndicatorTokens.trackThickness;
    final amplitude = clock.amplitude.clamp(0.0, 1.0);
    cache.update(size, amplitude, stroke);
    // One wavelength per second: a lap of the wave takes a second a vertex.
    final lap = Duration.microsecondsPerSecond * cache.vertices;
    final offset = amplitude > 0
        ? (clock.elapsed.inMicroseconds % lap) / lap
        : 0.0;
    final cap = math.max(stroke / 2, trackStroke / 2);
    final butt = StrokeCap.round;
    final v = value;
    final double end;
    var rotation = 0.0;
    if (v == null) {
      final state = _circularIndeterminateState(clock.elapsed);
      end = state.sweep;
      rotation =
          state.rotation +
          ExpressiveWavyProgressIndicatorBehavior.indeterminateRotationOffset;
    } else {
      end = v.clamp(0.0, 1.0);
    }
    canvas.save();
    if (rotation != 0) {
      canvas
        ..translate(size.width / 2, size.height / 2)
        ..rotate(_radians(rotation))
        ..translate(-size.width / 2, -size.height / 2);
    }
    final track = trackColor;
    if (track != null) {
      canvas.drawPath(
        cache.track(
          end,
          ExpressiveCircularProgressIndicatorTokens.trackActiveSpace,
          cap,
        ),
        _stroke(track, trackStroke)..strokeCap = butt,
      );
    }
    if (end > 0) {
      canvas.drawPath(
        cache.progress(0, end, offset),
        _stroke(color, stroke)..strokeCap = butt,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CircularWavyPainter old) =>
      old.value != value || old.color != color || old.trackColor != trackColor;
}

// ---------------------------------------------------------------------------
// Step indicator
// ---------------------------------------------------------------------------

/// How an [ExpressiveStepProgress] draws its steps.
enum ExpressiveStepProgressKind {
  /// Numbered markers joined by the progress track, labels beneath.
  numbered,

  /// One flat progress segment per step, gapped: a compact stepper.
  segmented,
}

/// A step indicator: where a flow is among [count] steps. Material 3 has none;
/// it is built from the progress tokens — the active and track colours, the
/// track's thickness, shape and gap.
///
/// Steps before [currentStep] are done (a check), [currentStep] is active, the
/// rest are to come; [currentStep] == [count] is every step done.
///
/// ```dart
/// ExpressiveStepProgress(count: 3, currentStep: 1, labels: ['Cart', 'Address', 'Pay'])
/// ```
class ExpressiveStepProgress extends StatelessWidget {
  /// A step indicator at [currentStep] of [count] steps.
  const ExpressiveStepProgress({
    required this.count,
    required this.currentStep,
    this.labels,
    this.labelBuilder,
    this.kind = ExpressiveStepProgressKind.numbered,
    this.style,
    super.key,
  }) : assert(currentStep >= 0 && currentStep <= count);

  /// The number of steps.
  final int count;

  /// The active step, from 0 (`count` when every step is done).
  final int currentStep;

  /// A label per step, or none; a step past the list's end has none.
  final List<String>? labels;

  /// Builds step `step`'s label (from 0), drawn in the label's type and
  /// colour; over [labels] when both are given. A [Text]'s text is read
  /// with the current step.
  final Widget Function(BuildContext context, int step)? labelBuilder;

  /// Numbered markers or flat segments.
  final ExpressiveStepProgressKind kind;

  /// State-dependent overrides for step markers and their labels.
  final ExpressiveComponentThemeData? style;

  @override
  Widget build(BuildContext context) {
    // No steps draw nothing.
    if (count <= 0) return const SizedBox.shrink();
    final t = context.expressiveTheme;
    final builder = labelBuilder;
    final named = labels != null || builder != null;
    Widget? given(int i) => builder?.call(context, i);
    String? words(int i) => builder != null
        ? expressiveChildText(given(i))
        : i < (labels?.length ?? 0)
        ? labels![i]
        : null;
    final visual = t.stepProgressTheme.layeredUnder(style);
    Set<WidgetState> states(int i) => <WidgetState>{
      if (i <= currentStep) WidgetState.selected,
    };
    final active = t.colors.role(
      ExpressiveProgressIndicatorTokens.activeIndicatorColor,
    );
    final track = t.colors.role(ExpressiveProgressIndicatorTokens.trackColor);
    final shape = t.shapes.of(ExpressiveProgressIndicatorTokens.trackShape);
    final strings = ExpressiveLocalizations.of(context);
    final label = currentStep < count
        ? strings.stepOf(currentStep + 1, count) +
              switch (words(currentStep)) {
                final name? => ': $name',
                null => '',
              }
        : strings.allStepsDone(count);
    Widget bar(bool reached) => ExpressiveSpringColor(
      value:
          visual.backgroundColor?.resolve(<WidgetState>{
            if (reached) WidgetState.selected,
          }) ??
          (reached ? active : track),
      motion: ExpressiveMotionKey.defaultEffects,
      builder: (context, color, _) => ExpressiveSurface(
        componentStyle: visual,
        states: <WidgetState>{if (reached) WidgetState.selected},
        shape: shape,
        color: color,
        child: const SizedBox(
          height: ExpressiveLinearProgressIndicatorTokens.trackThickness,
        ),
      ),
    );
    Widget name(int i, TextAlign align) {
      final style =
          (i == currentStep ? t.type.labelMediumEmphasized : t.type.labelMedium)
              .merge(visual.textStyle?.resolve(states(i)))
              .copyWith(
                color:
                    visual.foregroundColor?.resolve(states(i)) ??
                    (i <= currentStep
                        ? t.colors.onSurface
                        : t.colors.onSurfaceVariant),
              );
      final widget = given(i);
      if (widget != null) {
        return DefaultTextStyle.merge(
          style: style,
          textAlign: align,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          child: widget,
        );
      }
      return Text(
        words(i) ?? '',
        textAlign: align,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: style,
      );
    }

    if (kind == ExpressiveStepProgressKind.segmented) {
      // Each label starts under its own segment, as the segment it names.
      return Semantics(
        label: label,
        container: true,
        child: ExcludeSemantics(
          child: Row(
            spacing: ExpressiveLinearProgressIndicatorTokens.trackActiveSpace,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (var i = 0; i < count; i++)
                Expanded(
                  child: !named
                      ? bar(i <= currentStep)
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            bar(i <= currentStep),
                            const SizedBox(height: ExpressiveSpacing.s8),
                            name(i, TextAlign.start),
                          ],
                        ),
                ),
            ],
          ),
        ),
      );
    }
    final markers = <Widget>[];
    for (var i = 0; i < count; i++) {
      if (i > 0) {
        markers.add(
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal:
                    ExpressiveLinearProgressIndicatorTokens.trackActiveSpace,
              ),
              child: bar(i <= currentStep),
            ),
          ),
        );
      }
      markers.add(_StepMarker(index: i, current: currentStep, style: visual));
    }
    var minimumWidth =
        (count - 1) *
        ExpressiveLinearProgressIndicatorTokens.trackActiveSpace *
        2;
    for (var i = 0; i < count; i++) {
      final state = states(i);
      final border = visual.outlineIn(t, state);
      final inset =
          border
              ?.copyWith(
                side:
                    expressiveStyleSide(visual.side, state) ??
                    BorderSide.none.copyWith(
                      color: expressiveStyleOutline(visual.outline, state),
                      style:
                          expressiveStyleOutline(visual.outline, state) == null
                          ? null
                          : BorderStyle.solid,
                    ),
              )
              .dimensions
              .resolve(Directionality.of(context)) ??
          EdgeInsets.zero;
      final space =
          visual.padding?.resolve(state)?.resolve(Directionality.of(context)) ??
          EdgeInsets.zero;
      minimumWidth += math.max(
        visual.minimumSize?.resolve(state)?.width ?? 0,
        _stepExtent(t, visual, state) + inset.horizontal + space.horizontal,
      );
    }
    // One marker's width (the markers' share of the row's minimum).
    final markerExtent =
        (minimumWidth -
            (count - 1) *
                ExpressiveLinearProgressIndicatorTokens.trackActiveSpace *
                2) /
        count;
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: math.max(constraints.maxWidth, minimumWidth),
          child: Semantics(
            label: label,
            container: true,
            child: ExcludeSemantics(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(children: markers),
                  if (named) ...<Widget>[
                    const SizedBox(height: ExpressiveSpacing.s8),
                    // Each label centred under its marker, the first and
                    // last kept to the ends; never cut.
                    _StepLabels(
                      markerExtent: markerExtent,
                      textDirection: Directionality.of(context),
                      children: <Widget>[
                        for (var i = 0; i < count; i++)
                          name(i, TextAlign.center),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('count', count))
      ..add(IntProperty('currentStep', currentStep))
      ..add(IterableProperty<String>('labels', labels, defaultValue: null))
      ..add(
        ObjectFlagProperty<Widget Function(BuildContext, int)?>.has(
          'labelBuilder',
          labelBuilder,
        ),
      )
      ..add(
        EnumProperty<ExpressiveStepProgressKind>(
          'kind',
          kind,
          defaultValue: ExpressiveStepProgressKind.numbered,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// The numbered steps' names: each centred under its marker (the markers
/// spread evenly, the first and last at the row's ends), kept within the
/// row. When two names would meet (long names, large text), every name
/// prints smaller by one scale until they stand apart, rather than any
/// being cut.
class _StepLabels extends MultiChildRenderObjectWidget {
  const _StepLabels({
    required this.markerExtent,
    required this.textDirection,
    required super.children,
  });

  final double markerExtent;
  final TextDirection textDirection;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderStepLabels(markerExtent, textDirection);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderStepLabels renderObject,
  ) => renderObject
    ..markerExtent = markerExtent
    ..textDirection = textDirection;
}

class _StepLabelsParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderStepLabels extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _StepLabelsParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _StepLabelsParentData> {
  _RenderStepLabels(this._markerExtent, this._textDirection);

  /// The least space between two names.
  static const double _gap = ExpressiveSpacing.s8;

  double _markerExtent;
  set markerExtent(double value) {
    if (value == _markerExtent) return;
    _markerExtent = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  double _scale = 1;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _StepLabelsParentData) {
      child.parentData = _StepLabelsParentData();
    }
  }

  /// The names' starts from the start edge at [scale], or null when two
  /// would meet.
  List<double>? _starts(List<double> widths, double width, double scale) {
    final n = widths.length;
    final starts = <double>[];
    for (var i = 0; i < n; i++) {
      final centre = n == 1
          ? width / 2
          : _markerExtent / 2 + i * (width - _markerExtent) / (n - 1);
      final w = widths[i] * scale;
      final x = (centre - w / 2)
          .clamp(0.0, math.max(0.0, width - w))
          .toDouble();
      if (i > 0 && x < starts.last + widths[i - 1] * scale + _gap - 0.01) {
        return null;
      }
      starts.add(x);
    }
    return starts;
  }

  /// The largest scale at most 1 at which the names stand apart.
  double _fit(List<double> widths, double width) {
    if (_starts(widths, width, 1) != null) return 1;
    var low = 0.0;
    var high = 1.0;
    for (var k = 0; k < 16; k++) {
      final mid = (low + high) / 2;
      if (_starts(widths, width, mid) != null) {
        low = mid;
      } else {
        high = mid;
      }
    }
    return low;
  }

  Size _measure(
    BoxConstraints constraints,
    Size Function(RenderBox child) sizeOf,
    void Function(List<double> starts, List<double> widths, double scale)?
    place,
  ) {
    final sizes = [for (final child in getChildrenAsList()) sizeOf(child)];
    final width = constraints.maxWidth.isFinite
        ? constraints.maxWidth
        : sizes.fold<double>(0, (a, s) => a + s.width + _gap);
    final widths = [for (final s in sizes) s.width];
    final scale = _fit(widths, width);
    final starts =
        _starts(widths, width, scale) ??
        [for (var i = 0; i < widths.length; i++) 0.0];
    place?.call(starts, widths, scale);
    final height = sizes.fold<double>(0, (h, s) => math.max(h, s.height));
    return constraints.constrain(Size(width, height * scale));
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => _measure(
    constraints,
    (child) => child.getDryLayout(const BoxConstraints()),
    null,
  );

  @override
  void performLayout() {
    size = _measure(
      constraints,
      (child) {
        child.layout(const BoxConstraints(), parentUsesSize: true);
        return child.size;
      },
      (starts, widths, scale) {
        _scale = scale;
        final children = getChildrenAsList();
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : widths.fold<double>(0, (a, w) => a + w + _gap);
        for (var i = 0; i < children.length; i++) {
          final w = widths[i] * scale;
          final x = _textDirection == TextDirection.rtl
              ? width - starts[i] - w
              : starts[i];
          (children[i].parentData! as _StepLabelsParentData).offset = Offset(
            x,
            0,
          );
        }
      },
    );
  }

  @override
  double computeMinIntrinsicWidth(double height) => 0;

  @override
  double computeMaxIntrinsicWidth(double height) => getChildrenAsList()
      .fold<double>(0, (a, c) => a + c.getMaxIntrinsicWidth(height) + _gap);

  @override
  double computeMinIntrinsicHeight(double width) => getChildrenAsList()
      .fold<double>(0, (h, c) => math.max(h, c.getMinIntrinsicHeight(width)));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  void paint(PaintingContext context, Offset offset) {
    var child = firstChild;
    while (child != null) {
      final data = child.parentData! as _StepLabelsParentData;
      if (_scale == 1) {
        context.paintChild(child, offset + data.offset);
      } else {
        final at = offset + data.offset;
        final painted = child;
        context.pushTransform(
          needsCompositing,
          at,
          Matrix4.diagonal3Values(_scale, _scale, 1),
          (context, offset) => context.paintChild(painted, offset),
        );
      }
      child = data.nextSibling;
    }
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    final data = child.parentData! as _StepLabelsParentData;
    transform.multiply(
      Matrix4.translationValues(data.offset.dx, data.offset.dy, 0)
        ..scaleByDouble(_scale, _scale, 1, 1),
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      false;
}

/// One numbered marker: done (active, a check), current (active, its
/// number) or to come (the track's colour, its number).
class _StepMarker extends StatelessWidget {
  const _StepMarker({
    required this.index,
    required this.current,
    required this.style,
  });

  final int index;
  final int current;
  final ExpressiveComponentThemeData style;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final reached = index <= current;
    final states = <WidgetState>{if (reached) WidgetState.selected};
    final fill =
        style.backgroundColor?.resolve(states) ??
        (reached
            ? t.colors.role(
                ExpressiveProgressIndicatorTokens.activeIndicatorColor,
              )
            : t.colors.role(ExpressiveProgressIndicatorTokens.trackColor));
    final ink =
        style.foregroundColor?.resolve(states) ??
        (reached ? t.colors.onPrimary : t.colors.onSecondaryContainer);
    return ExpressiveSpringColor(
      value: fill,
      motion: ExpressiveMotionKey.defaultEffects,
      builder: (context, color, _) => ExpressiveSurface(
        componentStyle: style,
        states: states,
        shape: const CircleBorder(),
        color: color,
        child: SizedBox.square(
          dimension: _stepExtent(t, style, states),
          child: Center(
            child: index < current
                ? ExpressiveGlyph(
                    RawGlyph.check,
                    size:
                        style.iconSize?.resolve(states) ??
                        ExpressiveSpacing.s16,
                    color: ink,
                  )
                : Text(
                    RawWidgetsLocalizations.of(context)
                        .formatDecimal(index + 1),
                    textScaler: TextScaler.noScaling,
                    style: t.type.labelMedium
                        .merge(style.textStyle?.resolve(states))
                        .copyWith(color: ink),
                  ),
          ),
        ),
      ),
    );
  }
}

// The numbered mark grows with density and an explicitly sized glyph.
double _stepExtent(
  ExpressiveThemeData theme,
  ExpressiveComponentThemeData style,
  Set<WidgetState> states,
) => math.max(
  theme.density.width(ExpressiveSpacing.s24, minimum: ExpressiveSpacing.s24),
  style.iconSize?.resolve(states) ?? 0,
);
