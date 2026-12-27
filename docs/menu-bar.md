# Menu bar

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu.md) for the commands of one thing.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar.md) for the few tools people need all the time.
- [Command palette](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette.md) for finding a command by its name.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/cupertino.md).

## Run an editing command

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        ApplianceMenuBar(
          menus: [
            RawMenuEntry(
              label: 'Edit',
              children: [
                RawMenuEntry(
                  label: 'Mark reviewed',
                  onPressed: () => setState(() => reviewed = true),
                ),
                RawMenuEntry(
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
  const ApplianceApp(
    home: Center(child: EditNote()),
  ),
);
```

## Parameters

- `menus`: Top-level menus and their ordered commands.

API: [ApplianceMenuBar](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceMenuBar-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Edit and open its menu. Move to a command, press Enter to run it or Escape to dismiss the menu.
- **Screen readers.** Read the menu name, then the commands available while it is open. The note’s status records the result.
- **Direction and type.** In RTL, inspect where the menu opens relative to Edit. Try both commands with larger text at a phone’s width.
