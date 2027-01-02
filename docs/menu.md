# Menu

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select.md) for an answer in a form.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet.md) for the commands on one item on a phone.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover.md) for a note or a control of another kind.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/cupertino.md).

## Choose a sort order

On a phone it is a sheet of actions.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class SortFiles extends StatefulWidget {
  const SortFiles({super.key});
  @override
  State<SortFiles> createState() => _SortFilesState();
}

class _SortFilesState extends State<SortFiles> {
  String order = 'Name';
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      AntDropdown(
        semanticLabel: 'Sort files',
        items: [
          for (final sort in ['Name', 'Date'])
            AntDropdownItem(
              label: sort,
              checked: order == sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        builder: (_, anchor) => AntButton(
          onPressed: anchor.toggle,
          child: const Text('Sort files'),
        ),
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: SortFiles()),
  ),
);
```

## Parameters

- `items`: The entries, in order.
- `builder`: Builds the button.
- `alignEnd`: Whether the end of the menu is at the end of the button, for a button at the end of a row.
- `semanticLabel`: The name for a screen reader.

API: [AntDropdown](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntDropdown-class.html)

## Parameters of AntContextMenu

- `items`: The entries, in order.
- `child`: The widget that has the menu.

API: [AntContextMenu](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntContextMenu-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space opens the menu. Up and Down go through it, Enter runs a command, and Escape closes the menu. The focus goes back to the button. In most design systems a letter goes to the next command that begins with it.
- **Screen readers.** Each command is read with its label. Name the button by what the menu is for.
- **Direction and type.** The menu begins at the reading start of its button, and takes the side with room.
