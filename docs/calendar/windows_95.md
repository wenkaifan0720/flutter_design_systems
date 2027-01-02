# Inline calendar in Windows 95

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/windows_95.md) for a date in a form.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Choose a day on the calendar

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
          Win95Calendar(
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
  const Win95App(
    home: Center(child: PickDay()),
  ),
);
```

## Parameters

- `selectedDate`: The chosen day; null for none.
- `onDateChanged`: Called with the new day, or with the first one of a week, a month, a quarter or a year; null disables the calendar.
- `unit`: What is chosen: a day, or a whole week, month, quarter or year.
- `firstDate`: The first day that can be chosen; null for the year 1753.
- `lastDate`: The last day that can be chosen; null for the year 9999.
- `currentDate`: The day with a red ring; null for the device's date.
- `firstWeekday`: The first day of a week, such as `DateTime.monday`; null for the language's.
- `showWeekNumbers`: Whether the weeks have their numbers; null for weeks from Monday on that are chosen whole.
- `selectableDayPredicate`: Whether a day can be chosen; null allows all.
- `selectedRange`: The chosen range; null for none.
- `onRangeChanged`: Called with the range when both its days are chosen; null disables the calendar.
- `namedRanges`: Ranges that one press chooses, such as the last 7 days, with a mouse in a list beside the month and with a finger above it.

API: [Win95Calendar](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95Calendar-class.html)

## Shared behaviour

- **Keyboard and focus.** The days are one Tab stop. The arrow keys go by a day or a week, Home and End to the ends of the week, Page Up and Page Down by a month, and with Shift by a year. Enter or Space chooses the day.
- **Screen readers.** Each day is read as its whole date, with whether it is chosen.
- **Direction and type.** The week begins on the day the reader’s language begins it on. In right-to-left text it runs from the right, and Left and Right follow it.
