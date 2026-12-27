# Date picker in Brutalism

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [Date range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/brutal.md) for a first and a last day.
- [Date-time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/brutal.md) for a day and a time together.
- [Inline calendar](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/brutal.md) for a month that stays in view.

Package: [`brutal_ui`](https://pub.dev/packages/brutal_ui), added with `flutter pub add brutal_ui`. Setup, styles and palettes: [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal.md).

## Set a due date

```dart
import 'package:brutal_ui/brutal_ui.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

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
          BrutalDatePicker(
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

void main() => runApp(
  const BrutalApp(
    home: Center(child: SetDueDate()),
  ),
);
```

## Parameters

- `value`: Selected due date.
- `firstDate`: Earliest available date.
- `lastDate`: Latest available date.
- `onChanged`: Receives the chosen day.

API: [BrutalDatePicker](https://pub.dev/documentation/brutal_ui/latest/brutal_ui/BrutalDatePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the field or calendar. Use the calendar’s month controls to browse, or type into each part of a date input.
- **Screen readers.** Inspect the day names, selected date or labelled date fields. Read the date in those fields or in the summary below the calendar.
- **Direction and type.** Switch direction to see how the date parts and month controls line up. At phone width, scroll the page to reach a tall calendar.
