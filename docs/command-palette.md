# Command palette

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar.md) for showing which commands there are.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field.md) for finding an item in a list.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/cupertino.md).

## Find a note command

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
      AntButton(
        onPressed: () => showAntCommandPalette(
          context: context,
          commands: [
            AntCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            AntCommand(
              label: 'Reset note',
              onPressed: () => setState(() => reviewed = false),
            ),
          ],
        ),
        child: const Text('Commands'),
      ),
      const SizedBox(height: 12),
      Text(reviewed ? 'Reviewed' : 'Draft'),
    ],
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: FindCommand()),
  ),
);
```

## Parameters

- `context`: A context inside the app, below its navigator.
- `commands`: The commands to search.
- `hintText`: The hint in the empty search field.

API: [showAntCommandPalette](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/showAntCommandPalette.html)

## Shared behaviour

- **Keyboard and focus.** The focus stays in the field. Up and Down go through the commands, round the ends, Enter closes the palette and runs the marked one, and Escape closes it. The focus then goes back to where it was.
- **Screen readers.** Each command is read as the arrow keys reach it, and the number of results as it changes.
- **Direction and type.** With the keyboard on the screen the list gets lower, so that the field stays in sight.
