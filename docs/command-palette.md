# Command palette

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar.md) for showing which commands there are.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field.md) for finding an item in a list.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/cupertino.md).

## Find a note command

```dart
import 'package:appliance_ui/appliance_ui.dart';

class FindCommand extends StatefulWidget {
  const FindCommand({super.key});
  @override
  State<FindCommand> createState() => _FindCommandState();
}

class _FindCommandState extends State<FindCommand> {
  bool reviewed = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      ApplianceButton(
        child: Text('Commands'),
        onPressed: () => showApplianceCommandPalette(
          context: context,
          commands: [
            RawCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            RawCommand(
              label: 'Reset note',
              onPressed: () => setState(() => reviewed = false),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Text(reviewed ? 'Reviewed' : 'Draft'),
    ],
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: FindCommand()),
  ),
);
```

## Parameters

- `commands`: Searchable action names and callbacks.
- `hintText`: Prompt in the search field.

API: [ApplianceCommandPalette](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceCommandPalette-class.html)

## Shared behaviour

- **Keyboard and focus.** Activate Commands and type a few letters. Use the arrows to highlight a match, Enter to run it, and Escape to return without choosing.
- **Screen readers.** Inspect the search field, matching command names and focused result. Read the note’s status after the palette closes.
- **Direction and type.** Try the open palette in RTL at phone width. At 200% text, check both the search field and the matching action.
