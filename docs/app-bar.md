# App bar

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar.md) for the tools that work on the content.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar.md) for all the commands of a desktop app.
- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header.md) for the name of one part of a page.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/cupertino.md).

## Save a note from the app bar

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
      AntNavBar(
        title: const Text('Notes'),
        actions: [
          AntButton(
            onPressed: () => setState(() => saved = true),
            child: const Text('Save'),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text(saved ? 'Saved' : 'Unsaved'),
    ],
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: SaveNote()),
  ),
);
```

## Parameters

- `title`: The title of the page.
- `subtitle`: A second line below the title.
- `leading`: What is before the title, instead of the back button.
- `actions`: The actions at the end, usually `AntNavBarAction`s.
- `automaticallyImplyLeading`: Whether it has a back button when the page can go back.
- `backLabel`: A text beside the back button.
- `line`: Whether there is a line below it.

API: [AntNavBar](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntNavBar-class.html)

## Shared behaviour

- **Keyboard and focus.** The bar takes no focus of its own. Its actions are Tab stops, in reading order.
- **Screen readers.** Give every action that only shows an icon a name: the name is what is read.
- **Direction and type.** The actions are at the reading end, so they change sides in right-to-left text. At 200% text they share the width with the title: keep the title short and the actions few.
