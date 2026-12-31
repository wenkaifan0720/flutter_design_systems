# App bar in Cyberpunk

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/cyberdeck.md) for the tools that work on the content.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/cyberdeck.md) for all the commands of a desktop app.
- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/cyberdeck.md) for the name of one part of a page.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Save a note from the app bar

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
      CyberdeckAppBar(
        title: Text('Notes'),
        actions: [
          CyberdeckButton(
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
  const CyberdeckApp(
    home: Center(child: SaveNote()),
  ),
);
```

## Parameters

- `title`: The title.
- `onBack`: Called when the back button is pressed; null shows none.
- `backLabel`: The name of the back button for a screen reader; null takes `RawWidgetsLocalizations.backButtonTooltip`, in the app's language.
- `actions`: The buttons at the end.
- `subtitle`: A line below the title.
- `readouts`: Values below the title, as a `CyberdeckStatusStrip`.
- `style`: Its style, over `CyberdeckThemeData.appBarStyle`: `sideColor` or `side` is the line below it, and `foregroundColor` and `textStyle` are for the title.

API: [CyberdeckAppBar](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckAppBar-class.html)

## Shared behaviour

- **Keyboard and focus.** The bar takes no focus of its own. Its actions are Tab stops, in reading order.
- **Screen readers.** Give every action that only shows an icon a name: the name is what is read.
- **Direction and type.** The actions stand at the reading end, so they change sides in right-to-left text. At 200% text they share the width with the title: keep the title short and the actions few.
