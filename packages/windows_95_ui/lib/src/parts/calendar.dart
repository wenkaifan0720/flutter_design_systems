import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/dot_origin.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'month.dart';

/// A range of days, with its first and its last one.
///
/// {@category Forms}
@immutable
class Win95DateRange {
  /// The days from [start] to [end].
  const Win95DateRange({required this.start, required this.end});

  /// The first day.
  final DateTime start;

  /// The last day.
  final DateTime end;

  @override
  bool operator ==(Object other) =>
      other is Win95DateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'Win95DateRange($start, $end)';
}

/// A calendar to choose a day, or with [Win95Calendar.range] a range of days.
///
/// A press on the name of the month opens a menu with all months, and one on the
/// year two buttons to change it. With a mouse and a keyboard the chosen day
/// moves with the arrow keys and with the month.
///
/// For a field that opens a calendar, use a [Win95DateField].
///
/// ```dart
/// Win95Calendar(
///   selectedDate: due,
///   onDateChanged: (day) => setState(() => due = day),
/// )
/// ```
///
/// {@category Forms}
class Win95Calendar extends StatelessWidget {
  /// A calendar to choose one day.
  const Win95Calendar({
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
  const Win95Calendar.range({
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
  final Win95DateRange? selectedRange;

  /// Called with the range when both its days are chosen; null disables the
  /// calendar.
  final ValueChanged<Win95DateRange>? onRangeChanged;

  /// The first day that can be chosen; null for the year 1753.
  final DateTime? firstDate;

  /// The last day that can be chosen; null for the year 9999.
  final DateTime? lastDate;

  /// The day with a red ring; null for the device's date.
  final DateTime? currentDate;

  /// Whether a day can be chosen; null allows all.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The style of its days, over [Win95ThemeData.calendarStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `textStyle` and
  /// `mouseCursor`, the first three also for a day that is chosen.
  final Win95Style? style;

  final bool _isRange;

  @override
  Widget build(BuildContext context) {
    final c = Win95Theme.of(context).colors;
    return Win95Paint(
      painter: (canvas) => canvas
        ..rect(0, 0, canvas.width, canvas.height, c.field)
        ..edge(Win95Edge.field, c),
      child: Padding(
        padding: EdgeInsets.all(Win95Grid.of(context).size(2)),
        child: Builder(
          builder: (context) => Win95DotOrigin(
            control: context,
            child: Win95ChoosingMonth(
              isRange: _isRange,
              selected: selectedRange ?? selectedDate,
              enabled: (_isRange ? onRangeChanged : onDateChanged) != null,
              onMoved: onDateChanged,
              onPicked: (chosen) => switch (chosen) {
                final Win95DateRange range => onRangeChanged?.call(range),
                final DateTime day => onDateChanged?.call(day),
                _ => null,
              },
              firstDate: firstDate,
              lastDate: lastDate,
              currentDate: currentDate,
              selectableDayPredicate: selectableDayPredicate,
              autofocus: autofocus,
              style: style,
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
      ..add(
        DiagnosticsProperty<DateTime>(
          'selectedDate',
          selectedDate,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Win95DateRange>(
          'selectedRange',
          selectedRange,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'enabled',
          value: (_isRange ? onRangeChanged : onDateChanged) != null,
          ifFalse: 'disabled',
        ),
      )
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}

/// A [Win95Month] that holds its own controller.
class Win95ChoosingMonth extends StatefulWidget {
  /// A month with [selected], a [DateTime] or a [Win95DateRange].
  const Win95ChoosingMonth({
    super.key,
    required this.selected,
    required this.onPicked,
    required this.onMoved,
    this.isRange = false,
    this.enabled = true,
    this.isList = false,
    this.firstDate,
    this.lastDate,
    this.currentDate,
    this.selectableDayPredicate,
    this.autofocus = false,
    this.style,
  });

  /// What is chosen.
  final Object? selected;

  /// Called with the day or the range that was chosen.
  final ValueChanged<Object> onPicked;

  /// Called with the chosen day as the keys or the month move it.
  final ValueChanged<DateTime>? onMoved;

  /// Whether a range is chosen.
  final bool isRange;

  /// Whether anything can be chosen.
  final bool enabled;

  /// As [Win95Month.isList].
  final bool isList;

  /// The first day that can be chosen.
  final DateTime? firstDate;

  /// The last day that can be chosen.
  final DateTime? lastDate;

  /// Today.
  final DateTime? currentDate;

  /// Whether a day can be chosen.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style.
  final Win95Style? style;

  @override
  State<Win95ChoosingMonth> createState() => _Win95ChoosingMonthState();
}

class _Win95ChoosingMonthState extends State<Win95ChoosingMonth> {
  late Win95MonthController _controller = _make();

  Win95MonthController _make() => Win95MonthController(
    firstDate: widget.firstDate,
    lastDate: widget.lastDate,
    currentDate: widget.currentDate,
    mode: widget.isRange ? RawCalendarMode.range : RawCalendarMode.single,
    selectedDate: switch (widget.selected) {
      final DateTime day => day,
      _ => null,
    },
    selectedRange: switch (widget.selected) {
      Win95DateRange(:final start, :final end) => RawDateRange(start, end),
      _ => null,
    },
    selectable: (day) =>
        widget.enabled && (widget.selectableDayPredicate?.call(day) ?? true),
    onMoved: (day) => widget.onMoved?.call(day),
  );

  // What the controller has, as the widget is given it.
  Object? get _chosen {
    if (!widget.isRange) return _controller.selectedDate;
    final range = _controller.selectedRange;
    return range == null || range.end == null
        ? null
        : Win95DateRange(start: range.start, end: range.end!);
  }

  static Object? _days(Object? value) => switch (value) {
    final DateTime time => DateTime(time.year, time.month, time.day),
    Win95DateRange(:final start, :final end) => Win95DateRange(
      start: _days(start)! as DateTime,
      end: _days(end)! as DateTime,
    ),
    _ => value,
  };

  @override
  void didUpdateWidget(Win95ChoosingMonth old) {
    super.didUpdateWidget(old);
    final given = _days(widget.selected);
    if (widget.firstDate == old.firstDate &&
        widget.lastDate == old.lastDate &&
        widget.currentDate == old.currentDate &&
        widget.isRange == old.isRange &&
        (given == _days(old.selected) || given == _chosen)) {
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

  @override
  Widget build(BuildContext context) => Win95Month(
    controller: _controller,
    onPicked: (_) {
      if (_chosen case final chosen?) widget.onPicked(chosen);
    },
    isList: widget.isList,
    autofocus: widget.autofocus,
    style: widget.style,
  );
}
