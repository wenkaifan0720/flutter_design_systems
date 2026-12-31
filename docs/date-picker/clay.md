# Date picker in Claymorphism

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [Date range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/clay.md) for a first and a last day.
- [Date-time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/clay.md) for a day and a time together.
- [Inline calendar](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/clay.md) for a month that stays in view.

Package: [`clay_ui`](https://pub.dev/packages/clay_ui), added with `flutter pub add clay_ui`. Setup, styles and palettes: [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay.md).

## Set a due date

```dart
import 'package:clay_ui/clay_ui.dart';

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
          ClayDatePicker(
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
  const ClayApp(
    home: Center(child: SetDueDate()),
  ),
);
```

## Parameters

- `value`: The chosen day; null for none.
- `firstDate`: The first day that can be chosen.
- `lastDate`: The last day that can be chosen.
- `onChanged`: Called with the chosen day; null disables it.
- `labelText`: The label above it.
- `currentDate`: The day marked as today; null takes the device's date.

API: [ClayDatePicker](https://pub.dev/documentation/clay_ui/latest/clay_ui/ClayDatePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the days of a calendar are one Tab stop: the arrow keys go by a day or a week, Page Up and Page Down by a month, and Enter chooses. In a field with parts each part is a stop: type its digits, or in most design systems step it with Up and Down.
- **Screen readers.** A day is read as its whole date. In a field each part is read with its name and value, and a date outside `firstDate` and `lastDate` as not valid.
- **Direction and type.** The parts of a date stand in the order of the reader’s language. In right-to-left text the calendar runs from the right.
