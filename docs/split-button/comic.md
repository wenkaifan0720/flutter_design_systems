# Split button in Comic

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/comic.md) for an action without variants.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/comic.md) when no variant is wanted more than the others.

Package: [`comic_ui`](https://pub.dev/packages/comic_ui), added with `flutter pub add comic_ui`. Setup, styles and palettes: [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic.md).

## Choose how to save

```dart
import 'package:comic_ui/comic_ui.dart';

class SaveOptions extends StatefulWidget {
  const SaveOptions({super.key});

  @override
  State<SaveOptions> createState() => _SaveOptionsState();
}

class _SaveOptionsState extends State<SaveOptions> {
  String result = 'Unsaved draft';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      ComicSplitButton(
        Text('Save'),
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          ComicSplitAction(
            'Save a copy',
            onPressed: () => setState(() => result = 'Copy saved'),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text(result),
    ],
  );
}

void main() => runApp(
  const ComicApp(
    home: Center(child: SaveOptions()),
  ),
);
```

## Parameters

- `label`: Name of the primary action.
- `onPressed`: Saves the current draft.
- `actions`: Supplies the alternate save action.
- `menuLabel`: Names the control that opens the alternate action.

API: [ComicSplitButton](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicSplitButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Reach the primary action with Tab. Try the menu trigger, the arrow keys and Enter. Escape lets you leave a menu without choosing an action.
- **Screen readers.** The primary action and the menu trigger have separate names. The confirmation below the pair identifies which action ran.
- **Direction and type.** The menu trigger sits at the reading end of the pair. Open it with large text at a phone’s width to inspect its alignment and label.
