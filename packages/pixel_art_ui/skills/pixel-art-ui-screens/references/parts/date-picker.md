# Date picker: `PixelDatePicker`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`PixelDateRangePicker`](date-range-picker.md) for a first and a last day.
- [`PixelDateTimePicker`](date-time-picker.md) for a day and a time together.
- [`PixelCalendar`](calendar.md) for a month that stays in view.

## How it is made

`PixelDatePicker(…)`

- `required DateTime? value`: The chosen day; null shows `hintText`.
- `required ValueChanged<DateTime?>? onChanged`: Called with the selected day, or null when it is cleared; null disables it.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `String? labelText`: The label.
- `String? hintText`: Shown while nothing is chosen.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `bool required = false`: Whether it must be filled in.
- `RawCalendarUnit unit = RawCalendarUnit.day`: What is chosen: a day, or a whole week, month, quarter or year.
- `DateTime? currentDate`: The day marked as today; the device's date when null.
- `int? firstWeekday`: The first day of a week, from `DateTime.monday` to `DateTime.sunday`; null uses that of the user's language.
- `bool? showWeekNumbers`: Whether the number of each week is beside it in the calendar.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day can be chosen, such as only weekdays; null allows them all.
- `bool clearable = false`: Whether the calendar has a button that clears the day.
- `FocusNode? focusNode`: The focus node; null creates one.
- `PixelStyle? calendarStyle`: The style of the calendar, as in `PixelCalendar.style`.

## Its pieces

`RawCalendarUnit`: `day`, `week`, `month`, `quarter`, `year`

Used with it: [`PixelGapY`](page.md).

## Set a due date

Set a due date in November.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
          PixelDatePicker(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            labelText: 'Due date',
            value: due,
            onChanged: (next) => setState(() => due = next ?? due),
            currentDate: DateTime(2026, 11, 12),
          ),
          const PixelGapY(6),
          Text(
            'Due: ${RawWidgetsLocalizations.of(context).formatMediumDate(due)}',
          ),
        ],
      ),
    ),
  );
}
```
