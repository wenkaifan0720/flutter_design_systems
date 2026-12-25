# Inline calendar in Pixel

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/pixel_art.md) for a date in a form.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Choose a day on the calendar

```dart
import 'package:pixel_art_ui/pixel_art_parts.dart' show RawWidgetsLocalizations;
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
          PixelCalendar(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            currentDate: DateTime(2026, 11, 12),
            selectedDate: day,
            onDateChanged: (next) => setState(() => day = next),
          ),
          const PixelGapY(6),
          Text(
            'Selected: ${RawWidgetsLocalizations.of(context).formatMediumDate(day)}',
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: PickDay()),
  ),
);
```

## Parameters

- `firstDate`: The first day it offers.
- `lastDate`: The last day it offers.
- `selectedDate`: The chosen day.
- `onDateChanged`: Called with the day chosen; null turns it off.
- `currentDate`: Today; the clock's when null.
- `selectableDayPredicate`: Whether a day may be chosen; every day between the bounds when null.

API: [PixelCalendar](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelCalendar-class.html)

## Shared behaviour

- **Keyboard and focus.** Use the month controls to browse and focus a date to select it. Try the arrow keys in the day grid.
- **Screen readers.** Inspect the month heading and day names, then read the selected date under the grid.
- **Direction and type.** Compare the two reading directions at phone width. In larger type the month grid can be scrolled into view.
