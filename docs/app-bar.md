# App bar

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar.md) for the tools that work on the content.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar.md) for all the commands of a desktop app.
- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header.md) for the name of one part of a page.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/cupertino.md).

## Save a note from the app bar

```dart
import 'package:appliance_ui/appliance_ui.dart';

class SaveNote extends StatefulWidget {
  const SaveNote({super.key});
  @override
  State<SaveNote> createState() => _SaveNoteState();
}

class _SaveNoteState extends State<SaveNote> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      ApplianceAppBar(
        title: Text('Notes'),
        actions: [
          ApplianceButton(
            child: Text('Save'),
            onPressed: () => setState(() => saved = true),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text(saved ? 'Saved' : 'Unsaved'),
    ],
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: SaveNote()),
  ),
);
```

## Parameters

- `title`: Identifies the current screen.
- `actions`: Widgets at the action end of the bar.

API: [ApplianceAppBar](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceAppBar-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Save and activate it. Read the result below the bar.
- **Screen readers.** Inspect the bar’s title and the name of its action, then move past the bar to the saved state.
- **Direction and type.** Change direction to see which edge holds Save. At phone width and 200% text, inspect the space shared by the title and action.
