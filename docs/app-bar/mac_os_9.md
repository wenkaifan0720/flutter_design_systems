# App bar in Mac OS 9

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/mac_os_9.md) for the tools that work on the content.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/mac_os_9.md) for all the commands of a desktop app.
- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/mac_os_9.md) for the name of one part of a page.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Save a note from the app bar

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
      MacOs9AppBar(
        title: const Text('Notes'),
        actions: [
          MacOs9Button(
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
  const MacOs9App(
    home: Center(child: SaveNote()),
  ),
);
```

## Parameters

- `title`: The title of the page.
- `icon`: A picture before the title, 16 pixels large.
- `leading`: Something before the title, instead of the back button.
- `actions`: Buttons at the end, usually `MacOs9IconButton`s.
- `automaticallyImplyLeading`: Whether it has a back button when there is a page to go back to.

API: [MacOs9AppBar](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9AppBar-class.html)

## Shared behaviour

- **Keyboard and focus.** The bar takes no focus of its own. Its actions are Tab stops, in reading order.
- **Screen readers.** Give every action that only shows an icon a name: the name is what is read.
- **Direction and type.** The actions are at the reading end, so they change sides in right-to-left text. At 200% text they share the width with the title: keep the title short and the actions few.
