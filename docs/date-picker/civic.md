# Date picker in Civic

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [Date range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/civic.md) for a first and a last day.
- [Date-time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/civic.md) for a day and a time together.
- [Inline calendar](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/civic.md) for a month that stays in view.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Set a due date

Civic takes the day, month and year as three text fields. The date remains visible in those fields.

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

void main() => runApp(
  const CivicApp(
    home: Center(child: SetDueDate()),
  ),
);
```

## Parameters

- `labelText`: Names the whole date.
- `dayLabel`: Label on the day entry.
- `monthLabel`: Label on the month entry.
- `yearLabel`: Label on the year entry.

API: [CivicDateInput](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicDateInput-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the field or calendar. Use the calendar’s month controls to browse, or type into each part of a date input.
- **Screen readers.** Inspect the day names, selected date or labelled date fields. Read the date in those fields or in the summary below the calendar.
- **Direction and type.** Switch direction to see how the date parts and month controls line up. At phone width, scroll the page to reach a tall calendar.
