/// Progress and measures: [RawProgress], how far work has gone (or that it
/// goes on), and [RawMeter], a reading on a known scale. Behaviour only:
/// the value, normalised; what a screen reader hears; when a progress shows.
/// A design system paints both through a builder.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/widgets.dart';

import 'internal/slider_track.dart';
import 'localizations.dart';

/// What a [RawProgress]'s builder paints from.
///
/// {@category Controls}
@immutable
class RawProgressDetails {
  /// A progress's details; the progress makes them.
  const RawProgressDetails({
    required this.value,
    required this.min,
    required this.max,
  });

  /// How far the work has gone, held between [min] and [max]; null while
  /// how far is unknown (indeterminate).
  final double? value;

  /// The value at the start.
  final double min;

  /// The value when the work is done.
  final double max;

  /// Whether how far the work has gone is unknown.
  bool get indeterminate => value == null;

  /// Where [value] stands, 0 at [min] to 1 at [max]; null while
  /// [indeterminate].
  double? get fraction {
    final v = value;
    return v == null ? null : rawSliderFraction(v, min, max);
  }
}

/// Paints a [RawProgress].
///
/// {@category Controls}
typedef RawProgressBuilder = Widget Function(
  BuildContext context,
  RawProgressDetails details,
);

/// How far some work has gone, or that it goes on.
///
/// ## Anatomy
///
/// [builder] paints it, a bar, a ring or cells, from the
/// [RawProgressDetails]: the [value] held between [min] and [max], its
/// fraction, and whether it is indeterminate ([value] null). The builder
/// owns its size and its motion (an indeterminate bar's sweep too).
///
/// ## States
///
/// Determinate with a [value]; indeterminate without one.
/// Shown or hidden: while [active], it shows once [delay] has passed (so
/// quick work flashes nothing); once shown, it stays at least
/// [minimumShow], even if the work ends sooner (so it doesn't blink). A
/// hidden progress builds nothing (keeping its room with [maintainSize])
/// and is not read.
///
/// ## Pointer and keyboard
///
/// None: it takes no input and no focus.
///
/// ## Screen reader
///
/// As Material's progress indicators: a progress bar
/// with [semanticLabel], its value a whole number from 0 to 100 (or
/// [semanticValue]); indeterminate, a loading spinner labelled
/// [semanticLabel]. A [semanticValue] that
/// isn't a number ("40%", "4 of 10 files") is heard as the value of a plain
/// node, since a progress bar's value is a number. Nothing the builder
/// paints is read.
///
/// For a reading on a scale that isn't work done (a disk's fill, a
/// battery), see [RawMeter].
///
/// ```dart
/// RawProgress(
///   value: 0.4,
///   semanticLabel: 'Upload',
///   builder: (context, details) => SizedBox(
///     height: 4,
///     child: FractionallySizedBox(
///       alignment: AlignmentDirectional.centerStart,
///       widthFactor: details.fraction ?? 0.3,
///       child: const ColoredBox(color: Color(0xFF2563EB)),
///     ),
///   ),
/// )
/// ```
///
/// {@category Controls}
class RawProgress extends StatefulWidget {
  /// A progress of [value] (null: indeterminate) painted by [builder].
  const RawProgress({
    required this.builder,
    this.value,
    this.min = 0,
    this.max = 1,
    this.active = true,
    this.delay = Duration.zero,
    this.minimumShow = Duration.zero,
    this.maintainSize = false,
    this.semanticLabel,
    this.semanticValue,
    super.key,
  }) : assert(min <= max, 'min passes max');

  /// Paints the progress.
  final RawProgressBuilder builder;

  /// How far the work has gone, from [min] to [max] (held between them, as
  /// Material's progress indicators hold theirs); null: unknown.
  final double? value;

  /// The value at the start.
  final double min;

  /// The value when the work is done.
  final double max;

  /// Whether the work goes on. While it does, the progress shows after
  /// [delay]; when it stops, the progress hides, once it has shown for
  /// [minimumShow].
  final bool active;

  /// How long the work goes on before the progress shows; zero: at once.
  final Duration delay;

  /// The least time the progress shows once it has shown; zero: it hides as
  /// soon as the work stops.
  final Duration minimumShow;

  /// Whether a hidden progress keeps its room, laid out but not painted or
  /// read, so nothing around it moves when it shows.
  final bool maintainSize;

  /// What a screen reader calls it, as Material's `semanticsLabel` (a
  /// spinner's is often the localized "Loading",
  /// [RawWidgetsLocalizations.loadingLabel]).
  final String? semanticLabel;

  /// What a screen reader hears as its value, as Material's
  /// `semanticsValue`; null: the fraction done as a whole number from 0 to
  /// 100 (nothing while indeterminate). Text rather than a number makes the
  /// node a plain value rather than a progress bar.
  final String? semanticValue;

  @override
  State<RawProgress> createState() => _RawProgressState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<RawProgressBuilder>.has('builder', builder))
      ..add(DoubleProperty('value', value, ifNull: 'indeterminate'))
      ..add(DoubleProperty('min', min, defaultValue: 0.0))
      ..add(DoubleProperty('max', max, defaultValue: 1.0))
      ..add(
        FlagProperty(
          'active',
          value: active,
          ifFalse: 'inactive',
          defaultValue: true,
        ),
      )
      ..add(
        DiagnosticsProperty<Duration>(
          'delay',
          delay,
          defaultValue: Duration.zero,
        ),
      )
      ..add(
        DiagnosticsProperty<Duration>(
          'minimumShow',
          minimumShow,
          defaultValue: Duration.zero,
        ),
      )
      ..add(
        FlagProperty(
          'maintainSize',
          value: maintainSize,
          ifTrue: 'maintainSize',
          defaultValue: false,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('semanticValue', semanticValue, defaultValue: null));
  }
}

class _RawProgressState extends State<RawProgress> {
  bool _shown = false;
  // Whether it has shown for its minimumShow.
  bool _heldLongEnough = true;
  Timer? _delayTimer;
  Timer? _holdTimer;

  @override
  void initState() {
    super.initState();
    if (widget.active) _begin();
  }

  @override
  void didUpdateWidget(RawProgress oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active == oldWidget.active) return;
    if (widget.active) {
      _begin();
    } else {
      _stop();
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _holdTimer?.cancel();
    super.dispose();
  }

  // The work starts (or starts again): show after the delay, unless it
  // still shows.
  void _begin() {
    if (_shown) return;
    _delayTimer?.cancel();
    if (widget.delay == Duration.zero) {
      _show();
    } else {
      _delayTimer = Timer(widget.delay, () {
        if (mounted && widget.active) setState(_show);
      });
    }
  }

  void _show() {
    _shown = true;
    _holdTimer?.cancel();
    _heldLongEnough = widget.minimumShow == Duration.zero;
    if (!_heldLongEnough) {
      _holdTimer = Timer(widget.minimumShow, () {
        if (!mounted) return;
        _heldLongEnough = true;
        if (!widget.active) setState(() => _shown = false);
      });
    }
  }

  // The work stops: never shown, it never will; shown long enough, it
  // hides; else it hides when its time is up.
  void _stop() {
    _delayTimer?.cancel();
    _delayTimer = null;
    if (_shown && _heldLongEnough) _shown = false;
  }

  @override
  Widget build(BuildContext context) {
    assert(!widget.delay.isNegative, 'delay is not negative');
    assert(!widget.minimumShow.isNegative, 'minimumShow is not negative');
    final value = widget.value?.clamp(widget.min, widget.max);
    final details = RawProgressDetails(
      value: value,
      min: widget.min,
      max: widget.max,
    );
    if (!_shown) {
      if (!widget.maintainSize) return const SizedBox.shrink();
      return Visibility(
        visible: false,
        maintainSize: true,
        maintainAnimation: true,
        maintainState: true,
        child: widget.builder(context, details),
      );
    }
    final determinate = value != null;
    final heard =
        widget.semanticValue ??
        (determinate ? '${(details.fraction! * 100).round()}' : null);
    // A progress bar's value is a number (Flutter asserts it, with its
    // range): words of the look's own make it a plain value.
    final bar = determinate && heard != null && num.tryParse(heard) != null;
    return Semantics(
      label: widget.semanticLabel,
      role: determinate
          ? (bar ? SemanticsRole.progressBar : null)
          : SemanticsRole.loadingSpinner,
      minValue: bar ? '0' : null,
      maxValue: bar ? '100' : null,
      value: heard,
      child: ExcludeSemantics(child: widget.builder(context, details)),
    );
  }
}

/// Which part of a [RawMeter]'s scale its value is in, as an HTML meter's
/// gauge regions.
///
/// {@category Controls}
enum RawMeterZone {
  /// The good part: by [RawMeter.optimum], below [RawMeter.low], above
  /// [RawMeter.high], or between the two.
  optimum,

  /// Next to the good part.
  suboptimal,

  /// The far side from the good part ("even less good").
  critical,
}

/// What a [RawMeter]'s builder paints from.
///
/// {@category Controls}
@immutable
class RawMeterDetails {
  /// A meter's details; the meter makes them.
  const RawMeterDetails({
    required this.value,
    required this.min,
    required this.max,
    required this.low,
    required this.high,
    required this.optimum,
  });

  /// The reading, held between [min] and [max].
  final double value;

  /// The scale's least value.
  final double min;

  /// The scale's greatest value.
  final double max;

  /// Where the low part of the scale ends, between [min] and [max] ([min]
  /// when none is given).
  final double low;

  /// Where the high part of the scale starts, between [low] and [max]
  /// ([max] when none is given).
  final double high;

  /// The best reading, between [min] and [max] (the middle when none is
  /// given).
  final double optimum;

  /// Where [value] stands, 0 at [min] to 1 at [max].
  double get fraction => rawSliderFraction(value, min, max);

  /// Where [low] stands, 0 to 1.
  double get lowFraction => rawSliderFraction(low, min, max);

  /// Where [high] stands, 0 to 1.
  double get highFraction => rawSliderFraction(high, min, max);

  /// Which part of the scale [value] is in, as a browser's meter decides
  /// it: with [optimum] between [low] and [high], the part between them is
  /// good and either end suboptimal; with [optimum] below [low], below
  /// [low] is good, up to [high] suboptimal and above it critical (and the
  /// same turned round with [optimum] above [high]).
  RawMeterZone get zone {
    if (low <= optimum && optimum <= high) {
      return low <= value && value <= high
          ? RawMeterZone.optimum
          : RawMeterZone.suboptimal;
    }
    if (optimum < low) {
      if (value < low) return RawMeterZone.optimum;
      if (value <= high) return RawMeterZone.suboptimal;
      return RawMeterZone.critical;
    }
    if (value > high) return RawMeterZone.optimum;
    if (value >= low) return RawMeterZone.suboptimal;
    return RawMeterZone.critical;
  }
}

/// Paints a [RawMeter].
///
/// {@category Controls}
typedef RawMeterBuilder = Widget Function(
  BuildContext context,
  RawMeterDetails details,
);

/// A reading on a known scale: a disk's fill, a battery's charge, a
/// password's strength, an HTML meter.
///
/// ## Anatomy
///
/// [builder] paints it, a bar, a gauge or segments, from the
/// [RawMeterDetails]: the [value] held between [min] and [max], its
/// fraction, the [low] and [high] marks and the [RawMeterZone] the value is
/// in, which the builder colours as it likes.
///
/// ## States
///
/// None but its zone: it takes no input and no focus.
///
/// ## Screen reader
///
/// One node with [semanticLabel] and the reading as a
/// whole percentage of the scale, localized (or [semanticValue], which a
/// meter whose scale isn't a share, "70 GB of 100", gives). Nothing the
/// builder paints is read.
///
/// For work under way see [RawProgress].
///
/// ```dart
/// RawMeter(
///   value: 0.7,
///   high: 0.9,
///   semanticLabel: 'Storage',
///   builder: (context, details) => SizedBox(
///     height: 8,
///     child: FractionallySizedBox(
///       alignment: AlignmentDirectional.centerStart,
///       widthFactor: details.fraction,
///       child: ColoredBox(
///         color: details.zone == RawMeterZone.optimum
///             ? const Color(0xFF16A34A)
///             : const Color(0xFFDC2626),
///       ),
///     ),
///   ),
/// )
/// ```
///
/// {@category Controls}
class RawMeter extends StatelessWidget {
  /// A meter reading [value] on a scale from [min] to [max].
  const RawMeter({
    required this.value,
    required this.builder,
    this.min = 0,
    this.max = 1,
    this.low,
    this.high,
    this.optimum,
    this.semanticLabel,
    this.semanticValue,
    super.key,
  }) : assert(min <= max, 'min passes max');

  /// The reading, from [min] to [max] (held between them, as a browser's
  /// meter holds its value).
  final double value;

  /// Paints the meter.
  final RawMeterBuilder builder;

  /// The scale's least value.
  final double min;

  /// The scale's greatest value.
  final double max;

  /// Where the low part of the scale ends; null: [min].
  final double? low;

  /// Where the high part of the scale starts; null: [max].
  final double? high;

  /// The best reading, which decides which part of the scale is good
  /// ([RawMeterDetails.zone]); null: the middle of the scale.
  final double? optimum;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// What a screen reader hears as its reading; null: the reading as a
  /// whole percentage of the scale.
  final String? semanticValue;

  @override
  Widget build(BuildContext context) {
    final lo = (low ?? min).clamp(min, max);
    final details = RawMeterDetails(
      value: value.clamp(min, max),
      min: min,
      max: max,
      low: lo,
      high: (high ?? max).clamp(lo, max),
      optimum: (optimum ?? (min + max) / 2).clamp(min, max),
    );
    return Semantics(
      label: semanticLabel,
      value:
          semanticValue ??
          RawWidgetsLocalizations.of(context).formatPercent(details.fraction),
      child: ExcludeSemantics(child: builder(context, details)),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(ObjectFlagProperty<RawMeterBuilder>.has('builder', builder))
      ..add(DoubleProperty('min', min, defaultValue: 0.0))
      ..add(DoubleProperty('max', max, defaultValue: 1.0))
      ..add(DoubleProperty('low', low, defaultValue: null))
      ..add(DoubleProperty('high', high, defaultValue: null))
      ..add(DoubleProperty('optimum', optimum, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('semanticValue', semanticValue, defaultValue: null));
  }
}
