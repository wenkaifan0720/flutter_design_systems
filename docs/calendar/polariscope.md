# Inline calendar in Polariscope

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/polariscope.md) for a date in a form.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Choose a day on the calendar

```dart
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;
import 'package:polariscope_ui/polariscope_ui.dart';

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
          PolariscopeCalendar(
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
  const PolariscopeApp(
    home: Center(child: PickDay()),
  ),
);
```

## Parameters

- `firstDate`: The first day it offers.
- `lastDate`: The last day it offers.
- `onDateChanged`: Called with the day chosen; null disables the calendar.
- `selectedDate`: The chosen day.
- `currentDate`: Today; the clock's day when null.
- `selectableDayPredicate`: Whether a day can be chosen.
- `autofocus`: Whether it takes focus when it appears.

API: [PolariscopeCalendar](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeCalendar-class.html)

## Shared behaviour

- **Keyboard and focus.** The days are one Tab stop. The arrow keys go by a day or a week, Home and End to the ends of the week, Page Up and Page Down by a month, and with Shift by a year. Enter or Space chooses the day.
- **Screen readers.** Each day is read as its whole date, with whether it is chosen.
- **Direction and type.** The week begins on the day the reader’s language begins it on. In right-to-left text it runs from the right, and Left and Right follow it.
