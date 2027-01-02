import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/dot_origin.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'chip.dart';
import 'common.dart';
import 'list_surface.dart';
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
/// With another [unit] it is a whole week, month, quarter or year.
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
    this.unit = RawCalendarUnit.day,
    this.firstDate,
    this.lastDate,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.selectableDayPredicate,
    this.autofocus = false,
    this.style,
  }) : selectedRange = null,
       onRangeChanged = null,
       namedRanges = const [],
       _isRange = false;

  /// A calendar to choose a range, with a press on its first day and one on its
  /// last.
  const Win95Calendar.range({
    super.key,
    required this.selectedRange,
    required this.onRangeChanged,
    this.unit = RawCalendarUnit.day,
    this.firstDate,
    this.lastDate,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.selectableDayPredicate,
    this.namedRanges = const [],
    this.autofocus = false,
    this.style,
  }) : selectedDate = null,
       onDateChanged = null,
       _isRange = true;

  /// The chosen day; null for none.
  final DateTime? selectedDate;

  /// Called with the new day, or with the first one of a week, a month, a quarter
  /// or a year; null disables the calendar.
  final ValueChanged<DateTime>? onDateChanged;

  /// The chosen range; null for none.
  final Win95DateRange? selectedRange;

  /// Called with the range when both its days are chosen; null disables the
  /// calendar.
  final ValueChanged<Win95DateRange>? onRangeChanged;

  /// What is chosen: a day, or a whole week, month, quarter or year.
  final RawCalendarUnit unit;

  /// The first day that can be chosen; null for the year 1753.
  final DateTime? firstDate;

  /// The last day that can be chosen; null for the year 9999.
  final DateTime? lastDate;

  /// The day with a red ring; null for the device's date.
  final DateTime? currentDate;

  /// The first day of a week, such as [DateTime.monday]; null for the language's.
  final int? firstWeekday;

  /// Whether the weeks have their numbers; null for weeks from Monday on that are
  /// chosen whole.
  final bool? showWeekNumbers;

  /// Whether a day can be chosen; null allows all. With another [unit] it gets the
  /// first day.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// Ranges that one press chooses, such as the last 7 days, with a mouse in a
  /// list beside the month and with a finger above it.
  final List<RawNamedDateRange> namedRanges;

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
              unit: unit,
              firstDate: firstDate,
              lastDate: lastDate,
              currentDate: currentDate,
              firstWeekday: firstWeekday,
              showWeekNumbers: showWeekNumbers,
              selectableDayPredicate: selectableDayPredicate,
              namedRanges: namedRanges,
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
        EnumProperty<RawCalendarUnit>(
          'unit',
          unit,
          defaultValue: RawCalendarUnit.day,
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
    this.unit = RawCalendarUnit.day,
    this.firstDate,
    this.lastDate,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.selectableDayPredicate,
    this.namedRanges = const [],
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

  /// As [Win95Calendar.unit].
  final RawCalendarUnit unit;

  /// The first day that can be chosen.
  final DateTime? firstDate;

  /// The last day that can be chosen.
  final DateTime? lastDate;

  /// Today.
  final DateTime? currentDate;

  /// As [Win95Calendar.firstWeekday].
  final int? firstWeekday;

  /// As [Win95Calendar.showWeekNumbers].
  final bool? showWeekNumbers;

  /// Whether a day can be chosen.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// Ranges to choose with one press.
  final List<RawNamedDateRange> namedRanges;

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
    unit: widget.unit,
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
        widget.unit == old.unit &&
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

  void _pick() {
    if (_chosen case final chosen?) widget.onPicked(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final month = Win95Month(
      controller: _controller,
      onPicked: (_) => _pick(),
      firstWeekday: widget.firstWeekday,
      showWeekNumbers: widget.showWeekNumbers,
      isList: widget.isList,
      autofocus: widget.autofocus,
      style: widget.style,
    );
    if (widget.namedRanges.isEmpty) return month;
    final theme = Win95Theme.of(context);
    final grid = Win95Grid.of(context);
    final touched = Win95Theme.isTouched(context);
    Widget names(Axis direction) => RawNamedDateRanges(
      controller: _controller,
      ranges: widget.namedRanges,
      onChanged: (_) => _pick(),
      mouseCursor: SystemMouseCursors.basic,
      direction: direction,
      spacing: direction == Axis.horizontal ? grid.size(6) : 0,
      rangeBuilder: direction == Axis.horizontal ? _chip : _row,
    );
    Widget beside() => Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IntrinsicWidth(child: names(Axis.vertical)),
        Flexible(
          child: Win95Paint(
            painter: (canvas) =>
                canvas.rect(0, 0, 1, canvas.height, theme.colors.shadow),
            child: win95Padding(context, month, start: 1),
          ),
        ),
      ],
    );
    if (!touched) return beside();
    final wide = grid.size(
      win95MonthMaxWidth + 150 * win95TimesOf(context, theme.textTheme.body),
    );
    return LayoutBuilder(
      builder: (context, constraints) => constraints.maxWidth >= wide
          ? beside()
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                win95Padding(
                  context,
                  names(Axis.horizontal),
                  start: 6,
                  top: 4,
                  end: 6,
                  bottom: 4,
                ),
                month,
              ],
            ),
    );
  }

  static Widget _chip(BuildContext context, RawNamedDateRangeDetails range) =>
      Win95Chip(
        label: Text(range.label),
        selected: range.selected,
        enabled: range.onPressed != null,
        onSelected: (_) => range.onPressed?.call(),
        focusNode: range.focusNode,
      );

  static Widget _row(BuildContext context, RawNamedDateRangeDetails range) =>
      RawButton(
        focusNode: range.focusNode,
        onPressed: range.onPressed,
        selected: range.selected,
        semanticSelected: range.selected,
        mouseCursor: SystemMouseCursors.basic,
        builder: (context, states, _) => Win95ListRow(
          label: range.label,
          states: states,
          isChosen: range.selected,
          dotted: true,
        ),
      );
}
