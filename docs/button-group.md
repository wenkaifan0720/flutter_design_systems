# Button group

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [Toggle group](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group.md) for options that stay on.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar.md) for a longer set of tools.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button.md) for one main action and its variants.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/cupertino.md).

## Adjust zoom

It can also join a select, a text field and the button that sends them.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
      Semantics(
        container: true,
        explicitChildNodes: true,
        label: 'Zoom',
        child: AntCompact(
          children: [
            AntButton.icon(
              icon: const AntIcon(AntIcons.zoomOutOutlined),
              semanticLabel: 'Zoom out',
              onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
            ),
            AntButton.icon(
              icon: const AntIcon(AntIcons.zoomInOutlined),
              semanticLabel: 'Zoom in',
              onPressed: () => setState(() => zoom += 10),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Text('Zoom: $zoom%'),
    ],
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: AdjustZoom()),
  ),
);
```

## Parameters

- `children`: The controls.

API: [AntCompact](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntCompact-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems Tab goes from button to button. In the others the group is one Tab stop, and the arrow keys do. Enter or Space presses the one with the focus.
- **Screen readers.** Each button is read with a name of its own. Give one that only shows a sign, such as a plus, a name too.
- **Direction and type.** The first button is at the reading start, on the right in right-to-left text.
