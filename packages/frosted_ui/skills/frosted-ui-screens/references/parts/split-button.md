# Split button: `FrostedSplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`FrostedButton`](button.md) for an action without variants.
- [`FrostedMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`FrostedSplitButton(…)`

- `required Widget label`: Name of the primary action.
- `required VoidCallback? onPressed`: Saves the current draft.
- `required List<FrostedSplitAction> actions`: Supplies the alternate save action.
- `String? menuLabel`: What a screen reader calls the chevron and the menu it opens: what the menu offers, as "Save options".
- `bool glass = false`: Whether both halves stand on the glass (a quieter act) in place of the text colour.

## Its pieces

`FrostedSplitAction(…)`

- `required Widget label`: The row's words.
- `required VoidCallback? onPressed`: What it does; null disables the row, as ui_core's `RawSplitAction`.

## Choose how to save

Choose Save for the current draft. Open the adjacent menu and choose Save a copy to see a different confirmation.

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
