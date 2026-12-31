# Split button: `HologramSplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`HologramButton`](button.md) for an action without variants.
- [`HologramMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`HologramSplitButton(…)`

- `required String label`: The label.
- `required VoidCallback? onPressed`: Called on a tap on the button with the label; null disables it.
- `required List<RawSplitAction> actions`: The actions in the menu.
- `Widget? icon`: The icon of the button with the label.
- `String? menuLabel`: The name of the menu button for a screen reader; null uses "More options" in the user's language.

`HologramSplitButton.primary(…)`: A button for the main action of a page, with a menu.

## Choose how to save

Press Save to save the draft. Open the menu beside it and choose Save a copy instead.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
      HologramSplitButton.primary(
        label: 'Save',
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          HologramSplitAction(
            label: 'Save a copy',
            onPressed: () => setState(() => result = 'Copy saved'),
          ),
          HologramSplitAction(
            label: 'Save as template',
            onPressed: () => setState(() => result = 'Template saved'),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text(result),
    ],
  );
}
```
