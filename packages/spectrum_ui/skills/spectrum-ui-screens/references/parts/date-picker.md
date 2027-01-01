# Date picker: `SpectrumDatePicker`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`SpectrumDateRangePicker`](date-range-picker.md) for a first and a last day.
- [`SpectrumCalendar`](calendar.md) for a month that stays in view.

## How it is made

`SpectrumDatePicker(…)`

- `required DateTime? value`: The date; null while it isn't complete.
- `required ValueChanged<DateTime?>? onChanged`: Called with the date when it is complete, and with null when a part of it is deleted; null disables it.
- `required DateTime firstDate`: The first date that can be chosen.
- `required DateTime lastDate`: The last date that can be chosen.
- `RawCalendarUnit unit = RawCalendarUnit.day`: What is chosen: days, or whole weeks, months, quarters or years.
- `bool showTime = false`: Whether it asks for a time too.
- `bool? alwaysUse24HourFormat`: Whether it uses 24 hours; as the device does when null.
- `DateTime? currentDate`: The day marked as today; the device's date when null.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day can be chosen; all can when null.
- `int? firstWeekday`: The first day of a week, from `DateTime.monday` to `DateTime.sunday`; that of the app's language when null.
- `bool? showWeekNumbers`: Whether the number of each week is beside it, and the field shows a week by its number.
- `int months = 1`: How many months are side by side in the calendar.
- `String? labelText`: The label.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `bool required = false`: Whether it must be filled in.
- `SpectrumSize? size`: The size; when null, that of its form, or medium without one.
- `String? semanticLabel`: The name for a screen reader; `labelText` when null.
- `SpectrumStyle? calendarStyle`: The style of the calendar, over `SpectrumThemeData.calendarStyle`.

Only a day has a time.

## Its pieces

`RawCalendarUnit`: `day`, `week`, `month`, `quarter`, `year`

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

## Set a due date

Set a due date in November.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class SetDueDate extends StatefulWidget {
  const SetDueDate({super.key});
  @override
  State<SetDueDate> createState() => _SetDueDateState();
}

class _SetDueDateState extends State<SetDueDate> {
  var due = DateTime(2026, 11, 12);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SpectrumDatePicker(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            labelText: 'Due date',
            value: due,
            onChanged: (next) => setState(() => due = next ?? due),
            currentDate: DateTime(2026, 11, 12),
          ),
          const SizedBox(height: 12),
          Text(
            'Due: ${RawWidgetsLocalizations.of(context).formatMediumDate(due)}',
          ),
        ],
      ),
    ),
  );
}
```
