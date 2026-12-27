# Select

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group.md) for a few answers that can all be in view.
- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox.md) for a list long enough to search.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select.md) for several answers.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/cupertino.md).

## Choose a paper size

```dart
import 'package:appliance_ui/appliance_ui.dart';

class ChoosePaper extends StatefulWidget {
  const ChoosePaper({super.key});

  @override
  State<ChoosePaper> createState() => _ChoosePaperState();
}

class _ChoosePaperState extends State<ChoosePaper> {
  String paper = 'A4';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ApplianceSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            ApplianceSelectItem(value: 'A4', label: Text('A4')),
            ApplianceSelectItem(value: 'A5', label: Text('A5')),
            ApplianceSelectItem(value: 'Letter', label: Text('Letter')),
          ],
          onChanged: (value) => setState(() => paper = value),
        ),
        const SizedBox(height: 12),
        Text('Print on $paper'),
      ],
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: ChoosePaper()),
  ),
);
```

## Parameters

- `labelText`: Visible name of the selection field.
- `items`: Paper sizes in menu order.
- `value`: Currently committed paper size.
- `onChanged`: Runs when the reader chooses a paper size.

API: [ApplianceSelect](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceSelect-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the select and open its list. Use the arrows and Enter to choose, or Escape to leave the previous value in place.
- **Screen readers.** Listen for the field name and current value. In the list, each paper size has a distinct name.
- **Direction and type.** The menu takes the page’s direction and text scale. Try opening it on a narrow page at 200%.
