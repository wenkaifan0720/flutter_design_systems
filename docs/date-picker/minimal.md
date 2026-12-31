# Date picker in Minimal

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [Date range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/minimal.md) for a first and a last day.
- [Date-time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/minimal.md) for a day and a time together.
- [Inline calendar](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/minimal.md) for a month that stays in view.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Set a due date

After opening the field, Tab past the month controls into the day grid. Move with the arrows and press Enter to apply the date.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
          MinimalDatePicker(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            labelText: 'Due date',
            mode: MinimalDatePickerMode.date,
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
  const MinimalApp(
    home: Center(child: SetDueDate()),
  ),
);
```

## Parameters

- `value`: The date and time; null shows `hintText`.
- `firstDate`: The earliest date and time; an earlier choice becomes this one.
- `lastDate`: The latest date and time; a later choice becomes this one.
- `onChanged`: Called with the new date and time; null disables it.

API: [MinimalDatePicker](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalDatePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** In a calendar the days are one Tab stop: the arrow keys go by a day or a week, Page Up and Page Down by a month, and Enter chooses. In a field each part of the date is a stop: type its digits, or step it with Up and Down.
- **Screen readers.** A day is read as its whole date. In a field each part is read with its name and value, and a date outside `firstDate` and `lastDate` as not valid.
- **Direction and type.** The parts of a date stand in the order of the reader’s language. In right-to-left text the calendar runs from the right.
