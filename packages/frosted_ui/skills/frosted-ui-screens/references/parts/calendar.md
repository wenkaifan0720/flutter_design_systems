# Inline calendar: `FrostedCalendar`

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [`FrostedDatePicker`](date-picker.md) for a date in a form.

## How it is made

`FrostedCalendar(…)`

- `required DateTime firstDate`: First day available.
- `required DateTime lastDate`: Last day available.
- `DateTime? value`: Day marked on the grid.
- `ValueChanged<DateTime>? onChanged`: Receives the chosen day.
- `DateTime? currentDate`: Today (the clock's, when null).
- `int months = 1`: How many months stand side by side.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day can be chosen, beyond the range.

## Choose a day on the calendar

Choose a day in November, then browse to December and choose another. The date below the calendar follows the selection.

```dart
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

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
          FrostedCalendar(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            currentDate: DateTime(2026, 11, 12),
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
