# Inline calendar

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker.md) for a date in a form.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/cupertino.md).

## Choose a day on the calendar

```dart
import 'package:appliance_ui/appliance_ui.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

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
          ApplianceCalendar(controller: schedule),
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
  const ApplianceApp(
    home: Center(child: PickDay()),
  ),
);
```

## Parameters

- `controller`: Owns the date limits, visible month and selected day.

API: [ApplianceCalendar](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceCalendar-class.html)

## Shared behaviour

- **Keyboard and focus.** Use the month controls to browse and focus a date to select it. Try the arrow keys in the day grid.
- **Screen readers.** Inspect the month heading and day names, then read the selected date under the grid.
- **Direction and type.** Compare the two reading directions at phone width. In larger type the month grid can be scrolled into view.
