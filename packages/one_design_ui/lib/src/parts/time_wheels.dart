import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import 'button.dart';
import 'common.dart';
import 'pickers.dart';
import 'segmented.dart';

/// Wheels for the hours, the minutes and AM or PM, with buttons to accept or
/// cancel.
class OneTimeWheels extends StatefulWidget {
  /// Wheels that start at [initialValue].
  const OneTimeWheels({
    super.key,
    required this.initialValue,
    required this.showSeconds,
    required this.alwaysUse24HourFormat,
    this.head,
    this.onChanged,
    required this.onCommit,
    required this.onCancel,
    this.style,
  });

  /// The time they start at; null takes that of the device.
  final RawTimeOfDay? initialValue;

  /// Whether there is a wheel for the seconds.
  final bool showSeconds;

  /// Whether there are 24 hours.
  final bool alwaysUse24HourFormat;

  /// What is over the wheels; null for nothing.
  final Widget? head;

  /// Called with each time that the wheels are turned to.
  final ValueChanged<RawTimeOfDay>? onChanged;

  /// Called with the time that was accepted.
  final ValueChanged<RawTimeOfDay> onCommit;

  /// Called when it is cancelled.
  final VoidCallback onCancel;

  /// The style of the buttons.
  final OneStyle? style;

  @override
  State<OneTimeWheels> createState() => _OneTimeWheelsState();
}

class _OneTimeWheelsState extends State<OneTimeWheels> {
  late RawTimeOfDay _time;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _time =
        widget.initialValue ?? RawTimeOfDay(hour: now.hour, minute: now.minute);
  }

  @override
  void didUpdateWidget(OneTimeWheels old) {
    super.didUpdateWidget(old);
    if (widget.initialValue case final given? when given != old.initialValue) {
      _time = given;
    }
  }

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final long = widget.alwaysUse24HourFormat;
    // Without the words that stand in quotes in some languages.
    final pattern = words
        .timeFieldPattern(alwaysUse24HourFormat: long)
        .replaceAll(RegExp("'[^']*'"), '');
    final periodAt = pattern.indexOf(RegExp('[abB]'));
    final halves = periodAt >= 0;
    // A time reads from the hours on in every direction; the words before or
    // after it change places.
    final periodFirst =
        (periodAt == 0) == (Directionality.of(context) == TextDirection.ltr);
    final wheels = <(OneWheelColumn, int, RawTimeOfDay Function(int row))>[
      (
        OneWheelColumn(
          semanticLabel: words.timePickerHourLabel,
          itemCount: halves ? 12 : 24,
          looping: true,
          itemLabel: (row) => words.formatHour(
            RawTimeOfDay(hour: row, minute: 0),
            alwaysUse24HourFormat: long,
          ),
        ),
        halves ? _time.hour % 12 : _time.hour,
        (row) => _time.replacing(hour: halves && _time.isPm ? row + 12 : row),
      ),
      (
        OneWheelColumn(
          semanticLabel: words.timePickerMinuteLabel,
          itemCount: 60,
          looping: true,
          itemLabel: (row) =>
              words.formatMinute(RawTimeOfDay(hour: 0, minute: row)),
        ),
        _time.minute,
        (row) => _time.replacing(minute: row),
      ),
      if (widget.showSeconds)
        (
          OneWheelColumn(
            semanticLabel: words.timeFieldSecondLabel,
            itemCount: 60,
            looping: true,
            itemLabel: (row) =>
                words.formatMinute(RawTimeOfDay(hour: 0, minute: row)),
          ),
          _time.second,
          (row) => _time.replacing(second: row),
        ),
    ];
    if (halves) {
      wheels.insert(periodFirst ? 0 : wheels.length, (
        OneWheelColumn(
          semanticLabel: words.timeFieldDayPeriodLabel,
          itemCount: 2,
          itemLabel: (row) => row == 0
              ? words.anteMeridiemAbbreviation
              : words.postMeridiemAbbreviation,
        ),
        _time.isPm ? 1 : 0,
        (row) => _time.replacing(hour: _time.hour % 12 + row * 12),
      ));
    }
    final size = MediaQuery.textScalerOf(context).scale(16) / 16;
    return SizedBox(
      // Two wheels are narrower than the buttons under them.
      width:
          math.max(104.0 * wheels.length, 248) *
          math.max(1, math.min(size, 1.3)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.head case final head?)
            Padding(padding: const EdgeInsets.only(bottom: 12), child: head),
          Directionality(
            textDirection: TextDirection.ltr,
            child: OneWheelPicker(
              semanticLabel: words.timePickerDialHelpText,
              visibleItemCount: 3,
              separator: (column) {
                final first = halves && periodFirst ? 1 : 0;
                final last = first + (widget.showSeconds ? 2 : 1);
                return column >= first && column < last ? ':' : null;
              },
              autofocus: true,
              columns: [for (final (column, _, _) in wheels) column],
              selection: [for (final (_, row, _) in wheels) row],
              onChanged: (next) {
                setState(() {
                  for (final (index, (_, row, turned)) in wheels.indexed) {
                    if (next[index] != row) _time = turned(next[index]);
                  }
                });
                widget.onChanged?.call(_time);
              },
            ),
          ),
          ?oneFoot([
            OneButton(
              onPressed: widget.onCancel,
              style: widget.style,
              child: Text(words.cancelButtonLabel),
            ),
            OneButton.primary(
              onPressed: () => widget.onCommit(_time),
              style: widget.style,
              child: Text(words.okButtonLabel),
            ),
          ], gap: 12),
        ],
      ),
    );
  }
}

/// Wheels for the two times of a range, one after the other.
class OneTimeRangeWheels extends StatefulWidget {
  /// Wheels that start at [initialValue].
  const OneTimeRangeWheels({
    super.key,
    required this.initialValue,
    required this.alwaysUse24HourFormat,
    required this.onCommit,
    required this.onCancel,
    this.style,
  });

  /// The range they start at; null takes the hour that comes.
  final RawTimeRange? initialValue;

  /// Whether the hours are from 0 to 23, without AM and PM.
  final bool alwaysUse24HourFormat;

  /// Called with the range that was accepted.
  final ValueChanged<RawTimeRange> onCommit;

  /// Called when it is cancelled.
  final VoidCallback onCancel;

  /// The style of the buttons.
  final OneStyle? style;

  @override
  State<OneTimeRangeWheels> createState() => _OneTimeRangeWheelsState();
}

class _OneTimeRangeWheelsState extends State<OneTimeRangeWheels> {
  late RawTimeRange _range;
  bool _isEnd = false;

  @override
  void initState() {
    super.initState();
    final next = DateTime.now().hour + 1;
    _range =
        widget.initialValue ??
        RawTimeRange(
          RawTimeOfDay(hour: next % 24, minute: 0),
          RawTimeOfDay(hour: (next + 1) % 24, minute: 0),
        );
  }

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final periods = RawPeriodWords.of(context);
    final long = widget.alwaysUse24HourFormat;
    String named(String name, RawTimeOfDay time) =>
        '$name ${words.formatTimeOfDay(time, alwaysUse24HourFormat: long)}';
    return OneTimeWheels(
      initialValue: _isEnd ? _range.end : _range.start,
      showSeconds: false,
      alwaysUse24HourFormat: long,
      head: OneSegmentedButton(
        expand: true,
        segments: [
          OneSegment(
            value: false,
            label: named(periods.startTimeLabel, _range.start),
          ),
          OneSegment(
            value: true,
            label: named(periods.endTimeLabel, _range.end),
          ),
        ],
        value: _isEnd,
        onChanged: (isEnd) => setState(() => _isEnd = isEnd),
      ),
      onChanged: (time) => setState(
        () => _range = _isEnd
            ? RawTimeRange(_range.start, time)
            : RawTimeRange(time, _range.end),
      ),
      onCommit: (_) => widget.onCommit(_range),
      onCancel: widget.onCancel,
      style: widget.style,
    );
  }
}
