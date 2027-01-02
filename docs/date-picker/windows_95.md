# Date picker in Windows 95

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [Date range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/windows_95.md) for a first and a last day.
- [Date-time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/windows_95.md) for a day and a time together.
- [Inline calendar](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/windows_95.md) for a month that stays in view.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Set a due date

`Win95DateField` is the field with its calendar alone, in a row of a form.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
          Win95DatePicker(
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
  const Win95App(
    home: Center(child: SetDueDate()),
  ),
);
```

## Parameters

- `value`: The day, with `showTime` also the time of that day; null for none.
- `onChanged`: Called with the new value, with another `unit` its first day, or with null when a part of the date is cleared; null disables the field.
- `unit`: As `Win95Calendar.unit`.
- `firstDate`: The first day that can be chosen.
- `lastDate`: The last day that can be chosen.
- `showTime`: Whether it has a time, too.
- `currentDate`: The day with a red ring in the calendar; null for the device's date.
- `firstWeekday`: As `Win95Calendar.firstWeekday`.
- `showWeekNumbers`: As `Win95Calendar.showWeekNumbers`.
- `selectableDayPredicate`: Whether a day can be chosen in the calendar; null allows all.
- `labelText`: The label above it.
- `helperText`: A hint below it.
- `errorText`: What is wrong, below it in the place of `helperText`.
- `semanticLabel`: The name for a screen reader, if it has no label.

API: [Win95DatePicker](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95DatePicker-class.html)

## Parameters of Win95DateField

- `value`: The date; null for none.
- `onChanged`: Called with the new date, or with null when a part of it is cleared; null disables the field.
- `firstDate`: The first date that can be chosen; null for the year 1753.
- `lastDate`: The last date that can be chosen; null for the year 9999.
- `currentDate`: The day with a red ring in the calendar; null for the device's date.
- `firstWeekday`: As `Win95Calendar.firstWeekday`.
- `showWeekNumbers`: As `Win95Calendar.showWeekNumbers`.
- `selectableDayPredicate`: Whether a day can be chosen in the calendar; null allows all.
- `onEditingComplete`: Called when the user presses Enter.
- `labelText`: The label above it.
- `helperText`: What helps to fill in the field, below it.
- `errorText`: What is wrong with the value, in red below the field instead of `helperText`.
- `semanticLabel`: The name for a screen reader, when there is no `labelText`.

API: [Win95DateField](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95DateField-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the days of a calendar are one Tab stop: the arrow keys go by a day or a week, Page Up and Page Down by a month, and Enter chooses. In a field with parts each part is a stop: type its digits, or in most design systems step it with Up and Down.
- **Screen readers.** A day is read as its whole date. In a field each part is read with its name and value, and a date outside `firstDate` and `lastDate` as not valid.
- **Direction and type.** The parts of a date stand in the order of the reader’s language. In right-to-left text the calendar runs from the right.
