# Disclosure

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion.md) for several of them in a row.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover.md) for a note that leaves the page as it is.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/cupertino.md).

## Read pickup instructions

This is an `AntCollapse` with one panel. `ghost` takes its ground and its lines away.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: const SingleChildScrollView(
      child: AntCollapse<String>(
        ghost: true,
        panels: [
          AntCollapsePanel(
            value: 'pickup',
            title: Text('Pickup instructions'),
            child: Text('Collect your parcel at the front desk.'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: ReadPickup()),
  ),
);
```

## Parameters

- `panels`: The panels.
- `ghost`: Whether it has no ground and no lines at all.
- `arrowAtEnd`: Whether the arrow stands at the title's end; on a phone it always does.
- `expanded`: The open ones; its own state when null.
- `onExpansionChanged`: Called with the ones that are to be open.

API: [AntCollapse](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntCollapse-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Pickup instructions and activate it again to collapse it.
- **Screen readers.** Read the trigger, then move forward with it open to reach the instructions. Compare the expanded and collapsed states.
- **Direction and type.** The instructions use the same direction and text scale as their trigger. Try the phone width with larger type.
