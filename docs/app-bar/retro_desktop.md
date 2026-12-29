# App bar in Retro Desktop

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/retro_desktop.md) for the tools that work on the content.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/retro_desktop.md) for all the commands of a desktop app.
- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/retro_desktop.md) for the name of one part of a page.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Save a note from the app bar

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class SaveNote extends StatefulWidget {
  const SaveNote({super.key});
  @override
  State<SaveNote> createState() => _SaveNoteState();
}

class _SaveNoteState extends State<SaveNote> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RetroDesktopAppBar(
          title: Text('Notes'),
          actions: [
            RetroDesktopButton(
              Text('Save'),
              onPressed: () => setState(() => saved = true),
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
  const RetroDesktopApp(
    home: Center(child: SaveNote()),
  ),
);
```

## Parameters

- `title`: Identifies the current screen.
- `actions`: Widgets at the action end of the bar.

API: [RetroDesktopAppBar](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopAppBar-class.html)

## Shared behaviour

- **Keyboard and focus.** The bar takes no focus of its own. Its actions are Tab stops, in reading order.
- **Screen readers.** Give every action that only shows an icon a name: the name is what is read.
- **Direction and type.** The actions stand at the reading end, so they change sides in right-to-left text. At 200% text they share the width with the title: keep the title short and the actions few.
