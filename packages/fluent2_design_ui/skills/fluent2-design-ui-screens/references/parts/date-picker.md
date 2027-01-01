# Date picker: `Fluent2DatePicker`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`Fluent2DateRangePicker`](date-range-picker.md) for a first and a last day.
- [`Fluent2DateTimePicker`](date-time-picker.md) for a day and a time together.
- [`Fluent2Calendar`](calendar.md) for a month that stays in view.

## How it is made

`Fluent2DatePicker(…)`

- `required DateTime? value`: The picked day; null shows the hint.
- `required ValueChanged<DateTime>? onChanged`: Called with the picked day, or the first day of the picked week, month, quarter or year; null disables it.
- `String? semanticLabel`: The name for a screen reader; when null, the surrounding form field's label.
- `String? hintText`: Shown while no day is picked; "Select a date..." in the app's language when null.
- `Widget? hint`: Shown instead of `hintText`, which still names the field for a screen reader.
- `RawCalendarUnit unit = RawCalendarUnit.day`: What the user picks: a day, or a whole week, month, quarter or year.
- `DateTime? firstDate`: The first day that can be picked; no limit when null.
- `DateTime? lastDate`: The last day that can be picked; no limit when null.
- `bool Function(DateTime)? selectable`: Which days from `firstDate` to `lastDate` can be picked; all when null.
- `DateTime? today`: The day marked as today; the current day when null.
- `int? firstDayOfWeek`: The first day of the week, from `DateTime.monday` to `DateTime.sunday`; the one of the app's language when null.
- `bool? showWeekNumbers`: Whether the number of each week stands beside it, as in `Fluent2Calendar.showWeekNumbers`.
- `String Function(DateTime)? format`: Writes `value` as text; when null, as "Nov 4, 2026" or "November 2026" in the app's language.
- `Fluent2InputAppearance appearance = Fluent2InputAppearance.outline`: How strongly it stands out.
- `Fluent2InputSize size = Fluent2InputSize.medium`: The size.
- `bool invalid = false`: Whether it has a red border for an error.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`Fluent2InputAppearance`: `outline`, `underline`, `filledDarker`, `filledLighter`

`Fluent2InputSize`: `small`, `medium`, `large`

`RawCalendarUnit`: `day`, `week`, `month`, `quarter`, `year`

## Set a due date

Set a due date in November.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
          Fluent2DatePicker(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            semanticLabel: 'Due date',
            value: due,
            onChanged: (next) => setState(() => due = next),
            today: DateTime(2026, 11, 12),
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
