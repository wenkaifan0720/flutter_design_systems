# Split button: `FrostedSplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`FrostedButton`](button.md) for an action without variants.
- [`FrostedMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`FrostedSplitButton(…)`

- `required Widget label`: The label of the button.
- `required VoidCallback? onPressed`: Called when the button is pressed; null disables it.
- `required List<FrostedSplitAction> actions`: The actions of the menu.
- `String? menuLabel`: The name of the menu and of the arrow that opens it for a screen reader, as "Save options"; null uses "More options" in the reader's language.
- `bool glass = false`: Whether it is of glass instead of dark, for an action of lesser importance.

## Its pieces

`FrostedSplitAction(…)`: An action in the menu of a `FrostedSplitButton`.

- `required Widget label`: The label.
- `required VoidCallback? onPressed`: Called when it is pressed; null disables it.

## Choose how to save

Press Save to save the draft. Open the menu beside it and choose Save a copy instead.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
      FrostedSplitButton(
        label: Text('Save'),
        onPressed: () => setState(() => result = 'Draft saved'),
        actions: [
          FrostedSplitAction(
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
