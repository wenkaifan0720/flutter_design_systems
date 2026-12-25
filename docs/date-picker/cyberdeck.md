# Date picker in Cyberdeck

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [Date range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/cyberdeck.md) for a first and a last day.
- [Date-time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/cyberdeck.md) for a day and a time together.
- [Inline calendar](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/cyberdeck.md) for a month that stays in view.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberdeck](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Set a due date

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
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
          CyberdeckDatePicker(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            labelText: 'Due date',
            value: due,
            onChanged: (next) {
              if (next != null) setState(() => due = next);
            },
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
  const CyberdeckApp(
    home: Center(child: SetDueDate()),
  ),
);
```

## Parameters

- `value`: Currently chosen date, or null.
- `onChanged`: Called when a date is chosen; null disables the picker.
- `firstDate`: Earliest selectable date.
- `lastDate`: Latest selectable date.
- `labelText`: Optional label above the field.
- `hintText`: Placeholder text when `value` is null.
- `errorText`: Optional validation error message.
- `style`: Overrides, over `CyberdeckThemeData.selectStyle`.

API: [CyberdeckDatePicker](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckDatePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the field or calendar. Use the calendar’s month controls to browse, or type into each part of a date input.
- **Screen readers.** Inspect the day names, selected date or labelled date fields. Read the date in those fields or in the summary below the calendar.
- **Direction and type.** Switch direction to see how the date parts and month controls line up. At phone width, scroll the page to reach a tall calendar.
