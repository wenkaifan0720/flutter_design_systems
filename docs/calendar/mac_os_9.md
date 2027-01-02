# Inline calendar in Mac OS 9

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/mac_os_9.md) for a date in a form.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Choose a day on the calendar

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
          MacOs9Calendar(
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
  const MacOs9App(
    home: Center(child: PickDay()),
  ),
);
```

## Parameters

- `selectedDate`: The chosen day; null for none.
- `onDateChanged`: Called with the new day; null disables the calendar.
- `firstDate`: The first day that can be chosen; null for the year 1.
- `lastDate`: The last day that can be chosen; null for the year 9999.
- `currentDate`: The day with a ring; null for the device's date.
- `selectableDayPredicate`: Whether a day can be chosen; null allows all.
- `selectedRange`: The chosen range; null for none.
- `onRangeChanged`: Called with the range when both its days are chosen; null disables the calendar.
- `namedRanges`: Ranges that the user chooses by their name, such as the last 7 days.

API: [MacOs9Calendar](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9Calendar-class.html)

## Shared behaviour

- **Keyboard and focus.** The days are one Tab stop. The arrow keys go by a day or a week, Home and End to the ends of the week, Page Up and Page Down by a month, and with Shift by a year. Enter or Space chooses the day.
- **Screen readers.** Each day is read as its whole date, with whether it is chosen.
- **Direction and type.** The week begins on the day the reader’s language begins it on. In right-to-left text it runs from the right, and Left and Right follow it.
