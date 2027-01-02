import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'month.dart';

/// A range of days, with its first and its last one.
///
/// {@category Forms}
@immutable
class MacOsXDateRange {
  /// The days from [start] to [end].
  const MacOsXDateRange({required this.start, required this.end});

  /// The first day.
  final DateTime start;

  /// The last day.
  final DateTime end;

  @override
  bool operator ==(Object other) =>
      other is MacOsXDateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'MacOsXDateRange($start, $end)';
}

/// A calendar to choose a day, or with [MacOsXCalendar.range] a range of
/// days.
///
/// With a mouse the month and the year have two little buttons each. With a
/// finger it is as wide as the space it gets, up to 420, and a swipe turns the
/// month.
///
/// For a field that opens a calendar, use a [MacOsXDateField].
///
/// ```dart
/// MacOsXCalendar(
///   selectedDate: due,
///   onDateChanged: (day) => setState(() => due = day),
/// )
/// ```
///
/// {@category Forms}
class MacOsXCalendar extends StatefulWidget {
  /// A calendar to choose one day.
  const MacOsXCalendar({
    super.key,
    required this.selectedDate,
    required this.onDateChanged,
    this.firstDate,
    this.lastDate,
    this.currentDate,
    this.selectableDayPredicate,
    this.autofocus = false,
    this.style,
  }) : selectedRange = null,
       onRangeChanged = null,
       _isRange = false;

  /// A calendar to choose a range, with a press on its first day and one on its
  /// last.
  const MacOsXCalendar.range({
    super.key,
    required this.selectedRange,
    required this.onRangeChanged,
    this.firstDate,
    this.lastDate,
    this.currentDate,
    this.selectableDayPredicate,
    this.autofocus = false,
    this.style,
  }) : selectedDate = null,
       onDateChanged = null,
       _isRange = true;

  /// The chosen day; null for none.
  final DateTime? selectedDate;

  /// Called with the new day; null disables the calendar.
  final ValueChanged<DateTime>? onDateChanged;

  /// The chosen range; null for none.
  final MacOsXDateRange? selectedRange;

  /// Called with the range when both its days are chosen; null disables the
  /// calendar.
  final ValueChanged<MacOsXDateRange>? onRangeChanged;

  /// The first day that can be chosen; null for the year 1900.
  final DateTime? firstDate;

  /// The last day that can be chosen; null for the year 2199.
  final DateTime? lastDate;

  /// Today, which is red; null for the device's date.
  final DateTime? currentDate;

  /// Whether a day can be chosen; null allows all.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// Whether it gets the focus when it appears.
  final bool autofocus;

  /// The style of its days, over [MacOsXThemeData.calendarStyle].
  ///
  /// Uses only `foregroundColor`, `textStyle` and `mouseCursor`.
  final MacOsXStyle? style;

  final bool _isRange;

  bool get _enabled => (_isRange ? onRangeChanged : onDateChanged) != null;

  @override
  State<MacOsXCalendar> createState() => _MacOsXCalendarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<DateTime>(
          'selectedDate',
          selectedDate,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOsXDateRange>(
          'selectedRange',
          selectedRange,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('enabled', value: _enabled, ifFalse: 'disabled'))
      ..add(
        DiagnosticsProperty<MacOsXStyle>('style', style, defaultValue: null),
      );
  }
}

class _MacOsXCalendarState extends State<MacOsXCalendar> {
  late MacOsXMonthController _controller = _make();

  MacOsXMonthController _make() {
    final range = widget.selectedRange;
    return MacOsXMonthController(
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
      currentDate: widget.currentDate,
      mode: widget._isRange ? RawCalendarMode.range : RawCalendarMode.single,
      selectedDate: widget.selectedDate,
      selectedRange: range == null
          ? null
          : RawDateRange(range.start, range.end),
      selectable: (day) =>
          widget._enabled && (widget.selectableDayPredicate?.call(day) ?? true),
    );
  }

  // What the calendar shows as chosen, and what the widget is given.
  (DateTime?, DateTime?) get _chosen => widget._isRange
      ? (
          _controller.selectedRange?.end == null
              ? null
              : _controller.selectedRange?.start,
          _controller.selectedRange?.end,
        )
      : (_controller.selectedDate, null);

  static (DateTime?, DateTime?) _givenTo(MacOsXCalendar widget) =>
      widget._isRange
      ? (_day(widget.selectedRange?.start), _day(widget.selectedRange?.end))
      : (_day(widget.selectedDate), null);

  static DateTime? _day(DateTime? time) =>
      time == null ? null : DateTime(time.year, time.month, time.day);

  @override
  void didUpdateWidget(MacOsXCalendar old) {
    super.didUpdateWidget(old);
    final given = _givenTo(widget);
    if (widget.firstDate == old.firstDate &&
        widget.lastDate == old.lastDate &&
        widget.currentDate == old.currentDate &&
        widget._isRange == old._isRange &&
        (given == _givenTo(old) || given == _chosen)) {
      return;
    }
    final before = _controller;
    _controller = _make();
    WidgetsBinding.instance.addPostFrameCallback((_) => before.dispose());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _picked(DateTime day) {
    if (!widget._isRange) return widget.onDateChanged?.call(day);
    if (_chosen case (final start?, final end?)) {
      widget.onRangeChanged?.call(MacOsXDateRange(start: start, end: end));
    }
  }

  @override
  Widget build(BuildContext context) => MacOsXMonth(
    controller: _controller,
    onPicked: _picked,
    autofocus: widget.autofocus,
    style: widget.style,
  );
}
