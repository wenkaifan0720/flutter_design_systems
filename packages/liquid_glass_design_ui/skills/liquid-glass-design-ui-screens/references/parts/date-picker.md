# Date picker: `GlassDatePicker`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`GlassCalendar.range`](date-range-picker.md) for a first and a last day.
- [`GlassCalendar`](calendar.md) for a month that stays in view.

## How it is made

`GlassDatePicker(…)`

- `required DateTime value`: The chosen day and time.
- `required ValueChanged<DateTime>? onChanged`: Called with the day or time chosen, the other part of `value` kept; null: it can't be used.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `GlassDatePickerMode mode = GlassDatePickerMode.date`: A day (`GlassDatePickerMode.date`), a time, or a day and a time.
- `DateTime? currentDate`: Today, its number in the accent colour on a faint disc of it in the calendar; null: the device's today.
- `bool Function(DateTime)? selectableDayPredicate`: Which days the calendar lets be chosen, beside the bounds; null for all.
- `bool? alwaysUse24HourFormat`: A 24-hour clock; null: as the device's settings or else the language say.
- `GlassTextFieldStyle? fieldStyle`: With a Mac's sizes, what the typed day and time lie in: a white box with a line (`GlassTextFieldStyle.bordered`) when null, or a grey capsule (`GlassTextFieldStyle.filled`).
- `String? semanticLabel`: What a screen reader calls it, as the label beside it reads.
- `String? errorText`: What is wrong with the day or the time, in words under it, or null.
- `Brightness? brightness`: Light or dark; null follows the platform.

## Its pieces

`GlassDatePickerMode`: `date`, `time`, `dateAndTime`

`GlassTextFieldStyle`: `filled`, `bordered`, `glass`, `plain`

## Set a due date

Set a due date in November.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
          // The date goes under its name where large text needs the width.
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              const Text('Due date'),
              GlassDatePicker(
                semanticLabel: 'Due date',
                firstDate: DateTime(2026, 11),
                lastDate: DateTime(2026, 12, 31),
                currentDate: DateTime(2026, 11, 12),
                value: due,
                onChanged: (next) => setState(() => due = next),
              ),
            ],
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
```
