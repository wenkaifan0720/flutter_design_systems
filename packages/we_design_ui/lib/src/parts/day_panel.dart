import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import 'button.dart';
import 'calendar.dart';
import 'chooser.dart';
import 'sheet.dart';

/// Opens a calendar in a sheet. Returns the chosen day, or null when it is
/// closed without one.
///
/// For a field, use a [WeDatePicker].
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
  DateTime? currentDate,
  bool Function(DateTime day)? selectableDayPredicate,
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
      child: WeCalendar(
        selectedDate: initialDate,
        firstDate: firstDate,
        lastDate: lastDate,
        currentDate: currentDate,
        selectableDayPredicate: selectableDayPredicate,
        autofocus: true,
        style: calendarStyle,
        onDateChanged: (day) => Navigator.pop(context, day),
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
      WeCalendar(
        selectedDate: value,
        firstDate: firstDate,
        lastDate: lastDate,
        currentDate: currentDate,
        selectableDayPredicate: selectableDayPredicate,
        autofocus: true,
        style: calendarStyle,
        onDateChanged: (day) {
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
