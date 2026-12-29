# Inline calendar in IBM Carbon

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/carbon.md) for a date in a form.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Choose a day on the calendar

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
          CarbonCalendar(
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
  const CarbonApp(
    home: Center(child: PickDay()),
  ),
);
```

## Parameters

- `firstDate`: The first day it offers.
- `lastDate`: The last day it offers.
- `onDateChanged`: Called with the day chosen; null turns it off.
- `selectedDate`: The chosen day.
- `currentDate`: Today; null: the clock's.
- `selectableDayPredicate`: Whether a day may be chosen; null: every day between the bounds.
- `autofocus`: Whether it takes focus when it first appears.
- `style`: Overrides, over `CarbonThemeData.calendarStyle`, for each day's state (selected for a chosen day or a span's end, hovered, pressed, focused, disabled): its fill (`RawStyle.backgroundColor`; the colour on a chosen day of its own), its figure (`RawStyle.foregroundColor`, `RawStyle.textStyle`), its line (`RawStyle.side`, else `RawStyle.sideColor`), its outline (a circle unless `RawStyle.shape`, `RawStyle.borderRadius` or `RawStyle.corners` give another), `RawStyle.shadows`, its overlay (`RawStyle.overlayColor`) and its size; the month keys' icons (`RawStyle.iconColor`, `RawStyle.iconSize`) and the padding round it all (`RawStyle.padding`).

API: [CarbonCalendar](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonCalendar-class.html)

## Shared behaviour

- **Keyboard and focus.** The days are one Tab stop. The arrow keys go by a day or a week, Home and End to the ends of the week, Page Up and Page Down by a month, and with Shift by a year. Enter or Space chooses the day.
- **Screen readers.** Each day is read as its whole date, with whether it is chosen.
- **Direction and type.** The week begins on the day the reader’s language begins it on. In right-to-left text it runs from the right, and Left and Right follow it.
