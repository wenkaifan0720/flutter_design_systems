# Inline calendar

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker.md) for a date in a form.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/cupertino.md).

## Choose a day on the calendar

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
          AntCalendar(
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
  const AntApp(
    home: Center(child: PickDay()),
  ),
);
```

## Parameters

- `firstDate`: The first day that can be chosen.
- `lastDate`: The last day that can be chosen.
- `onDateChanged`: Called with the selected day, or the first day of the selected `unit`; null disables it.
- `selectedDate`: The selected day, or any day of the selected `unit`; null for none.
- `currentDate`: The day marked as today; the device's date when null.
- `selectableDayPredicate`: Whether a day can be chosen; all can when null.
- `months`: How many months are side by side.

API: [AntCalendar](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntCalendar-class.html)

## Shared behaviour

- **Keyboard and focus.** The days are one Tab stop. The arrow keys go by a day or a week, Home and End to the ends of the week, Page Up and Page Down by a month, and with Shift by a year. Enter or Space chooses the day.
- **Screen readers.** Each day is read as its whole date, with whether it is chosen.
- **Direction and type.** The week begins on the day the reader’s language begins it on. In right-to-left text it runs from the right, and Left and Right follow it.
