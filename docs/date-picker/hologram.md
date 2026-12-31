# Date picker in Hologram

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [Date range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/hologram.md) for a first and a last day.
- [Date-time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/hologram.md) for a day and a time together.
- [Inline calendar](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/hologram.md) for a month that stays in view.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Set a due date

Enter or Space opens the calendar with the keys on its days: the arrows move the day, Page Up and Page Down the month, Enter chooses it. Escape closes it and gives focus back to the field.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
          HologramDatePicker(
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
  const HologramApp(
    home: Center(child: SetDueDate()),
  ),
);
```

## Parameters

- `value`: The chosen day; null shows `hintText`.
- `onChanged`: Called with the chosen day, or with null when it is removed; null disables the field.
- `firstDate`: The first day that can be chosen.
- `lastDate`: The last day that can be chosen.
- `labelText`: The label above it.
- `hintText`: Shown while nothing is chosen.
- `helperText`: The help text under it.
- `errorText`: The error text under it, shown instead of `helperText`.
- `required`: Whether it has to be filled in.
- `currentDate`: The day to mark as today; null uses the date of the device.
- `selectableDayPredicate`: Whether a day can be chosen; null allows all days from `firstDate` to `lastDate`.
- `clearable`: Whether there is a button below the calendar to remove the date.
- `focusNode`: The focus node; null creates one.
- `style`: The style of the field, over `HologramThemeData.datePickerStyle`.
- `calendarStyle`: The style of the calendar, as `HologramCalendar.style`.

API: [HologramDatePicker](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramDatePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** In a calendar the days are one Tab stop: the arrow keys go by a day or a week, Page Up and Page Down by a month, and Enter chooses. In a field each part of the date is a stop: type its digits, or step it with Up and Down.
- **Screen readers.** A day is read as its whole date. In a field each part is read with its name and value, and a date outside `firstDate` and `lastDate` as not valid.
- **Direction and type.** The parts of a date stand in the order of the reader’s language. In right-to-left text the calendar runs from the right.
