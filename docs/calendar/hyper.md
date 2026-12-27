# Inline calendar in HyperOS

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/hyper.md) for a date in a form.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Choose a day on the calendar

```dart
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
          HyperCalendar(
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
  const HyperApp(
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
- `style`: The levers for this calendar: `accent` colours the chosen day, and `corners` is how round it is.

API: [HyperCalendar](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperCalendar-class.html)

## Shared behaviour

- **Keyboard and focus.** Use the month controls to browse and focus a date to select it. Try the arrow keys in the day grid.
- **Screen readers.** Inspect the month heading and day names, then read the selected date under the grid.
- **Direction and type.** Compare the two reading directions at phone width. In larger type the month grid can be scrolled into view.
