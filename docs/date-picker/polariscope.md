# Date picker in Polariscope

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [Date range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/polariscope.md) for a first and a last day.
- [Date-time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/polariscope.md) for a day and a time together.
- [Inline calendar](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/polariscope.md) for a month that stays in view.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Set a due date

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
          PolariscopeDatePicker(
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
  const PolariscopeApp(
    home: Center(child: SetDueDate()),
  ),
);
```

## Parameters

- `value`: The chosen day.
- `onChanged`: Called with the chosen day, and with null when it is cleared; null disables it.
- `firstDate`: The first day that can be chosen.
- `lastDate`: The last day that can be chosen.
- `label`: The label above it.
- `hintText`: Shown while nothing is chosen.
- `helperText`: The help text under it.
- `errorText`: The error text under it.
- `currentDate`: The day marked as today; the device's date when null.
- `selectableDayPredicate`: Whether a day can be chosen.
- `clearable`: Whether the calendar has a button that clears the day.
- `focusNode`: The focus node; null creates one.

API: [PolariscopeDatePicker](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeDatePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the days of a calendar are one Tab stop: the arrow keys go by a day or a week, Page Up and Page Down by a month, and Enter chooses. In a field with parts each part is a stop: type its digits, or in most design systems step it with Up and Down.
- **Screen readers.** A day is read as its whole date. In a field each part is read with its name and value, and a date outside `firstDate` and `lastDate` as not valid.
- **Direction and type.** The parts of a date stand in the order of the reader’s language. In right-to-left text the calendar runs from the right.
