# Description list

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table.md) for the facts of several things.
- [Form field](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field.md) for values people can change.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile.md) for the one figure that matters most.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/cupertino.md).

## Inspect a booking

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
          ApplianceDescriptionList(
            items: [
              ('Room', second ? 'Loft' : 'Hall'),
              ('Day', second ? 'Friday' : 'Monday'),
            ],
          ),
          const SizedBox(height: 12),
          ApplianceButton(
            child: Text(second ? 'First booking' : 'Second booking'),
            onPressed: () => setState(() => second = !second),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: InspectBooking()),
  ),
);
```

## Parameters

- `items`: The terms and their values, in order.
- `style`: Overrides the component’s themed appearance for this instance.

API: [ApplianceDescriptionList](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceDescriptionList-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the booking switch and activate it. The individual facts are available in reading order.
- **Screen readers.** Read Room with its name, then Day with its value. Those pairings stay intact when you switch records.
- **Direction and type.** Compare where the label and value sit in RTL and at 200%. A value can move beneath its label in a narrow layout.
