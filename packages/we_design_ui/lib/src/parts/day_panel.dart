import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import 'button.dart';
import 'calendar.dart';
import 'chooser.dart';
import 'foot.dart';
import 'pickers.dart';
import 'sheet.dart';

/// Opens a calendar in a sheet. Returns the chosen day, or null when it is
/// closed without one.
///
/// For a field, use a [WeDatePicker].
///
/// With [unit] it is for a whole week, month, quarter or year, and returns its
/// first day. On a phone a month and a year have wheels. [firstWeekday] and
/// [showWeekNumbers] are as in a [WeCalendar].
///
/// [calendarStyle] is the style of the calendar, over
/// [WeThemeData.calendarStyle].
///
/// ```dart
/// final day = await showWeDatePicker(
///   context: context,
///   initialDate: due,
///   firstDate: DateTime(2020),
///   lastDate: DateTime(2030),
/// );
/// ```
///
/// {@category Inputs}
Future<DateTime?> showWeDatePicker({
  required BuildContext context,
  DateTime? initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
  RawCalendarUnit unit = RawCalendarUnit.day,
  DateTime? currentDate,
  bool Function(DateTime day)? selectableDayPredicate,
  int? firstWeekday,
  bool? showWeekNumbers,
  Widget? title,
  WeStyle? calendarStyle,
  String? semanticLabel,
}) {
  final words = RawWidgetsLocalizations.of(context).datePickerHelpText;
  return showWeBottomSheet<DateTime>(
    context: context,
    title: title ?? Text(words),
    semanticLabel: semanticLabel ?? words,
    maxWidth: 400,
    builder: (context) => WeSpread(
      child: _DayPanel(
        value: initialDate,
        firstDate: firstDate,
        lastDate: lastDate,
        unit: unit,
        currentDate: currentDate,
        selectable: selectableDayPredicate,
        firstWeekday: firstWeekday,
        showWeekNumbers: showWeekNumbers,
        calendarStyle: calendarStyle,
        onCancel: () => Navigator.pop(context),
        onChanged: (day) => Navigator.pop(context, day),
      ),
    ),
  );
}

/// A field that opens a calendar, with a button to clear the day if there is an
/// [onClear].
WeChooser weDayChooser({
  required String title,
  required WeChooserFieldBuilder fieldBuilder,
  required DateTime? value,
  required DateTime firstDate,
  required DateTime lastDate,
  RawCalendarUnit unit = RawCalendarUnit.day,
  int? firstWeekday,
  bool? showWeekNumbers,
  DateTime? currentDate,
  bool Function(DateTime day)? selectableDayPredicate,
  WeStyle? calendarStyle,
  required ValueChanged<DateTime>? onChanged,
  VoidCallback? onClear,
}) => WeChooser(
  title: title,
  spreads: true,
  fieldBuilder: fieldBuilder,
  builder: (context, close) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      _DayPanel(
        value: value,
        firstDate: firstDate,
        lastDate: lastDate,
        unit: unit,
        currentDate: currentDate,
        selectable: selectableDayPredicate,
        firstWeekday: firstWeekday,
        showWeekNumbers: showWeekNumbers,
        calendarStyle: calendarStyle,
        onCancel: close,
        onChanged: (day) {
          close();
          onChanged?.call(day);
        },
      ),
      if (onClear != null)
        WeButton.text(
          onPressed: () {
            close();
            onClear();
          },
          child: Text(RawWidgetsLocalizations.of(context).clearButtonTooltip),
        ),
    ],
  ),
);

// A calendar, or in a sheet wheels where a month or a year is chosen.
class _DayPanel extends StatelessWidget {
  const _DayPanel({
    required this.value,
    required this.firstDate,
    required this.lastDate,
    required this.unit,
    required this.currentDate,
    required this.selectable,
    required this.firstWeekday,
    required this.showWeekNumbers,
    required this.calendarStyle,
    required this.onCancel,
    required this.onChanged,
  });

  final DateTime? value;
  final DateTime firstDate, lastDate;
  final RawCalendarUnit unit;
  final DateTime? currentDate;
  final bool Function(DateTime day)? selectable;
  final int? firstWeekday;
  final bool? showWeekNumbers;
  final WeStyle? calendarStyle;
  final VoidCallback onCancel;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) =>
      weChoosesInSheet(context) &&
          (unit == RawCalendarUnit.month || unit == RawCalendarUnit.year)
      ? _MonthWheels(
          initialDate: value ?? currentDate ?? DateTime.now(),
          firstDate: firstDate,
          lastDate: lastDate,
          showMonth: unit == RawCalendarUnit.month,
          selectable: selectable,
          onCancel: onCancel,
          onCommit: onChanged,
        )
      : WeCalendar(
          selectedDate: value,
          firstDate: firstDate,
          lastDate: lastDate,
          unit: unit,
          currentDate: currentDate,
          selectableDayPredicate: selectable,
          firstWeekday: firstWeekday,
          showWeekNumbers: showWeekNumbers,
          autofocus: true,
          style: calendarStyle,
          onDateChanged: onChanged,
        );
}

// Wheels for a year and a month, or only a year.
class _MonthWheels extends StatefulWidget {
  const _MonthWheels({
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
    required this.showMonth,
    required this.selectable,
    required this.onCancel,
    required this.onCommit,
  });

  final DateTime initialDate, firstDate, lastDate;
  final bool showMonth;
  final bool Function(DateTime day)? selectable;
  final VoidCallback onCancel;
  final ValueChanged<DateTime> onCommit;

  @override
  State<_MonthWheels> createState() => _MonthWheelsState();
}

class _MonthWheelsState extends State<_MonthWheels> {
  late final DateTime _first = _startOf(widget.firstDate);
  late final DateTime _last = _startOf(widget.lastDate);
  late DateTime _date = _within(_startOf(widget.initialDate));

  DateTime _startOf(DateTime date) =>
      DateTime(date.year, widget.showMonth ? date.month : 1);

  DateTime _within(DateTime date) => date.isBefore(_first)
      ? _first
      : date.isAfter(_last)
      ? _last
      : date;

  bool _isSelectable(DateTime date) =>
      !date.isBefore(_first) &&
      !date.isAfter(_last) &&
      (widget.selectable?.call(date) ?? true);

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final year = WeWheelColumn(
      semanticLabel: words.dateFieldYearLabel,
      itemCount: _last.year - _first.year + 1,
      itemLabel: (row) => words.formatYear(DateTime(_first.year + row)),
      isItemEnabled: widget.showMonth
          ? null
          : (row) => _isSelectable(DateTime(_first.year + row)),
    );
    final month = WeWheelColumn(
      semanticLabel: words.dateFieldMonthLabel,
      itemCount: 12,
      itemLabel: (row) => words.formatMonth(DateTime(_date.year, row + 1)),
      isItemEnabled: (row) => _isSelectable(DateTime(_date.year, row + 1)),
    );
    final yearRow = _date.year - _first.year;
    // In the order in which the reader writes them.
    final yearFirst = words
        .formatMonthYear(_date)
        .startsWith(words.formatYear(_date));
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WeWheelPicker(
          semanticLabel: words.datePickerHelpText,
          autofocus: true,
          columns: [
            if (!widget.showMonth)
              year
            else if (yearFirst) ...[
              year,
              month,
            ] else ...[
              month,
              year,
            ],
          ],
          selection: [
            if (!widget.showMonth)
              yearRow
            else if (yearFirst) ...[
              yearRow,
              _date.month - 1,
            ] else ...[
              _date.month - 1,
              yearRow,
            ],
          ],
          onChanged: (rows) {
            final y = _first.year + (yearFirst ? rows.first : rows.last);
            final m = !widget.showMonth
                ? 0
                : yearFirst
                ? rows.last
                : rows.first;
            setState(() => _date = _within(DateTime(y, m + 1)));
          },
        ),
        const SizedBox(height: 12),
        Padding(
          // The grey band the month stands on begins and ends there.
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: weFootAcross(
            WeButton(
              onPressed: widget.onCancel,
              expand: true,
              child: Text(words.cancelButtonLabel),
            ),
            WeButton.primary(
              onPressed: _isSelectable(_date)
                  ? () => widget.onCommit(_date)
                  : null,
              expand: true,
              child: Text(words.okButtonLabel),
            ),
          ),
        ),
      ],
    );
  }
}
