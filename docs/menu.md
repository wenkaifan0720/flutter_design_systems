# Menu

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select.md) for an answer in a form.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet.md) for the commands on one item on a phone.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover.md) for a note or a control of another kind.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/cupertino.md).

## Choose a sort order

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
      ApplianceMenu(
        semanticLabel: 'Sort files',
        entries: [
          for (final sort in ['Name', 'Date'])
            RawMenuEntry(
              label: sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        builder: (_, anchor) => ApplianceButton(
          onPressed: anchor.toggle,
          child: Text('Sort files'),
        ),
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: SortFiles()),
  ),
);
```

## Parameters

- `entries`: The commands available in the menu.
- `builder`: Builds the menu trigger.
- `semanticLabel`: Names the open menu.

API: [ApplianceMenu](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceMenu-class.html)

## Shared behaviour

- **Keyboard and focus.** Open the menu with Enter. Use the arrow keys or Tab to reach a choice and activate it. Try Escape to dismiss without choosing.
- **Screen readers.** Read the two named options, then read the new sort order beneath the trigger.
- **Direction and type.** Menu labels use the surrounding direction and text size. On a narrow screen check the placement relative to the trigger.
