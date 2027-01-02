# Split button

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button.md) for an action without variants.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu.md) when no variant is wanted more than the others.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/cupertino.md).

## Choose how to save

Ant Design has no split button. Join a button and the button of a menu in an `AntCompact`.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class SaveOptions extends StatefulWidget {
  const SaveOptions({super.key});

  @override
  State<SaveOptions> createState() => _SaveOptionsState();
}

class _SaveOptionsState extends State<SaveOptions> {
  String result = 'Unsaved draft';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      // Two buttons joined into one: the second opens the other actions.
      AntCompact(
        children: [
          AntButton(
            onPressed: () => setState(() => result = 'Draft saved'),
            child: const Text('Save'),
          ),
          AntDropdown(
            alignEnd: true,
            semanticLabel: 'Save options',
            items: [
              AntDropdownItem(
                label: 'Save a copy',
                onPressed: () => setState(() => result = 'Copy saved'),
              ),
            ],
            builder: (_, menu) => AntButton.icon(
              icon: const AntIcon(AntIcons.downOutlined),
              semanticLabel: 'Save options',
              onPressed: menu.toggle,
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text(result),
    ],
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: SaveOptions()),
  ),
);
```

## Parameters

- `children`: The controls.

API: [AntCompact](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntCompact-class.html)

## Parameters of AntDropdown

- `items`: The entries, in order.
- `builder`: Builds the button.
- `alignEnd`: Whether the end of the menu is at the end of the button, for a button at the end of a row.

API: [AntDropdown](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntDropdown-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space runs the action. In most design systems Down opens the menu from either half. The arrow keys go through it, and Escape closes it. The focus goes back to the half that opened it.
- **Screen readers.** The two halves are read apart: the action by its label, and the other as the button of a menu.
- **Direction and type.** The half with the menu is at the reading end.
