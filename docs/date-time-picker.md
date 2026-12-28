# Date-time picker

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker.md) when the time doesn’t matter.
- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker.md) for a time that is the same every day.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/cupertino.md).

## Schedule a call

The time is chosen beside the calendar, on a phone on wheels of its own.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class ScheduleCall extends StatefulWidget {
  const ScheduleCall({super.key});

  @override
  State<ScheduleCall> createState() => _ScheduleCallState();
}

class _ScheduleCallState extends State<ScheduleCall> {
  var starts = DateTime(2026, 11, 12, 9);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: AntDatePicker(
      showTime: true,
      labelText: 'Call starts',
      helperText: 'Calls last 30 minutes.',
      value: starts,
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      currentDate: DateTime(2026, 11, 10),
      onChanged: (next) => setState(() => starts = next ?? starts),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: ScheduleCall()),
  ),
);
```

## Parameters

- `showTime`: Whether a time belongs to the day; it is chosen beside the calendar.
- `value`: The day; null while the field is not filled.
- `onChanged`: Called with the day, or null when a part of it is taken away; null turns the field off.
- `firstDate`: The first day that can be chosen.
- `lastDate`: The last day that can be chosen.
- `labelText`: Its name, over it.
- `helperText`: A line of help under it.
- `alwaysUse24HourFormat`: Whether the hours go to 24; as the device has it when null.

API: [AntDatePicker](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntDatePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab moves through the field's segments, then to the calendar button. In the calendar, arrow keys move the day and Enter picks it; Tab reaches the time, then Cancel and OK. Enter in the time commits; Escape cancels.
- **Screen readers.** The field reads its label and its value once both the day and the time are complete. The calendar is a dialog; each day reads its date.
- **Direction and type.** In right-to-left text the field's segments and the calendar's days run from the right. At 200% text the field and the calendar grow and stay inside the screen.
