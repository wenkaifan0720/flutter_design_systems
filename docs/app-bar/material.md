# App bar in Material (Flutter)

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/material.md) for the tools that work on the content.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/material.md) for all the commands of a desktop app.
- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/material.md) for the name of one part of a page.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Save a note from the app bar

```dart
import 'package:material_ui/material_ui.dart';

class SaveNote extends StatefulWidget {
  const SaveNote({super.key});
  @override
  State<SaveNote> createState() => _SaveNoteState();
}

class _SaveNoteState extends State<SaveNote> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppBar(
          automaticallyImplyLeading: false,
          title: const Text('Notes'),
          actions: [
            TextButton(
              onPressed: () => setState(() => saved = true),
              child: const Text('Save'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(saved ? 'Saved' : 'Unsaved'),
      ],
    ),
  );
}

void main() => runApp(
  const MaterialApp(
    home: Scaffold(body: Center(child: SaveNote())),
  ),
);
```

## Parameters

- `title`: The bar's heading, usually a Text.
- `actions`: Widgets after the title, such as buttons.
- `leading`: A widget before the title; by default a back or menu button.
- `automaticallyImplyLeading`: Whether to add that back or menu button when leading is null.
- `centerTitle`: Whether the title sits in the middle.
- `bottom`: A widget under the bar, usually a TabBar.

API: [AppBar](https://pub.dev/documentation/material_ui/latest/material_ui/AppBar-class.html)

## Shared behaviour

- **Keyboard and focus.** The bar takes no focus of its own. Its actions are Tab stops, in reading order.
- **Screen readers.** Give every action that only shows an icon a name: the name is what is read.
- **Direction and type.** The actions stand at the reading end, so they change sides in right-to-left text. At 200% text they share the width with the title: keep the title short and the actions few.
