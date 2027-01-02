# Time range picker

A time range picker takes a start and an end within a day.

**Use it** for opening hours, a shift or the hours when notifications are silent.

**Use instead:**

- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker.md) for a single time.
- [Date-time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker.md) for a start and an end on certain days: two of them.
- [Schedule](https://wenkaifan0720.github.io/flutter_design_systems/docs/schedule.md) to put events beside each other.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/cupertino.md).

## Set opening hours

Type the times, or choose them in the columns: OK goes from the start to the end. On a phone they are chosen on wheels.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class SetOpeningHours extends StatefulWidget {
  const SetOpeningHours({super.key});
  @override
  State<SetOpeningHours> createState() => _SetOpeningHoursState();
}

class _SetOpeningHoursState extends State<SetOpeningHours> {
  RawTimeRange? hours = const RawTimeRange(
    AntTimeOfDay(hour: 9, minute: 0),
    AntTimeOfDay(hour: 17, minute: 30),
  );

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AntTimeRangePicker(
            labelText: 'Opening hours',
            value: hours,
            onChanged: (next) => setState(() => hours = next),
          ),
          const SizedBox(height: 12),
          Text(switch (hours) {
            null => 'Choose when the shop opens and closes',
            RawTimeRange(endsNextDay: true) => 'The shop closes the next day',
            _ => 'The shop closes the same day',
          }),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: SetOpeningHours()),
  ),
);
```

## Parameters

- `labelText`: The label.
- `value`: The range; null while it isn't complete.
- `minuteStep`: How many minutes are between two rows of the list, such as 5.
- `alwaysUse24HourFormat`: Whether it uses 24 hours; as the device does when null.
- `errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `onChanged`: Called with the range when both times are complete.

API: [AntTimeRangePicker](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntTimeRangePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab goes through the start and then the end. Up and Down step a time or go through its list.
- **Screen readers.** Both times are read, with the length and whether the end is on the next day.
- **The same time twice** is no range. The picker doesn’t offer it or says what is wrong, and your app doesn’t get it.
- **Clock changes.** The length is that of an ordinary day, as the picker knows no date.
