# App bar in Cyberdeck

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/cyberdeck.md) for the tools that work on the content.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/cyberdeck.md) for all the commands of a desktop app.
- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/cyberdeck.md) for the name of one part of a page.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberdeck](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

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

- `title`: The page's name.
- `onBack`: Called by the back button; null for a page with none.
- `backLabel`: What a screen reader calls the back button.
- `actions`: Icon buttons at the bar's end.
- `subtitle`: A line under the title, in the read-out typeface (a count, a code).
- `readouts`: Structured telemetry cells shown in the bar's `CyberdeckStatusStrip`.
- `style`: Overrides, over `CyberdeckThemeData.appBarStyle`.

API: [CyberdeckAppBar](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckAppBar-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Save and activate it. Read the result below the bar.
- **Screen readers.** Inspect the bar’s title and the name of its action, then move past the bar to the saved state.
- **Direction and type.** Change direction to see which edge holds Save. At phone width and 200% text, inspect the space shared by the title and action.
