# Date picker in Material (Flutter)

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [Date range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/material.md) for a first and a last day.
- [Date-time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/material.md) for a day and a time together.
- [Inline calendar](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/material.md) for a month that stays in view.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Set a due date

```dart
import 'package:material_ui/material_ui.dart';

class SetDueDate extends StatefulWidget {
  const SetDueDate({super.key});
  @override
  State<SetDueDate> createState() => _SetDueDateState();
}

class _SetDueDateState extends State<SetDueDate> {
  var due = DateTime(2026, 11, 12);

  Future<void> pick() async {
    final next = await showDatePicker(
      context: context,
      initialDate: due,
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      currentDate: DateTime(2026, 11, 12),
      helpText: 'Due date',
    );
    if (next != null && mounted) setState(() => due = next);
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      OutlinedButton.icon(
        onPressed: pick,
        icon: const Icon(Icons.calendar_today_outlined),
        label: const Text('Set due date'),
      ),
      const SizedBox(height: 12),
      Text('Due: ${MaterialLocalizations.of(context).formatCompactDate(due)}'),
    ],
  );
}

void main() => runApp(
  const MaterialApp(
    home: Scaffold(body: Center(child: SetDueDate())),
  ),
);
```

## Parameters

- `context`: Where the dialog opens.
- `initialDate`: The date chosen when the dialog opens.
- `firstDate`: The earliest date that can be chosen.
- `lastDate`: The latest date that can be chosen.
- `currentDate`: The day marked as today.
- `initialEntryMode`: Opens on the calendar or on a typed date.
- `helpText`: The dialog's heading.

API: [showDatePicker](https://pub.dev/documentation/material_ui/latest/material_ui/showDatePicker.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the days of a calendar are one Tab stop: the arrow keys go by a day or a week, Page Up and Page Down by a month, and Enter chooses. In a field with parts each part is a stop: type its digits, or in most design systems step it with Up and Down.
- **Screen readers.** A day is read as its whole date. In a field each part is read with its name and value, and a date outside `firstDate` and `lastDate` as not valid.
- **Direction and type.** The parts of a date stand in the order of the reader’s language. In right-to-left text the calendar runs from the right.
