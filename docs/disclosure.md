# Disclosure

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion.md) for several of them in a row.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover.md) for a note that leaves the page as it is.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/cupertino.md).

## Read pickup instructions

```dart
import 'package:appliance_ui/appliance_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const ApplianceDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: ReadPickup()),
  ),
);
```

## Parameters

- `title`: The row's text.
- `child`: What the lid covers.
- `subtitle`: A second line under the title.
- `open`: Whether it is open, when you hold it.
- `onChanged`: Called with its new state.
- `initiallyOpen`: Whether it starts open, when it holds its own.
- `style`: The row's style, over ApplianceThemeData.listTileStyle.

API: [ApplianceDisclosure](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceDisclosure-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Pickup instructions and activate it again to collapse it.
- **Screen readers.** Read the trigger, then move forward with it open to reach the instructions. Compare the expanded and collapsed states.
- **Direction and type.** The instructions use the same direction and text scale as their trigger. Try the phone width with larger type.
