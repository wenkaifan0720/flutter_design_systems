# Inline calendar in Cyberpunk

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/cyberdeck.md) for a date in a form.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Choose a day on the calendar

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

class PickDay extends StatefulWidget {
  const PickDay({super.key});
  @override
  State<PickDay> createState() => _PickDayState();
}

class _PickDayState extends State<PickDay> {
  final schedule = RawCalendarController(
    firstDate: DateTime(2026, 11),
    lastDate: DateTime(2026, 12, 31),
    currentDate: DateTime(2026, 11, 12),
    selectedDate: DateTime(2026, 11, 12),
  );
  @override
  void dispose() {
    schedule.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CyberdeckCalendar(
            controller: schedule,
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
          ),
          const SizedBox(height: 12),
          ListenableBuilder(
            listenable: schedule,
            builder: (context, _) {
              final day = schedule.selectedDate;
              return Text(
                day == null
                    ? 'Choose a day'
                    : 'Selected: ${RawWidgetsLocalizations.of(context).formatMediumDate(day)}',
              );
            },
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const CyberdeckApp(
    home: Center(child: PickDay()),
  ),
);
```

## Parameters

- `firstDate`: The first day that can be chosen.
- `lastDate`: The last day that can be chosen.
- `selectedDate`: The day that is chosen at first.
- `selectedRange`: The range that is chosen at first, with `RawCalendarMode.range`.
- `mode`: Whether one day, a range or several days can be chosen.
- `controller`: Reads and sets the chosen days and the month from outside.
- `onChanged`: Called with the chosen day.
- `onRangeChanged`: Called with the chosen range.
- `style`: Its style, over `CyberdeckThemeData.calendarStyle` and `CyberdeckThemeData.cardStyle`.

API: [CyberdeckCalendar](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckCalendar-class.html)

## Shared behaviour

- **Keyboard and focus.** The days are one Tab stop. The arrow keys go by a day or a week, Home and End to the ends of the week, Page Up and Page Down by a month, and with Shift by a year. Enter or Space chooses the day.
- **Screen readers.** Each day is read as its whole date, with whether it is chosen.
- **Direction and type.** The week begins on the day the reader’s language begins it on. In right-to-left text it runs from the right, and Left and Right follow it.
