# Date picker in Ant Design

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [Date range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/ant.md) for a first and a last day.
- [Date-time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/ant.md) for a day and a time together.
- [Inline calendar](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/ant.md) for a month that stays in view.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Set a due date

Type the date, or choose it in the calendar. On a phone it is chosen on wheels.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
          AntDatePicker(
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
  const AntApp(
    home: Center(child: SetDueDate()),
  ),
);
```

## Parameters

- `value`: The date, or any day of the chosen `unit`; null while it isn't complete.
- `onChanged`: Called with the date when it is complete, and with null when a part of it is deleted; null disables it.
- `firstDate`: The first day that can be chosen.
- `lastDate`: The last day that can be chosen.
- `labelText`: The label.
- `hintText`: Shown while it is empty where nothing is typed, as on a phone; "Select date" in the app's language when null.
- `helperText`: The help text under it.
- `errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `currentDate`: The day marked as today; the device's date when null.
- `selectableDayPredicate`: Whether a day can be chosen; all can when null.
- `size`: The size; when null, that of its form, or `AntSize.middle` without one.

API: [AntDatePicker](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntDatePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the days of a calendar are one Tab stop: the arrow keys go by a day or a week, Page Up and Page Down by a month, and Enter chooses. In a field with parts each part is a stop: type its digits, or in most design systems step it with Up and Down.
- **Screen readers.** A day is read as its whole date. In a field each part is read with its name and value, and a date outside `firstDate` and `lastDate` as not valid.
- **Direction and type.** The parts of a date stand in the order of the reader’s language. In right-to-left text the calendar runs from the right.
