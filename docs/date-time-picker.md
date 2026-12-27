# Date-time picker

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker.md) when the time doesn’t matter.
- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker.md) for a time that is the same every day.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/cupertino.md).

## Schedule a call

```dart
import 'package:appliance_ui/appliance_ui.dart';

class ScheduleCall extends StatefulWidget {
  const ScheduleCall({super.key});

  @override
  State<ScheduleCall> createState() => _ScheduleCallState();
}

class _ScheduleCallState extends State<ScheduleCall> {
  DateTime? _starts = DateTime(2026, 11, 12, 9);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: ApplianceDateTimePicker(
      labelText: 'Call starts',
      helperText: 'Calls last 30 minutes.',
      errorText: _starts == null ? 'Choose when the call starts.' : null,
      value: _starts,
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      currentDate: DateTime(2026, 11, 10),
      onChanged: (when) => setState(() => _starts = when),
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: ScheduleCall()),
  ),
);
```

## Parameters

- `value, onChanged`: The day and time: 12 November 2026 at 9:00. OK in the popup, Enter in its time, or a field typed complete calls onChanged once; a cleared figure sends null. The text field's well with a small key at its end; the plate (a sheet on a phone) holds the month, an Enter time well, Cancel and OK.
- `firstDate, lastDate`: The days it offers: November and December 2026. A day typed outside them puts the field in error.
- `labelText, helperText, errorText`: The field's label, its help, and what is wrong (here: no time chosen).
- `currentDate`: Today, marked in the calendar.
- `initialTime`: The time the popup offers while there is no value: 9:00. Null leaves it empty, so OK waits for one.
- `alwaysUse24HourFormat`: Whether the time is written in 24 hours; null: as the platform says.

API: [ApplianceDateTimePicker](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceDateTimePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab moves through the field's segments, then to the calendar button. In the calendar, arrow keys move the day and Enter picks it; Tab reaches the time, then Cancel and OK. Enter in the time commits; Escape cancels.
- **Screen readers.** The field reads its label and its value once both the day and the time are complete. The calendar is a dialog; each day reads its date.
- **Direction and type.** In right-to-left text the field's segments and the calendar's days run from the right. At 200% text the field and the calendar grow and stay inside the screen.
