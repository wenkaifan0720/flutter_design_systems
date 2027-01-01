# Inline calendar: `GlassCalendar`

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [`GlassDatePicker`](date-picker.md) for a date in a form.

## How it is made

`GlassCalendar(…)`

- `required DateTime value`: The chosen day.
- `required ValueChanged<DateTime>? onChanged`: Called with the day a tap or a key chooses; null: the calendar can't be used, and shows it.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `DateTime? currentDate`: Today, its number in the accent colour, on a faint disc of it unless several days can be chosen; null: the device's today.
- `bool Function(DateTime)? selectableDayPredicate`: Which days can be chosen, beside the bounds; null for all.
- `bool showTime = false`: Whether a row under the weeks shows `value`'s time, in a capsule that opens its wheels on glass, as SwiftUI's graphical date picker with the hour and minute does.
- `String? timeLabel`: The words at the start of the time's row; "Time", in the app's language, when null.
- `bool? alwaysUse24HourFormat`: Whether the time is shown in 24 hours; null: as the platform shows it.
- `Brightness? brightness`: Light or dark; null follows the platform.

`GlassCalendar.range(…)`: Creates a calendar to choose a stretch of days in: the first tap its first day, the next its last (or, before the first, a new first day); `range` chosen, its end null while only its first day is. Also takes `required RawDateRange? range`, `required ValueChanged<RawDateRange>? onRangeChanged`, `List<RawNamedDateRange> namedRanges = const []`. Without `value`, `onChanged`, `showTime`, `timeLabel`, `alwaysUse24HourFormat`.

`GlassCalendar.multiple(…)`: Creates a calendar to choose several single days in: a tap chooses a day, another one on it lets it go. Also takes `required Set<DateTime> days`, `required ValueChanged<Set<DateTime>>? onDaysChanged`. Without `value`, `onChanged`, `showTime`, `timeLabel`, `alwaysUse24HourFormat`.

## Its pieces

`RawDateRange(start, end)`: A range of days from `start` to `end`, both included.

- `DateTime start`: The first day.
- `DateTime? end`: The last day; null while only the start is selected.

`RawNamedDateRange(label, rangeOf)`: A range of days with a name, such as "Last 7 days", for `RawNamedDateRanges`.

- `String label`: The name.
- `RawDateRange Function(DateTime, int) rangeOf`: Returns the days, from today and the first day of the week (`DateTime.monday` to `DateTime.sunday`).

`RawNamedDateRange.today(…)`: Today. Without `rangeOf`.

`RawNamedDateRange.yesterday(…)`: Yesterday. Without `rangeOf`.

`RawNamedDateRange.lastDays(…)`: The last `days` days, including today. Also takes `int days`. Without `rangeOf`. Has to be true: `days > 0`.

`RawNamedDateRange.thisWeek(…)`: This whole week. Without `rangeOf`.

`RawNamedDateRange.lastWeek(…)`: The whole week before this one. Without `rangeOf`.

`RawNamedDateRange.thisMonth(…)`: This whole month. Without `rangeOf`.

`RawNamedDateRange.lastMonth(…)`: The whole month before this one. Without `rangeOf`.

`RawNamedDateRange.thisQuarter(…)`: This whole quarter, such as January to March. Without `rangeOf`.

`RawNamedDateRange.lastQuarter(…)`: The whole quarter before this one. Without `rangeOf`.

`RawNamedDateRange.thisYear(…)`: This whole year. Without `rangeOf`.

`RawNamedDateRange.lastYear(…)`: The whole year before this one. Without `rangeOf`.

## Choose a day on the calendar

Choose a day in November, then go to December and choose another. The date below the calendar changes with it.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
          GlassCalendar(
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

## Choose several days

Choose a few days, one after the other, then one of them again to let it go. The number below the calendar changes with it.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
          GlassCalendar.multiple(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            currentDate: DateTime(2026, 11, 12),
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
