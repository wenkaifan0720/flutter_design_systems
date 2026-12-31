# Split button: `TermSplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`TermButton`](button.md) for an action without variants.
- [`TermMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`TermSplitButton(…)`

- `required Widget label`: Its label.
- `required VoidCallback? onPressed`: Called when the button is pressed; null disables it, but not its menu.
- `required List<RawSplitAction> actions`: The actions in the menu.
- `bool filled = false`: Whether it is filled, as `TermButton.filled` is.
- `String? menuLabel`: The name of the menu button for a screen reader.

## Choose how to save

Press Save to save the draft. Open the menu beside it and choose Save a copy instead.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
      TermSplitButton(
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
