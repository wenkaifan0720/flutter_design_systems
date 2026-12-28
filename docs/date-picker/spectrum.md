# Date picker in Adobe Spectrum

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [Date range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/spectrum.md) for a first and a last day.
- [Date-time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/spectrum.md) for a day and a time together.
- [Inline calendar](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/spectrum.md) for a month that stays in view.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Set a due date

Type the date part by part, or open the calendar with the button at the end. The arrow keys change the part you are in.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
          SpectrumDatePicker(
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
  const SpectrumApp(
    home: Center(child: SetDueDate()),
  ),
);
```

## Parameters

- `value`: The chosen day.
- `onChanged`: Called with the chosen day, or null when it is cleared. Null disables the field.
- `firstDate`: The earliest day that can be chosen.
- `lastDate`: The latest day that can be chosen.
- `labelText`: The label above the field.
- `helperText`: Help under the field.
- `errorText`: An error message under the field. The outline turns red.
- `currentDate`: The day marked as today. Null uses the device's date.
- `selectableDayPredicate`: Decides which days can be chosen.
- `months`: How many months the calendar shows beside each other.
- `size`: How large it is, from `SpectrumSize.xs` to `SpectrumSize.xl`.

API: [SpectrumDatePicker](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumDatePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the field or calendar. Use the calendar’s month controls to browse, or type into each part of a date input.
- **Screen readers.** Inspect the day names, selected date or labelled date fields. Read the date in those fields or in the summary below the calendar.
- **Direction and type.** Switch direction to see how the date parts and month controls line up. At phone width, scroll the page to reach a tall calendar.
