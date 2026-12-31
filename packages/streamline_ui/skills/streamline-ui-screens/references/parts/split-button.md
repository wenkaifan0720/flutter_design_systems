# Split button: `StreamlineSplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`StreamlineButton`](button.md) for an action without variants.
- [`StreamlineMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`StreamlineSplitButton(…)`

- `required String label`: The label of the first button.
- `required VoidCallback? onPressed`: Called when the first button is pressed; null disables it.
- `required List<RawSplitAction> actions`: The actions in the menu.
- `Widget? icon`: An icon before the label.
- `String? menuLabel`: The name of the menu's button for a screen reader.

`StreamlineSplitButton.primary(…)`: A button in the accent colour, for the main action of a screen, with a menu of `actions`.

## Choose how to save

Press Save to save the draft. Open the menu beside it and choose Save a copy instead.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
      StreamlineSplitButton(
        label: 'Save',
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          StreamlineSplitAction(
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
