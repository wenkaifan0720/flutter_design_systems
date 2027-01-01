import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import 'button.dart';
import 'calendar.dart' show HyperDayWidth;
import 'common.dart';
import 'pickers.dart';
import 'segmented.dart';

/// Wheels for the hours, the minutes and AM or PM, with buttons to accept or
/// cancel.
class HyperTimeWheels extends StatefulWidget {
  /// Wheels that start at [initialValue].
  const HyperTimeWheels({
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
  final HyperStyle? style;

  @override
  State<HyperTimeWheels> createState() => _HyperTimeWheelsState();
}

class _HyperTimeWheelsState extends State<HyperTimeWheels> {
  late RawTimeOfDay _time;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _time =
        widget.initialValue ?? RawTimeOfDay(hour: now.hour, minute: now.minute);
  }

  @override
  void didUpdateWidget(HyperTimeWheels old) {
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
    final wheels = <(HyperWheelColumn, int, RawTimeOfDay Function(int row))>[
      (
        HyperWheelColumn(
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
        HyperWheelColumn(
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
          HyperWheelColumn(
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
        HyperWheelColumn(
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
    // A time's own sign between its figures: "12:30", "12.30".
    final sign = RegExp('[hHkK]+([^a-zA-Z]+)m').firstMatch(pattern)?.group(1);
    final size = MediaQuery.textScalerOf(context).scale(16) / 16;
    return SizedBox(
      // Two wheels are narrower than the buttons under them.
      width: math.max(
        math.max(104.0 * wheels.length, 248) * math.max(1, math.min(size, 1.3)),
        HyperDayWidth.weekOf(context),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.head case final head?)
            Padding(padding: const EdgeInsets.only(bottom: 12), child: head),
          Directionality(
            textDirection: TextDirection.ltr,
            child: HyperWheelPicker(
              semanticLabel: words.timePickerDialHelpText,
              // A window that lies on its side has no room for more.
              visibleItemCount: MediaQuery.sizeOf(context).height < 560 ? 3 : 5,
              isLarge: true,
              autofocus: true,
              separators: [
                for (var i = 1; i < wheels.length; i++)
                  halves && (periodFirst ? i == 1 : i == wheels.length - 1)
                      ? null
                      : sign?.trim(),
              ],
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
          ?hyperFoot([
            HyperButton(
              onPressed: widget.onCancel,
              style: widget.style,
              child: Text(words.cancelButtonLabel),
            ),
            HyperButton.primary(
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
class HyperTimeRangeWheels extends StatefulWidget {
  /// Wheels that start at [initialValue].
  const HyperTimeRangeWheels({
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
  final HyperStyle? style;

  @override
  State<HyperTimeRangeWheels> createState() => _HyperTimeRangeWheelsState();
}

class _HyperTimeRangeWheelsState extends State<HyperTimeRangeWheels> {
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
    return HyperTimeWheels(
      initialValue: _isEnd ? _range.end : _range.start,
      showSeconds: false,
      alwaysUse24HourFormat: long,
      head: HyperSegmentedButton(
        expand: true,
        segments: [
          HyperSegment(
            value: false,
            label: named(periods.startTimeLabel, _range.start),
          ),
          HyperSegment(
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
