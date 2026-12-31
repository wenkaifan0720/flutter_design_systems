# Split button: `ClaySplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`ClayButton`](button.md) for an action without variants.
- [`ClayMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`ClaySplitButton(…)`

- `required Widget label`: The label of the first button.
- `required VoidCallback? onPressed`: Called when the first button is pressed; null disables it, but not the menu.
- `required List<RawSplitAction> actions`: The menu's actions.
- `String? menuLabel`: The name of the menu's button for a screen reader.

`ClaySplitButton.filled(…)`: In the accent colour, for the main action of a screen.

## Choose how to save

Press Save to save the draft. Open the menu beside it and choose Save a copy instead.

```dart
import 'package:clay_ui/clay_ui.dart';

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
      ClaySplitButton(
        label: Text('Save'),
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          ClaySplitAction(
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
