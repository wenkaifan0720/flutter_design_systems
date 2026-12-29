# App bar in Art Deco

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/lacquer.md) for the tools that work on the content.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/lacquer.md) for all the commands of a desktop app.
- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/lacquer.md) for the name of one part of a page.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Save a note from the app bar

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
      LacquerAppBar(
        title: Text('Notes'),
        actions: [
          LacquerButton(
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
  const LacquerApp(
    home: Center(child: SaveNote()),
  ),
);
```

## Parameters

- `title`: The page's name.
- `onBack`: What the back button does; null, none.
- `backLabel`: The back button's name to a screen reader; when null, the locale's (`RawWidgetsLocalizations.backButtonTooltip`).
- `closes`: Whether the back button closes (a cross) rather than goes back.
- `actions`: Buttons at its end.
- `style`: Overrides, over `LacquerThemeData.appBarStyle`: background colour, foreground colour, padding, text style.

API: [LacquerAppBar](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerAppBar-class.html)

## Shared behaviour

- **Keyboard and focus.** The bar takes no focus of its own. Its actions are Tab stops, in reading order.
- **Screen readers.** Give every action that only shows an icon a name: the name is what is read.
- **Direction and type.** The actions stand at the reading end, so they change sides in right-to-left text. At 200% text they share the width with the title: keep the title short and the actions few.
