# Date picker in Streamline

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [Date range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/streamline.md) for a first and a last day.
- [Date-time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/streamline.md) for a day and a time together.
- [Inline calendar](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/streamline.md) for a month that stays in view.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Set a due date

```dart
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;
import 'package:streamline_ui/streamline_ui.dart';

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
          StreamlineDatePicker(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            label: 'Due date',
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
  const StreamlineApp(
    home: Center(child: SetDueDate()),
  ),
);
```

## Parameters

- `value`: The chosen day.
- `onChanged`: Called with the day chosen, or null when cleared; null turns it off.
- `firstDate`: The first day it offers.
- `lastDate`: The last day it offers.
- `label`: The words above the window.
- `hintText`: Shown while no day is chosen.
- `helperText`: Help below the window.
- `errorText`: An error below the window, in place of `helperText`.
- `currentDate`: Today; the clock's day when null.
- `selectableDayPredicate`: Whether a day can be chosen.
- `clearable`: Whether the calendar offers a key to clear the day.
- `focusNode`: The focus node.

API: [StreamlineDatePicker](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineDatePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the field or calendar. Use the calendar’s month controls to browse, or type into each part of a date input.
- **Screen readers.** Inspect the day names, selected date or labelled date fields. Read the date in those fields or in the summary below the calendar.
- **Direction and type.** Switch direction to see how the date parts and month controls line up. At phone width, scroll the page to reach a tall calendar.
