# Date picker in IBM Carbon

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [Date range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/carbon.md) for a first and a last day.
- [Date-time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/carbon.md) for a day and a time together.
- [Inline calendar](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/carbon.md) for a month that stays in view.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Set a due date

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
          CarbonDatePicker(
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
  const CarbonApp(
    home: Center(child: SetDueDate()),
  ),
);
```

## Parameters

- `value`: The chosen day; null shows `hintText`.
- `onChanged`: Called with the day chosen, or null when it is cleared (`clearable`); null turns the field off.
- `firstDate`: The first day it offers.
- `lastDate`: The last day it offers.
- `labelText`: What it asks for, over it.
- `label`: What the field is, drawn over it in place of `labelText`.
- `hintText`: Text shown while no day is chosen.
- `hint`: Shown while it is empty, in place of `hintText`.
- `helperText`: Help under it.
- `helper`: Help under it, in place of `helperText`.
- `errorText`: What is wrong, under it.
- `error`: What is wrong, under it, in place of `errorText`; given, the field is wrong.
- `currentDate`: Today; null: the clock's.
- `selectableDayPredicate`: Whether a day may be chosen; null: every day between the bounds.
- `clearable`: Whether a Clear key shows under the calendar while a day is chosen, calling `onChanged` with null. False for a day the field must hold.
- `style`: Overrides for the field, over `CarbonThemeData.datePickerStyle` (then `CarbonThemeData.textFieldStyle`), as `CarbonSelect.style` reads them.
- `calendarStyle`: Overrides for the calendar it opens, over `CarbonThemeData.calendarStyle`, as `CarbonCalendar.style` reads them; the sheet it opens in takes `CarbonThemeData.popoverStyle`.

API: [CarbonDatePicker](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonDatePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** In a calendar the days are one Tab stop: the arrow keys go by a day or a week, Page Up and Page Down by a month, and Enter chooses. In a field each part of the date is a stop: type its digits, or step it with Up and Down.
- **Screen readers.** A day is read as its whole date. In a field each part is read with its name and value, and a date outside `firstDate` and `lastDate` as not valid.
- **Direction and type.** The parts of a date stand in the order of the reader’s language. In right-to-left text the calendar runs from the right.
