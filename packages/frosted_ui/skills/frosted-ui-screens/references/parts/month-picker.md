# Month picker: `FrostedDateField`

A month picker takes a whole month, without a day. It also takes a quarter, a year or a week.

**Use it** for the month of an invoice, the quarter of a report or the week of a timesheet.

**Use instead:**

- [`FrostedDatePicker`](date-picker.md) for a single day.
- [`FrostedDateRangePicker`](date-range-picker.md) for a first and a last month, or for days that are no whole month.
- [`FrostedSegmentedButton`](segmented-control.md) to switch a list between day, week and month.

## How it is made

`FrostedDateField(…)`

- `String? labelText`: The label above the field, which is also the title of the calendar.
- `Widget? label`: The label as a widget, instead of `labelText`.
- `required DateTime? value`: The day; null shows the hint.
- `required ValueChanged<DateTime>? onChanged`: Called with the selected day; null disables it.
- `DateTime? firstDate`: The first day that can be selected; null for no limit.
- `DateTime? lastDate`: The last day that can be selected; null for no limit.
- `RawCalendarUnit unit = RawCalendarUnit.day`: What is selected: a day, or a whole week, month, quarter or year.
- `DateTime? currentDate`: Today; null uses the clock.
- `int? firstWeekday`: The first day of a week, from `DateTime.monday` to `DateTime.sunday`; null uses that of the reader's language.
- `bool? showWeekNumbers`: Whether the number of each week is beside it in the calendar.
- `String? hintText`: The hint while no day is selected; null uses "Select a date".
- `Widget? hint`: The hint as a widget, instead of `hintText`.
- `String? helperText`: The help text below it.
- `Widget? helper`: The help text as a widget, instead of `helperText`.
- `String? errorText`: The error message below it, instead of `helperText`.
- `Widget? error`: The error message as a widget, instead of `errorText`.
- `FocusNode? focusNode`: The focus node; null uses its own.
- `bool autofocus = false`: Whether it gets the focus when it first appears.

Has to be true: `labelText != null || label != null`.

## Its pieces

`RawCalendarUnit`: `day`, `week`, `month`, `quarter`, `year`

## Choose a month

Choose the month of an invoice. The arrows go by a year, and the year at the top leads to other years.

```dart
import 'package:frosted_ui/frosted_ui.dart';

class ChooseMonth extends StatefulWidget {
  const ChooseMonth({super.key});
  @override
  State<ChooseMonth> createState() => _ChooseMonthState();
}

class _ChooseMonthState extends State<ChooseMonth> {
  // A set day for this page; an app has DateTime.now().
  static final today = DateTime(2026, 11, 12);

  var month = DateTime(2026, 10);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FrostedDateField(
            labelText: 'Invoice month',
            unit: RawCalendarUnit.month,
            firstDate: DateTime(2022),
            lastDate: today,
            currentDate: today,
            value: month,
            onChanged: (next) => setState(() => month = next),
          ),
          const SizedBox(height: 12),
          Text(
            'Your app gets ${RawWidgetsLocalizations.of(context).formatMediumDate(month)}',
          ),
        ],
      ),
    ),
  );
}
```

## Choose a week

Choose the week of a timesheet. A press on any day takes its whole week. The numbers beside the weeks are those of ISO 8601, which people in much of Europe go by.

```dart
import 'package:frosted_ui/frosted_ui.dart';

class ChooseWeek extends StatefulWidget {
  const ChooseWeek({super.key});
  @override
  State<ChooseWeek> createState() => _ChooseWeekState();
}

class _ChooseWeekState extends State<ChooseWeek> {
  // A set day for this page; an app has DateTime.now().
  static final today = DateTime(2026, 11, 12);

  var week = DateTime(2026, 11, 9);

  String days(BuildContext context) {
    final dates = RawWidgetsLocalizations.of(context);
    final last = DateTime(week.year, week.month, week.day + 6);
    return '${dates.formatMediumDate(week)} – ${dates.formatMediumDate(last)}';
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FrostedDateField(
            labelText: 'Timesheet week',
            unit: RawCalendarUnit.week,
            firstWeekday: DateTime.monday,
            firstDate: DateTime(2025),
            lastDate: today,
            currentDate: today,
            value: week,
            onChanged: (next) => setState(() => week = next),
          ),
          const SizedBox(height: 12),
          Text(days(context)),
        ],
      ),
    ),
  );
}
```
