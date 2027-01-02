# Date picker in Mac OS 9

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [Date range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/mac_os_9.md) for a first and a last day.
- [Date-time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/mac_os_9.md) for a day and a time together.
- [Inline calendar](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/mac_os_9.md) for a month that stays in view.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Set a due date

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
          MacOs9DatePicker(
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
  const MacOs9App(
    home: Center(child: SetDueDate()),
  ),
);
```

## Parameters

- `value`: The date, with its time where `showTime` is true; null for none.
- `onChanged`: Called with the new date, with another `unit` its first day, or with null when a part of it is cleared; null disables the field.
- `firstDate`: The first date that can be chosen.
- `lastDate`: The last date that can be chosen.
- `showTime`: Whether the time is chosen too.
- `currentDate`: The day that is marked as today; null for the device's date.
- `selectableDayPredicate`: Whether a day can be chosen in the calendar; null for every day.
- `labelText`: The label before it.
- `helperText`: What helps to fill it in, in small letters under the field.
- `errorText`: What is wrong with the date, in red under the field.
- `semanticLabel`: The name for a screen reader, when there is no `labelText`.

API: [MacOs9DatePicker](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9DatePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the days of a calendar are one Tab stop: the arrow keys go by a day or a week, Page Up and Page Down by a month, and Enter chooses. In a field with parts each part is a stop: type its digits, or in most design systems step it with Up and Down.
- **Screen readers.** A day is read as its whole date. In a field each part is read with its name and value, and a date outside `firstDate` and `lastDate` as not valid.
- **Direction and type.** The parts of a date stand in the order of the reader’s language. In right-to-left text the calendar runs from the right.
