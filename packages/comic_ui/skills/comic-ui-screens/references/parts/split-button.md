# Split button: `ComicSplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`ComicButton`](button.md) for an action without variants.
- [`ComicMenuAnchor`](menu.md) when no variant is wanted more than the others.

## How it is made

`ComicSplitButton(label, …)`

- `Widget label`: The label.
- `required VoidCallback? onPressed`: Called when the button is pressed; null disables it, but not the menu.
- `required List<ComicSplitAction> actions`: The actions in the menu.
- `String? menuLabel`: The menu button's name for a screen reader.

## Its pieces

`ComicSplitAction(label, …)`: An action in the menu of a `ComicSplitButton`.

- `String label`: The label.
- `required VoidCallback? onPressed`: Called when it is chosen; null disables it.
- `Widget? labelWidget`: Shown instead of `label`, which still names it for a screen reader.
- `Widget? leading`: An icon before the label.

## Choose how to save

Press Save to save the draft. Open the menu beside it and choose Save a copy instead.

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
```
