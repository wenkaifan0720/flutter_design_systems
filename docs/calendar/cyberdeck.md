# Inline calendar in Cyberdeck

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/cyberdeck.md) for a date in a form.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberdeck](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Choose a day on the calendar

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:ui_core/ui_core.dart';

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

- `firstDate`: Earliest selectable date.
- `lastDate`: Latest selectable date.
- `selectedDate`: Initially selected single date.
- `selectedRange`: Initially selected date range (when `mode` is `RawCalendarMode.range`).
- `mode`: Selection mode (`single`, `range`, or `multi`).
- `controller`: Optional external calendar controller.
- `onChanged`: Called when a single day is selected.
- `onRangeChanged`: Called when the selected range updates.
- `style`: Overrides, over `CyberdeckThemeData.cardStyle`.

API: [CyberdeckCalendar](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckCalendar-class.html)

## Shared behaviour

- **Keyboard and focus.** Use the month controls to browse and focus a date to select it. Try the arrow keys in the day grid.
- **Screen readers.** Inspect the month heading and day names, then read the selected date under the grid.
- **Direction and type.** Compare the two reading directions at phone width. In larger type the month grid can be scrolled into view.
