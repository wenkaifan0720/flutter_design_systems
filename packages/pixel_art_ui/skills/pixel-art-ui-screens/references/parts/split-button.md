# Split button: `PixelSplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`PixelButton`](button.md) for an action without variants.
- [`PixelMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`PixelSplitButton(…)`

- `required String label`: The main action's label.
- `required VoidCallback? onPressed`: Called when the button is pressed; null disables it, but not the menu.
- `required List<RawSplitAction> actions`: The actions in the menu.
- `Widget? icon`: An icon before the label.
- `String? menuLabel`: The menu button's name for a screen reader.

`PixelSplitButton.primary(…)`: A split button in the main colour, for the main action of a page.

Used with it: [`PixelGapY`](page.md).

## Choose how to save

Press Save to save the draft. Open the menu beside it and choose Save a copy instead.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
      PixelSplitButton(
        label: 'Save',
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          PixelSplitAction(
            label: 'Save a copy',
            onPressed: () => setState(() => result = 'Copy saved'),
          ),
        ],
      ),
      const PixelGapY(6),
      Text(result),
    ],
  );
}
```
