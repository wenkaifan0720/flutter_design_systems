# App bar in Backlit

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/backlit.md) for the tools that work on the content.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/backlit.md) for all the commands of a desktop app.
- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/backlit.md) for the name of one part of a page.

Package: [`backlit_ui`](https://pub.dev/packages/backlit_ui), added with `flutter pub add backlit_ui`. Setup, styles and palettes: [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/backlit.md).

## Save a note from the app bar

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
      BacklitAppBar(
        title: const Text('Notes'),
        actions: [
          BacklitButton(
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
  const BacklitApp(
    home: Center(child: SaveNote()),
  ),
);
```

## Parameters

- `title`: The page's name.
- `leading`: A button before the title; null shows Back when the route can pop.
- `actions`: Buttons at the end of the bar.
- `automaticallyImplyLeading`: Whether a Back button shows when the route can pop.

API: [BacklitAppBar](https://pub.dev/documentation/backlit_ui/latest/backlit_ui/BacklitAppBar-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Save and activate it. Read the result below the bar.
- **Screen readers.** Inspect the bar’s title and the name of its action, then move past the bar to the saved state.
- **Direction and type.** Change direction to see which edge holds Save. At phone width and 200% text, inspect the space shared by the title and action.
