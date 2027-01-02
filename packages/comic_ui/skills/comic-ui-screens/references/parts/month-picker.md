# Month picker: `ComicDateField`

A month picker takes a whole month, without a day. It also takes a quarter, a year or a week.

**Use it** for the month of an invoice, the quarter of a report or the week of a timesheet.

**Use instead:**

- [`ComicDatePicker`](date-picker.md) for a single day.
- [`ComicDateRangePicker`](date-range-picker.md) for a first and a last month, or for days that are no whole month.
- [`ComicSegmentedButton`](segmented-control.md) to switch a list between day, week and month.

## How it is made

`ComicDateField(…)`

- `required DateTime? value`: The chosen date; null shows `hintText`.
- `ValueChanged<DateTime>? onChanged`: Called with the date that is chosen in the calendar; null disables it.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while no date is chosen; "Choose a date" in the app's language when null.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, in place of `helperText`.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `bool required = false`: Whether it must be filled in.
- `DateTime? firstDate`: The first day that can be chosen; null for no limit.
- `DateTime? lastDate`: The last day that can be chosen; null for no limit.
- `RawCalendarUnit unit = RawCalendarUnit.day`: What is chosen: a day, or a whole week, month, quarter or year.
- `DateTime? currentDate`: The day marked as today; the device's date when null.
- `int? firstWeekday`: The first day of the week, from 1 for Monday to 7 for Sunday; that of the app's language when null.
- `bool? showWeekNumbers`: Whether the number of each week is beside it in the calendar.
- `FormFieldValidator<DateTime>? validator`: Checks `value` in the form, and returns the error text or null.
- `FormFieldSetter<DateTime>? onSaved`: Called with `value` when the form is saved.
- `AutovalidateMode? autovalidateMode`: When `validator` runs by itself; when null, as the form says.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`RawCalendarUnit`: `day`, `week`, `month`, `quarter`, `year`

## Choose a month

Choose the month of an invoice. The arrows go by a year, and the year at the top leads to other years.

```dart
import 'package:comic_ui/comic_ui.dart';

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
          ComicDateField(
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
import 'package:comic_ui/comic_ui.dart';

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
          ComicDateField(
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
