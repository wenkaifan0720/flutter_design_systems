# Split button: `StudioSplitKey`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`StudioButton`](button.md) for an action without variants.
- [`StudioMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`StudioSplitKey(…)`

- `required Widget label`: The label of the first button.
- `required VoidCallback? onPressed`: Called when the first button is pressed; null disables it.
- `required List<StudioMenuItem> actions`: The actions in the menu.
- `bool lit = false`: Whether both look as the main button does.
- `String? menuLabel`: The name of the narrow button for a screen reader; null says "More options" in the user's language.

## Its pieces

`StudioMenuItem(…)`: An action in a menu.

- `required Widget label`: The label: a `Text` or any widget.
- `required VoidCallback? onPressed`: Called when it is chosen; null disables it.
- `Widget? icon`: An icon before the label.
- `String? semanticLabel`: The name for a screen reader and for finding it by typing; null uses the text of `label`.
- `bool? checked`: Whether it is the current choice, with a light at its end that is on or off.
- `String? shortcut`: The keyboard shortcut to show at the end, as `⌘ R`.
- `bool isDestructiveAction = false`: Whether it destroys something; its label is then in the danger colour.

## Choose how to save

Press Save to save the draft. Open the menu beside it and choose Save a copy instead.

```dart
import 'package:studio_ui/studio_ui.dart';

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
      StudioSplitKey(
        label: Text('Save'),
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          StudioMenuItem(
            label: Text('Save a copy'),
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
