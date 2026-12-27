# Date picker in HyperOS

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [Date range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/hyper.md) for a first and a last day.
- [Date-time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/hyper.md) for a day and a time together.
- [Inline calendar](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/hyper.md) for a month that stays in view.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Set a due date

```dart
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
          HyperDatePicker(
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

void main() => runApp(
  const HyperApp(
    home: Center(child: SetDueDate()),
  ),
);
```

## Parameters

- `value`: The chosen day.
- `onChanged`: Called with the chosen day, or null when it is cleared. Null disables the field.
- `firstDate`: The earliest day that can be chosen.
- `lastDate`: The latest day that can be chosen.
- `labelText`: The label above the field.
- `hintText`: The hint shown until a day is chosen.
- `helperText`: Help under the field.
- `errorText`: An error message under the field, which gets a red outline.
- `currentDate`: The day marked as today. Null uses the device's date.
- `selectableDayPredicate`: Decides which days can be chosen.
- `clearable`: Whether the calendar has a button to clear the day.
- `focusNode`: The focus node of the field.
- `style`: The levers for this field: `corners` is how round it is, and `press` how dark it gets under a finger. `calendarStyle` is for the calendar that opens.

API: [HyperDatePicker](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperDatePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the field or calendar. Use the calendar’s month controls to browse, or type into each part of a date input.
- **Screen readers.** Inspect the day names, selected date or labelled date fields. Read the date in those fields or in the summary below the calendar.
- **Direction and type.** Switch direction to see how the date parts and month controls line up. At phone width, scroll the page to reach a tall calendar.
