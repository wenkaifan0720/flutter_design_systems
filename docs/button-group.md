# Button group

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [Toggle group](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group.md) for options that stay on.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar.md) for a longer set of tools.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button.md) for one main action and its variants.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/carbon.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/civic.md), [Fluent 2](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/fluent2.md), [Frosted](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/frosted.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/liquid_glass.md), [Material Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/minimal.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/backlit.md), [Brutal](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/brutal.md), [Clay](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/gloss.md), [Lacquer](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/lacquer.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/comic.md), [Cyberdeck](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/cupertino.md).

## Adjust zoom

```dart
import 'package:appliance_ui/appliance_ui.dart';

class AdjustZoom extends StatefulWidget {
  const AdjustZoom({super.key});

  @override
  State<AdjustZoom> createState() => _AdjustZoomState();
}

class _AdjustZoomState extends State<AdjustZoom> {
  int zoom = 100;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      ApplianceToolbar(
        semanticLabel: 'Zoom',
        children: [
          ApplianceIconButton(
            icon: const Icon(LucideIcons.minus),
            semanticLabel: 'Zoom out',
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          ApplianceIconButton(
            icon: const Icon(LucideIcons.plus),
            semanticLabel: 'Zoom in',
            onPressed: () => setState(() => zoom += 10),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text('Zoom: $zoom%'),
    ],
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: AdjustZoom()),
  ),
);
```

## Parameters

- `children`: Zoom commands in reading order.
- `semanticLabel`: Names the group for assistive technology.

API: [ApplianceToolbar](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceToolbar-class.html)

## Shared behaviour

- **Keyboard and focus.** Use Tab to reach the group. Depending on the look, move between its controls with Tab or the horizontal arrows, then activate the desired command.
- **Screen readers.** The commands have separate names. Read the percentage below the group to check the result.
- **Direction and type.** The pair follows reading order. Try a phone’s width at 200% text to see how each command fits its button.
