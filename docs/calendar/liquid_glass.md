# Inline calendar in Liquid Glass

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/liquid_glass.md) for a date in a form.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Choose a day on the calendar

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

void main() => runApp(
  const GlassApp(
    home: Center(child: PickDay()),
  ),
);
```

## Choose several days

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

void main() => runApp(
  const GlassApp(
    home: Center(child: PickDays()),
  ),
);
```

## Parameters

- `value`: The chosen day.
- `onChanged`: Called with the day a tap or a key chooses; null: the calendar can't be used, and shows it.
- `firstDate`: The first day that can be chosen.
- `lastDate`: The last day that can be chosen.
- `currentDate`: Today, its number in the accent colour, on a faint disc of it unless several days can be chosen; null: the device's today.
- `selectableDayPredicate`: Which days can be chosen, beside the bounds; null for all.
- `showTime`: Whether a row under the weeks shows `value`'s time, in a capsule that opens its wheels on glass, as SwiftUI's graphical date picker with the hour and minute does.
- `alwaysUse24HourFormat`: Whether the time is shown in 24 hours; null: as the platform shows it.

API: [GlassCalendar](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassCalendar-class.html)

## Parameters of GlassCalendar.multiple

- `days`: The chosen days (`GlassCalendar.multiple`).
- `onDaysChanged`: Called with all the chosen days once a tap or a key chose one or let one go (`GlassCalendar.multiple`); null: it can't be used.

API: [GlassCalendar.multiple](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassCalendar/GlassCalendar.multiple.html)

## Shared behaviour

- **Keyboard and focus.** The days are one Tab stop. The arrow keys go by a day or a week, Home and End to the ends of the week, Page Up and Page Down by a month, and with Shift by a year. Enter or Space chooses the day.
- **Screen readers.** Each day is read as its whole date, with whether it is chosen.
- **Direction and type.** The week begins on the day the reader’s language begins it on. In right-to-left text it runs from the right, and Left and Right follow it.
