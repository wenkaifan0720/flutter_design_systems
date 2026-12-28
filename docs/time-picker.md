# Time picker

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [Date-time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker.md) for a time on a certain day.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field.md) for a length of time, such as 45 minutes.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/cupertino.md).

## Set a reminder time

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  AntTimeOfDay? reminder = const AntTimeOfDay(hour: 9, minute: 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AntTimePicker(
          labelText: 'Reminder',
          value: reminder,
          onChanged: (next) => setState(() => reminder = next),
        ),
        const SizedBox(height: 12),
        Text(
          reminder == null
              ? 'Set a time'
              : "Reminder: ${reminder!.hour.toString().padLeft(2, '0')}:${reminder!.minute.toString().padLeft(2, '0')}",
        ),
      ],
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: SetReminder()),
  ),
);
```

## Parameters

- `value`: The time; null while the field is not filled.
- `onChanged`: Called with the time once it is whole, or null when a part is taken away; null turns the field off.
- `showSeconds`: Whether it has seconds.
- `minuteStep`: How many minutes one row of the list is from the next.
- `alwaysUse24HourFormat`: Whether the hours go to 24; as the device has it when null.
- `labelText`: Its name, over it.
- `helperText`: A line of help under it.
- `errorText`: What is wrong, in place of `helperText`.
- `semanticLabel`: What a screen reader calls it, where no `labelText` shows a name.

API: [AntTimePicker](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntTimePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the hour or minute control and change its value. Use any confirmation action offered by the picker to apply the new time.
- **Screen readers.** Inspect the names of the hour and minute controls and read the reminder’s time below them.
- **Direction and type.** In RTL, check the order of the controls and read the time as a single value. Scroll the page when larger type needs more height.
