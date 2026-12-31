# Inline calendar in Civic

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/civic.md) for a date in a form.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Choose a day on the calendar

Tab reaches the month’s days; the arrow keys move a day or a week, Page Up and Page Down a month, and Enter or Space chooses.

```dart
import 'package:civic_ui/civic_ui.dart';

const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

String _date(DateTime day) =>
    '${day.day} ${_months[day.month - 1]} ${day.year}';

class PickDay extends StatefulWidget {
  const PickDay({super.key});
  @override
  State<PickDay> createState() => _PickDayState();
}

class _PickDayState extends State<PickDay> {
  DateTime chosen = DateTime(2026, 11, 12);
  late final dates = RawCalendarController(
    firstDate: DateTime(2026, 11),
    lastDate: DateTime(2026, 12, 31),
    selectedDate: chosen,
  );
  @override
  void dispose() {
    dates.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      CivicCalendar(
        controller: dates,
        onChanged: (day) => setState(() => chosen = day),
      ),
      Text('Chosen: ${_date(chosen)}'),
    ],
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: PickDay()),
  ),
);
```

## Parameters

- `controller`: The shown month, the selected days and the days that can be chosen.
- `onChanged`: Called with the day that was pressed, or the last day of a named range.
- `months`: How many months are shown.
- `focusNode`: The focus node; null creates one.

API: [CivicCalendar](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicCalendar-class.html)

## Shared behaviour

- **Keyboard and focus.** The days are one Tab stop. The arrow keys go by a day or a week, Home and End to the ends of the week, Page Up and Page Down by a month, and with Shift by a year. Enter or Space chooses the day.
- **Screen readers.** Each day is read as its whole date, with whether it is chosen.
- **Direction and type.** The week begins on the day the reader’s language begins it on. In right-to-left text it runs from the right, and Left and Right follow it.
