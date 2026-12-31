# Inline calendar: `Fluent2Calendar`

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [`Fluent2DatePicker`](date-picker.md) for a date in a form.

## How it is made

`Fluent2Calendar(…)`

- `required DateTime? value`: The selected day; null for none.
- `ValueChanged<DateTime>? onChanged`: Called with the picked day; null makes it a calendar to look at.
- `DateTime? month`: The month it shows first; when null, the one of `value` or of `today`.
- `DateTime? today`: The day marked as today; the current day when null.
- `DateTime? firstDate`: The first day that can be picked; no limit when null.
- `DateTime? lastDate`: The last day that can be picked; no limit when null.
- `Set<DateTime> marks = const {}`: The days with a dot, such as those with an event.
- `bool showAdjacent = true`: Whether it shows the days of the months before and after.
- `FocusNode? focusNode`: The focus node of the days; null creates one.

## Choose a day on the calendar

Choose a day in November, then go to December and choose another. The date below the calendar changes with it.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class PickDay extends StatefulWidget {
  const PickDay({super.key});
  @override
  State<PickDay> createState() => _PickDayState();
}

class _PickDayState extends State<PickDay> {
  var day = DateTime(2026, 11, 12);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Fluent2Calendar(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            today: DateTime(2026, 11, 12),
            value: day,
            onChanged: (next) => setState(() => day = next),
          ),
          const SizedBox(height: 12),
          Text(
            'Selected: ${RawWidgetsLocalizations.of(context).formatMediumDate(day)}',
          ),
        ],
      ),
    ),
  );
}
```
