# Description list

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table.md) for the facts of several things.
- [Form field](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field.md) for values people can change.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile.md) for the one figure that matters most.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/cupertino.md).

## Inspect a booking

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class InspectBooking extends StatefulWidget {
  const InspectBooking({super.key});

  @override
  State<InspectBooking> createState() => _InspectBookingState();
}

class _InspectBookingState extends State<InspectBooking> {
  bool second = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AntDescriptions(
            items: [
              AntDescription(
                label: const Text('Room'),
                child: Text(second ? 'Loft' : 'Hall'),
              ),
              AntDescription(
                label: const Text('Day'),
                child: Text(second ? 'Friday' : 'Monday'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AntButton(
            onPressed: () => setState(() => second = !second),
            child: Text(second ? 'First booking' : 'Second booking'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: InspectBooking()),
  ),
);
```

## Parameters

- `items`: The names and values.
- `title`: A title above them.
- `extra`: A widget at the end of the title, such as a button.
- `bordered`: Whether it is a table with a border, lines and a grey background behind the names.
- `vertical`: Whether a value is below its name instead of beside it.
- `columns`: How many are in a row; when null, three in a width of 768 or more, two from 576, else one.
- `size`: The size; a smaller one has less space between the rows.

API: [AntDescriptions](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntDescriptions-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus. Only controls among the facts do.
- **Screen readers.** Each label is read before its value.
- **Direction and type.** The label is at the reading start. Where there is little room, the value can move under it.
