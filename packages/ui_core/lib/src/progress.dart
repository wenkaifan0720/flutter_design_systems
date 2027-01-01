/// [RawProgress] for work that goes on, and [RawMeter] for a value on a scale.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/widgets.dart';

import 'internal/decimal.dart' show heldBetween;
import 'internal/lost_values.dart';
import 'internal/slider_track.dart';
import 'internal/web_semantics.dart';
import 'localizations.dart';
import 'pressable.dart' show RawButton;
import 'value_semantics.dart';

/// What a [RawProgress]'s builder gets to draw it.
///
/// {@category Controls}
@immutable
class RawProgressDetails {
  /// Made by the [RawProgress].
  const RawProgressDetails({
    required this.value,
    required this.min,
    required this.max,
  });

  /// How far the work is, between [min] and [max]; null when that is unknown.
  final double? value;

  /// The value at the start.
  final double min;

  /// The value when the work is done.
  final double max;

  /// Whether it is unknown how far the work is.
  bool get indeterminate => value == null;

  /// How far the work is, from 0 to 1; null when that is unknown.
  double? get fraction {
    final v = value;
    return v == null ? null : rawSliderFraction(v, min, max);
  }
}

/// Builds a [RawProgress].
///
/// {@category Controls}
typedef RawProgressBuilder = Widget Function(
  BuildContext context,
  RawProgressDetails details,
);

/// Shows how far some work is, or with a null [value] only that it goes on.
///
/// [builder] draws it, such as a bar or a ring, and also moves it while the
/// value is null. Set [delay] so that it doesn't show for short work, and
/// [minimumShow] so that it doesn't disappear at once.
///
/// For a value that isn't work, such as the charge of a battery, use a
/// [RawMeter].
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
  /// A progress at [value], drawn by [builder].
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
    this.semanticHint,
    super.key,
  }) : assert(min <= max, 'min passes max');

  /// Builds the progress.
  final RawProgressBuilder builder;

  /// How far the work is, from [min] to [max]; null when that is unknown.
  final double? value;

  /// The value at the start.
  final double min;

  /// The value when the work is done.
  final double max;

  /// Whether the work goes on. When it becomes false, the progress hides.
  final bool active;

  /// How long the work must go on before the progress shows.
  final Duration delay;

  /// The shortest time the progress shows, also when the work ends sooner.
  final Duration minimumShow;

  /// Whether the progress keeps its space while it is hidden.
  final bool maintainSize;

  /// The name for a screen reader, such as
  /// [RawWidgetsLocalizations.loadingLabel].
  final String? semanticLabel;

  /// What a screen reader hears as the value; null says the percentage. With a
  /// text that isn't a number, such as "4 of 10 files", it no longer calls it a
  /// progress bar.
  final String? semanticValue;

  /// What a screen reader adds after the name and the value, such as "3 files
  /// left".
  final String? semanticHint;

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
      ..add(StringProperty('semanticValue', semanticValue, defaultValue: null))
      ..add(StringProperty('semanticHint', semanticHint, defaultValue: null));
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
    final given = widget.value;
    final value = given == null
        ? null
        : heldBetween(given, widget.min, widget.max);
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
    return RawProgressSemantics._everywhere(
      value: details.fraction,
      semanticLabel: widget.semanticLabel,
      semanticValue: widget.semanticValue,
      semanticHint: widget.semanticHint,
      child: ExcludeSemantics(child: widget.builder(context, details)),
    );
  }
}

/// Tells a screen reader the name of a progress bar or a ring that you draw
/// yourself, and how far the work is. In a browser it is a progress bar there
/// too; on a phone it is a text, such as "Upload, 40%".
///
/// A [RawProgress] has this already.
///
/// ```dart
/// const RawProgressSemantics(
///   value: 0.4,
///   semanticLabel: 'Upload',
///   child: SizedBox(
///     width: 80,
///     height: 4,
///     child: ColoredBox(color: Color(0xFF2563EB)),
///   ),
/// )
/// ```
///
/// {@category Controls}
class RawProgressSemantics extends StatefulWidget {
  /// Names [child], and says [value] as a percentage.
  const RawProgressSemantics({
    required this.child,
    this.value,
    this.semanticLabel,
    this.semanticValue,
    this.semanticHint,
    super.key,
  }) : _onPhones = false;

  // Has the role on phones too.
  const RawProgressSemantics._everywhere({
    required this.child,
    required this.value,
    required this.semanticLabel,
    required this.semanticValue,
    required this.semanticHint,
  }) : _onPhones = true;

  /// What shows the progress.
  final Widget child;

  /// How far the work is, from 0 to 1; null when that is unknown.
  final double? value;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// What a screen reader hears as the value; null says the percentage. With a
  /// text that isn't a number, such as "4 of 10 files", it isn't a progress bar
  /// in a browser.
  final String? semanticValue;

  /// What a screen reader adds after the name and the value.
  final String? semanticHint;

  final bool _onPhones;

  @override
  State<RawProgressSemantics> createState() => _RawProgressSemanticsState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value, ifNull: 'indeterminate'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('semanticValue', semanticValue, defaultValue: null))
      ..add(StringProperty('semanticHint', semanticHint, defaultValue: null));
  }
}

class _RawProgressSemanticsState extends State<RawProgressSemantics> {
  // Whether it is read as part of a button or a row. Its role would become the
  // role of the whole: a button with a bar in it would be a progress bar.
  bool _inAnother = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _inAnother = false;
    context.visitAncestorElements((element) {
      final above = element.widget;
      _inAnother = above is MergeSemantics || above is RawButton;
      return !_inAnother && above is! Overlay;
    });
  }

  @override
  Widget build(BuildContext context) {
    final web = RawWebSemantics.inBrowser;
    final value = widget.value?.clamp(0.0, 1.0);
    final words = widget.semanticValue;
    final said = value == null ? null : words ?? '${(value * 100).round()}';
    // Flutter asserts that a progress bar's value is a number, or one with a
    // percent sign. A browser takes only the number.
    final number = said == null || !said.endsWith('%')
        ? said
        : said.substring(0, said.length - 1);
    if ((web || widget._onPhones && !losesValues) &&
        !_inAnother &&
        number != null &&
        num.tryParse(number) != null) {
      RawWebSemantics.ensure();
      return Semantics(
        container: web,
        role: SemanticsRole.progressBar,
        label: widget.semanticLabel,
        minValue: '0',
        maxValue: '100',
        value: web ? number : said,
        hint: widget.semanticHint,
        child: widget.child,
      );
    }
    final heard = RawValueSemantics(
      label: widget.semanticLabel,
      value:
          words ??
          (value == null
              ? null
              : RawWidgetsLocalizations.of(context).formatPercent(value)),
      hint: widget.semanticHint,
      child: widget.child,
    );
    // The web engine gives a loading spinner's name to an element without a
    // role, where a screen reader may leave it out. A text is read.
    return widget._onPhones && !web && !_inAnother && value == null
        ? Semantics(role: SemanticsRole.loadingSpinner, child: heard)
        : heard;
  }
}

/// How good the value of a [RawMeter] is.
///
/// {@category Controls}
enum RawMeterZone {
  /// In the best part of the scale, the one with [RawMeter.optimum].
  optimum,

  /// Next to the best part of the scale.
  suboptimal,

  /// At the other end of the scale.
  critical,
}

/// What a [RawMeter]'s builder gets to draw it.
///
/// {@category Controls}
@immutable
class RawMeterDetails {
  /// Made by the [RawMeter].
  const RawMeterDetails({
    required this.value,
    required this.min,
    required this.max,
    required this.low,
    required this.high,
    required this.optimum,
  });

  /// The value, between [min] and [max].
  final double value;

  /// The start of the scale.
  final double min;

  /// The end of the scale.
  final double max;

  /// Where the low part of the scale ends; [min] when none is given.
  final double low;

  /// Where the high part of the scale starts; [max] when none is given.
  final double high;

  /// The best value; the middle of the scale when none is given.
  final double optimum;

  /// Where [value] is on the scale, from 0 to 1.
  double get fraction => rawSliderFraction(value, min, max);

  /// Where [low] is on the scale, from 0 to 1.
  double get lowFraction => rawSliderFraction(low, min, max);

  /// Where [high] is on the scale, from 0 to 1.
  double get highFraction => rawSliderFraction(high, min, max);

  /// How good the value is. The best part of the scale is the one with
  /// [optimum]: up to [low], from [low] to [high], or from [high] on.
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

/// Builds a [RawMeter].
///
/// {@category Controls}
typedef RawMeterBuilder = Widget Function(
  BuildContext context,
  RawMeterDetails details,
);

/// Shows a [value] on a scale, such as how full a disk is or how strong a
/// password is.
///
/// [low] and [high] divide the scale into three, and [optimum] says which of
/// them is best; [builder] gets the result as [RawMeterDetails.zone], to choose
/// a colour. For work that goes on, use a [RawProgress].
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
  /// A meter at [value], on a scale from [min] to [max].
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

  /// The value, which is limited to [min] and [max].
  final double value;

  /// Builds the meter.
  final RawMeterBuilder builder;

  /// The start of the scale.
  final double min;

  /// The end of the scale.
  final double max;

  /// Where the low part of the scale ends; null is [min].
  final double? low;

  /// Where the high part of the scale starts; null is [max].
  final double? high;

  /// The best value, which decides what is good ([RawMeterDetails.zone]); null
  /// is the middle of the scale.
  final double? optimum;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// What a screen reader hears as the value; null says the percentage of the
  /// scale.
  final String? semanticValue;

  @override
  Widget build(BuildContext context) {
    final lo = (low ?? min).clamp(min, max);
    final details = RawMeterDetails(
      value: heldBetween(value, min, max),
      min: min,
      max: max,
      low: lo,
      high: (high ?? max).clamp(lo, max),
      optimum: (optimum ?? (min + max) / 2).clamp(min, max),
    );
    return RawValueSemantics(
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
