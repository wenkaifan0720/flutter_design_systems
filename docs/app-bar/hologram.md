# App bar in Hologram

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/hologram.md) for the tools that work on the content.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/hologram.md) for all the commands of a desktop app.
- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/hologram.md) for the name of one part of a page.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Save a note from the app bar

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
      HologramAppBar(
        title: const Text('Notes'),
        actions: [
          HologramButton(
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
  const HologramApp(
    home: Center(child: SaveNote()),
  ),
);
```

## Parameters

- `title`: The title of the page, on one line.
- `leading`: What is at the start instead of the back button.
- `actions`: The buttons at the end.
- `automaticallyImplyLeading`: Whether there is a back button when the page can be closed and `leading` is null.
- `style`: Its style, over `HologramThemeData.appBarStyle`.

API: [HologramAppBar](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramAppBar-class.html)

## Shared behaviour

- **Keyboard and focus.** The bar takes no focus of its own. Its actions are Tab stops, in reading order.
- **Screen readers.** Give every action that only shows an icon a name: the name is what is read.
- **Direction and type.** The actions stand at the reading end, so they change sides in right-to-left text. At 200% text they share the width with the title: keep the title short and the actions few.
