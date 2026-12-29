# Inline calendar in Hologram

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/hologram.md) for a date in a form.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Choose a day on the calendar

With the days focused, the arrows move the day, Home and End go to the week's ends, Page Up and Page Down turn the month (with Shift, the year), and Enter or Space chooses it.

```dart
import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

class PickDay extends StatefulWidget {
  const PickDay({super.key});

  @override
  State<PickDay> createState() => _PickDayState();
}

class _PickDayState extends State<PickDay> {
  DateTime? day = DateTime(2026, 11, 12);

  @override
  Widget build(BuildContext context) {
    final day = this.day;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            HologramCalendar(
              firstDate: DateTime(2026, 11),
              lastDate: DateTime(2026, 12, 31),
              currentDate: DateTime(2026, 11, 12),
              selectedDate: day,
              onDateChanged: (next) => setState(() => this.day = next),
            ),
            const SizedBox(height: 12),
            Text(
              day == null
                  ? 'Choose a day'
                  : 'Selected: ${RawWidgetsLocalizations.of(context).formatMediumDate(day)}',
            ),
          ],
        ),
      ),
    );
  }
}

void main() => runApp(
  const HologramApp(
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
- `style`: Overrides, over `HologramThemeData.calendarStyle`, for each day's state (selected, hovered, pressed, focused, disabled): the light (`sideColor`), the figures (`foregroundColor`, `textStyle`) and the days' corners (`borderRadius`).

API: [HologramCalendar](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramCalendar-class.html)

## Shared behaviour

- **Keyboard and focus.** The days are one Tab stop. The arrow keys go by a day or a week, Home and End to the ends of the week, Page Up and Page Down by a month, and with Shift by a year. Enter or Space chooses the day.
- **Screen readers.** Each day is read as its whole date, with whether it is chosen.
- **Direction and type.** The week begins on the day the reader’s language begins it on. In right-to-left text it runs from the right, and Left and Right follow it.
