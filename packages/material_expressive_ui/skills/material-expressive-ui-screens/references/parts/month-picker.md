# Month picker: `ExpressiveDockedDatePicker`

A month picker takes a whole month, without a day. It also takes a quarter, a year or a week.

**Use it** for the month of an invoice, the quarter of a report or the week of a timesheet.

**Use instead:**

- [`ExpressiveDatePicker`](date-picker.md) for a single day.
- [`ExpressiveDateRangePicker`](date-range-picker.md) for a first and a last month, or for days that are no whole month.
- [`ExpressiveSegmentedButton`](segmented-control.md) to switch a list between day, week and month.

## How it is made

`ExpressiveDockedDatePicker(…)`

- `DateTime? value`: The chosen day, or null.
- `ValueChanged<DateTime>? onChanged`: Called with the day the user chose; null disables it.
- `String? label`: The label; "Date" when null.
- `DateTime? firstDate`: The first day that can be chosen.
- `DateTime? lastDate`: The last day that can be chosen.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day can be chosen; when null, every day can.
- `DateTime? currentDate`: The day marked as today; the device's date when null.
- `RawCalendarUnit unit = RawCalendarUnit.day`: What people choose: a day, or a whole week, month, quarter or year, which `value` has as its first day.
- `int? firstDayOfWeek`: The first day of the week, from `DateTime.monday` to `DateTime.sunday`; that of the app's language when null.
- `bool? showWeekNumbers`: Whether the number of each week is beside it, and that of a chosen week in the field; when null, only where people choose weeks.
- `String? supportingText`: The help text under it.
- `String Function(DateTime)? format`: How the field writes `value`; when null, as is usual in the app's language, such as "3 Oct 2026".
- `ExpressiveTextFieldKind kind = ExpressiveTextFieldKind.filled`: Whether it is filled or has a border.
- `String? errorText`: The error text under it.

## Its pieces

`ExpressiveTextFieldKind`: `filled`, `outlined`

`RawCalendarUnit`: `day`, `week`, `month`, `quarter`, `year`

## Choose a month

Choose the month of an invoice. The arrows go by a year, and the year at the top leads to other years.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
          ExpressiveDockedDatePicker(
            label: 'Invoice month',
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
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
          ExpressiveDockedDatePicker(
            label: 'Timesheet week',
            unit: RawCalendarUnit.week,
            firstDayOfWeek: DateTime.monday,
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
