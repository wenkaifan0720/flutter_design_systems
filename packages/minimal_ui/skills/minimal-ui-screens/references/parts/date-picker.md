# Date picker: `MinimalDatePicker`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`MinimalDateRangePicker`](date-range-picker.md) for a first and a last day.
- [`MinimalDateTimePicker`](date-time-picker.md) for a day and a time together.
- [`MinimalCalendar`](calendar.md) for a month that stays in view.

## How it is made

`MinimalDatePicker(…)`

- `required String labelText`: The label.
- `DateTime? value`: The date and time; null shows `hintText`.
- `String? hintText`: Shown while `value` is null; `MinimalLocalizations.choose` when null.
- `ValueChanged<DateTime>? onChanged`: Called with the new date and time; null disables it.
- `MinimalDatePickerMode mode = MinimalDatePickerMode.dateAndTime`: Whether it is for a date, a time or both, or for a month, a quarter, a year or a week.
- `MinimalDatePickerPresentation presentation = MinimalDatePickerPresentation.compact`: How it stands in the page.
- `DateTime? firstDate`: The earliest date and time; an earlier choice becomes this one.
- `DateTime? lastDate`: The latest date and time; a later choice becomes this one.
- `bool Function(DateTime)? selectable`: Which days between `firstDate` and `lastDate` can be chosen; null for all.
- `int? firstWeekday`: The first day of a week, from `DateTime.monday` to `DateTime.sunday`; null uses the language's.
- `bool? showWeekNumbers`: Whether the number of each week stands beside it.
- `bool use24HourFormat = true`: Whether it shows 24 hours instead of AM and PM.
- `bool confirmSelection = false`: Whether the choice has to be confirmed with Done.
- `DateTime? currentDate`: The day marked as today; null marks none.
- `Widget? icon`: An icon before the label, only in a `MinimalDatePickerPresentation.compact` row.
- `FocusNode? focusNode`: The focus node of the first value; null creates one.
- `bool autofocus = false`: Whether the calendar takes the focus when it first appears, with `MinimalDatePickerPresentation.inline`.
- `String? errorText`: The error text under it.
- `bool invalid = false`: Whether the value is wrong: the border is red, without an error text.

## Its pieces

`MinimalDatePickerMode`: `date`, `time`, `dateAndTime`, `month`, `quarter`, `year`, `week`

`MinimalDatePickerPresentation`: `compact`, `field`, `inline`, `wheel`

## Set a due date

Set a due date in November.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
          MinimalDatePicker(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            labelText: 'Due date',
            mode: MinimalDatePickerMode.date,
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
