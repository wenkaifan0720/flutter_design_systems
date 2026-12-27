# Inline calendar in Nothing OS

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/nothing.md) for a date in a form.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Choose a day on the calendar

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
          NothingCalendar(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            currentDate: DateTime(2026, 11, 12),
            selectedDate: day,
            onDateChanged: (next) => setState(() => day = next),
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
  const NothingApp(
    home: Center(child: PickDay()),
  ),
);
```

## Parameters

- `firstDate`: The earliest day that can be chosen.
- `lastDate`: The latest day that can be chosen.
- `onDateChanged`: Called with the chosen day. Null disables the calendar.
- `selectedDate`: The chosen day.
- `currentDate`: The day marked as today. Null uses the device's date.
- `selectableDayPredicate`: Decides which days can be chosen.
- `autofocus`: Whether the calendar takes the focus when it appears.
- `selectedRange`: With `NothingCalendar.range`: the chosen span of days.
- `onRangeChanged`: With `NothingCalendar.range`: called when both ends of the span are chosen.
- `months`: How many months stand side by side.

API: [NothingCalendar](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingCalendar-class.html)

## Shared behaviour

- **Keyboard and focus.** Use the month controls to browse and focus a date to select it. Try the arrow keys in the day grid.
- **Screen readers.** Inspect the month heading and day names, then read the selected date under the grid.
- **Direction and type.** Compare the two reading directions at phone width. In larger type the month grid can be scrolled into view.
