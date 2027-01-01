# Inline calendar: `Fluent2Calendar`

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [`Fluent2DatePicker`](date-picker.md) for a date in a form.

## How it is made

`Fluent2Calendar(…)`

- `required DateTime? value`: The selected day; null for none.
- `ValueChanged<DateTime>? onChanged`: Called with the picked day, or the first day of the picked week, month, quarter or year; null makes it a calendar to look at.
- `RawCalendarUnit unit = RawCalendarUnit.day`: What a press picks: a day, or a whole week, month, quarter or year.
- `DateTime? month`: The month it shows first; when null, the one of `value` or of `today`.
- `DateTime? today`: The day marked as today; the current day when null.
- `DateTime? firstDate`: The first day that can be picked; no limit when null.
- `DateTime? lastDate`: The last day that can be picked; no limit when null.
- `bool Function(DateTime)? selectable`: Which days from `firstDate` to `lastDate` can be picked; all when null.
- `Set<DateTime> marks = const {}`: The days with a dot, such as those with an event.
- `bool showAdjacent = true`: Whether it shows the days of the months before and after.
- `int? firstDayOfWeek`: The first day of the week, from `DateTime.monday` to `DateTime.sunday`; the one of the app's language when null.
- `bool? showWeekNumbers`: Whether the number of each week stands beside it.
- `FocusNode? focusNode`: The focus node of the days; null creates one.

`Fluent2Calendar.multiple(…)`: A calendar for several days: a press adds one or takes it away. Also takes `required Set<DateTime> days`, `ValueChanged<Set<DateTime>>? onDaysChanged`. Without `value`, `onChanged`.

## Its pieces

`RawCalendarUnit`: `day`, `week`, `month`, `quarter`, `year`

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

## Choose several days

Choose a few days, one after the other, then one of them again to let it go. The number below the calendar changes with it.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class PickDays extends StatefulWidget {
  const PickDays({super.key});
  @override
  State<PickDays> createState() => _PickDaysState();
}

class _PickDaysState extends State<PickDays> {
  var days = {DateTime(2026, 11, 10), DateTime(2026, 11, 12)};

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Fluent2Calendar.multiple(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            today: DateTime(2026, 11, 12),
            days: days,
            onDaysChanged: (next) => setState(() => days = next),
          ),
          const SizedBox(height: 12),
          Text('Days chosen: ${days.length}'),
        ],
      ),
    ),
  );
}
```
