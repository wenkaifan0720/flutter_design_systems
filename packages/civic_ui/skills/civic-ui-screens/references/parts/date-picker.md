# Date picker: `CivicDateInput`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`CivicDateRangePicker`](date-range-picker.md) for a first and a last day.
- [`CivicDateTimePicker`](date-time-picker.md) for a day and a time together.
- [`CivicCalendar`](calendar.md) for a month that stays in view.

## How it is made

`CivicDateInput(…)`

- `required String dayLabel`: The label of the day, in the app's language.
- `required String monthLabel`: The label of the month.
- `required String yearLabel`: The label of the year.
- `String? labelText`: The label.
- `String? helperText`: The help text under the label, such as an example.
- `String? errorText`: The error text; null when there is no error.
- `Widget? label`: A widget as the label, instead of `labelText`.
- `Widget? helper`: A widget as the help text, instead of `helperText`.
- `Widget? error`: A widget as the error text, instead of `errorText`.
- `Set<CivicDatePart> errorParts = const {}`: The fields that are wrong and get a red border; all of them when empty.
- `bool isPageHeading = false`: Whether the label is the heading of the page, for a page with one question.
- `TextEditingController? dayController`: The controller of the day; null creates one.
- `TextEditingController? monthController`: The controller of the month; null creates one.
- `TextEditingController? yearController`: The controller of the year; null creates one.
- `FocusNode? dayFocusNode`: The focus node of the day; null creates one.
- `FocusNode? monthFocusNode`: The focus node of the month; null creates one.
- `FocusNode? yearFocusNode`: The focus node of the year; null creates one.
- `void Function(CivicDatePart, String)? onChanged`: Called with the field and its text while they change.
- `bool enabled = true`: Whether it can be used.

## Its pieces

`CivicDatePart`: `day`, `month`, `year`

## Set a due date

Set a due date in November.

```dart
import 'package:civic_ui/civic_ui.dart';

class SetDueDate extends StatelessWidget {
  const SetDueDate({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: SingleChildScrollView(
      child: const CivicDateInput(
        labelText: 'Due date',
        helperText: 'For example, 12 11 2026',
        dayLabel: 'Day',
        monthLabel: 'Month',
        yearLabel: 'Year',
      ),
    ),
  );
}
```
