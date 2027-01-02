# Date picker: `ComicDatePicker`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`ComicDateRangePicker`](date-range-picker.md) for a first and a last day.
- [`ComicDateTimePicker`](date-time-picker.md) for a day and a time together.
- [`ComicCalendar`](calendar.md) for a month that stays in view.

## How it is made

`ComicDatePicker(…)`

- `DateTime? value`: The chosen day.
- `ValueChanged<DateTime>? onChanged`: Called with the chosen day; null disables it.
- `String? errorText`: The error text under it.
- `DateTime? firstDate`: The first day that can be chosen.
- `DateTime? lastDate`: The last day that can be chosen.
- `RawCalendarUnit unit = RawCalendarUnit.day`: What is chosen: a day, or a whole week, month, quarter or year.
- `DateTime? currentDate`: The day marked as today; the device's date when null.
- `int? firstWeekday`: The first day of the week, from 1 for Monday to 7 for Sunday; that of the app's language when null.
- `bool? showWeekNumbers`: Whether the number of each week is beside it.
- `List<String>? monthNames`: The names of the months over the days, starting with January; those of the app's language when null.
- `List<String>? dayNames`: The short names of the weekdays, starting with Monday; those of the app's language when null.
- `String? previousLabel`: The name of the button for the previous month, for a screen reader; one in the app's language when null.
- `String? nextLabel`: The name of the button for the next month, for a screen reader; one in the app's language when null.
- `bool autofocus = false`: Whether the chosen day, or else today, takes the focus when it first appears.

Has to be true: `(firstWeekday ?? 1) >= 1 && (firstWeekday ?? 7) <= 7`; `monthNames == null || monthNames.length == 12`; `dayNames == null || dayNames.length == 7`.

## Its pieces

`RawCalendarUnit`: `day`, `week`, `month`, `quarter`, `year`

## Set a due date

Set a due date in November.

```dart
import 'package:comic_ui/comic_ui.dart';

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
          ComicDatePicker(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            value: due,
            onChanged: (next) => setState(() => due = next),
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
