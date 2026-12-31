# App bar in Frosted Glass

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/frosted.md) for the tools that work on the content.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/frosted.md) for all the commands of a desktop app.
- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/frosted.md) for the name of one part of a page.

Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`. Setup, styles and palettes: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md).

## Save a note from the app bar

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
      FrostedAppBar(
        title: Text('Notes'),
        actions: [
          FrostedButton(
            onPressed: () => setState(() => saved = true),
            child: Text('Save'),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text(saved ? 'Saved' : 'Unsaved'),
    ],
  );
}

void main() => runApp(
  const FrostedApp(
    home: Center(child: SaveNote()),
  ),
);
```

## Parameters

- `title`: The title of the page.
- `actions`: The buttons of the page, before the bell and the avatar: two at most.

API: [FrostedAppBar](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedAppBar-class.html)

## Shared behaviour

- **Keyboard and focus.** The bar takes no focus of its own. Its actions are Tab stops, in reading order.
- **Screen readers.** Give every action that only shows an icon a name: the name is what is read.
- **Direction and type.** The actions stand at the reading end, so they change sides in right-to-left text. At 200% text they share the width with the title: keep the title short and the actions few.
