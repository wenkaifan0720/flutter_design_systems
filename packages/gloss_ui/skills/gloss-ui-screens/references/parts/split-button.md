# Split button: `GlossSplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`GlossButton`](button.md) for an action without variants.
- [`GlossMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`GlossSplitButton(…)`

- `required Widget label`: The main action's label.
- `required VoidCallback? onPressed`: The main action; null disables it, and the menu stays.
- `required List<RawSplitAction> actions`: The menu's actions.
- `String? menuLabel`: The menu button's name for a screen reader.

`GlossSplitButton.filled(…)`: A split button in the accent colour, for the one main action on a screen.

## Choose how to save

Press Save to save the draft. Open the menu beside it and choose Save a copy instead.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
      GlossSplitButton(
        label: Text('Save'),
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          GlossSplitAction(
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
