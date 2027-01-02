# Menu bar

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu.md) for the commands of one thing.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar.md) for the few tools people need all the time.
- [Command palette](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette.md) for finding a command by its name.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/cupertino.md).

## Run an editing command

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class EditNote extends StatefulWidget {
  const EditNote({super.key});
  @override
  State<EditNote> createState() => _EditNoteState();
}

class _EditNoteState extends State<EditNote> {
  bool reviewed = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 460),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AntMenuBar(
          menus: [
            AntDropdownItem(
              label: 'Edit',
              children: [
                AntDropdownItem(
                  label: 'Mark reviewed',
                  onPressed: () => setState(() => reviewed = true),
                ),
                AntDropdownItem(
                  label: 'Clear review',
                  onPressed: () => setState(() => reviewed = false),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(reviewed ? 'Reviewed' : 'Draft'),
      ],
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: EditNote()),
  ),
);
```

## Parameters

- `menus`: The menus.
- `semanticLabel`: The name for a screen reader.

API: [AntMenuBar](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntMenuBar-class.html)

## Shared behaviour

- **Keyboard and focus.** The bar is one Tab stop. Left and Right go along it, and Down, Enter or Space opens a menu. In a menu Up and Down go through the commands, a letter goes to the next that begins with it, Right opens a menu inside it or the next one, and Escape closes it.
- **Screen readers.** The bar, its menus and their commands are read by their names.
- **Direction and type.** In right-to-left text the first menu is at the right, and Left and Right change places.
