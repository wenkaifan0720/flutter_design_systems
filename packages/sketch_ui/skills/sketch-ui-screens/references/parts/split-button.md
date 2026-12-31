# Split button: `SketchSplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`SketchButton`](button.md) for an action without variants.
- [`SketchMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`SketchSplitButton(…)`

- `required Widget label`: The label of the first button.
- `required VoidCallback? onPressed`: Called when the first button is pressed; null disables it, but not the menu.
- `required List<RawSplitAction> actions`: The menu's actions.
- `String? menuLabel`: The name of the menu's button for a screen reader.
- `String? semanticLabel`: The name of the first button for a screen reader; null uses the text of `label`.
- `SketchStyle? menuStyle`: The style of the menu, as `SketchMenu.style`; it overrides `SketchThemeData.menuStyle`.

`SketchSplitButton.primary(…)`: A button filled with the accent colour and a menu, for the main action of a screen.

## Choose how to save

Press Save to save the draft. Open the menu beside it and choose Save a copy instead.

```dart
import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core/ui_core.dart';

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
      SketchSplitButton(
        label: Text('Save'),
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          RawSplitAction(
            label: 'Save a copy',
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
