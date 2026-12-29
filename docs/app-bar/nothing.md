# App bar in Nothing OS

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/nothing.md) for the tools that work on the content.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/nothing.md) for all the commands of a desktop app.
- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/nothing.md) for the name of one part of a page.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Save a note from the app bar

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
      NothingAppBar(
        title: const Text('Notes'),
        actions: [
          NothingButton(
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
  const NothingApp(
    home: Center(child: SaveNote()),
  ),
);
```

## Parameters

- `title`: The title of the page.
- `leading`: A button before the title. When null, a Back button shows if there is a page to go back to.
- `actions`: Buttons at the end of the bar.
- `automaticallyImplyLeading`: Whether to show a Back button when there is a page to go back to.
- `maxWidth`: How far apart the title and the buttons stand at most, in the middle of a wide window. `double.infinity` puts them at the edges of the window.

API: [NothingAppBar](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingAppBar-class.html)

## Shared behaviour

- **Keyboard and focus.** The bar takes no focus of its own. Its actions are Tab stops, in reading order.
- **Screen readers.** Give every action that only shows an icon a name: the name is what is read.
- **Direction and type.** The actions stand at the reading end, so they change sides in right-to-left text. At 200% text they share the width with the title: keep the title short and the actions few.
