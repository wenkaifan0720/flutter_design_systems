# Date picker: `LedgerDateField`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`LedgerDateRangePicker`](date-range-picker.md) for a first and a last day.
- [`LedgerDateTimePicker`](date-time-picker.md) for a day and a time together.
- [`LedgerDatePicker`](calendar.md) for a month that stays in view.

## How it is made

`LedgerDateField(…)`

- `required DateTime? value`: The day; null for none yet.
- `required ValueChanged<DateTime>? onChanged`: Called with the new day; null disables it.
- `String? labelText`: The label above it, and the title of the sheet.
- `String? hintText`: Shown while it is empty; null says "Select date" in the app's language.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `bool isRequired = false`: Whether a day must be chosen.
- `DateTime? firstDate`: The first day that can be chosen.
- `DateTime? lastDate`: The last day that can be chosen.
- `DateTime? currentDate`: The day marked as today; null marks none.
- `RawCalendarUnit calendarUnit = RawCalendarUnit.day`: What is chosen: a day, or a whole week, month, quarter or year.
- `int? firstWeekday`: The first day of a week, from `DateTime.monday` to `DateTime.sunday`; null uses that of the user's language.
- `bool? showWeekNumbers`: Whether the number of each week is beside it.
- `VoidCallback? onClear`: Called when the day is cleared; null shows no button for it.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`RawCalendarUnit`: `day`, `week`, `month`, `quarter`, `year`

## Set a due date

Set a due date in November.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
          LedgerDateField(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            labelText: 'Due date',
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
