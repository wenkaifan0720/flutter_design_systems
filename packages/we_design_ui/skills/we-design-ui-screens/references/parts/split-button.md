# Split button: `WeSplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`WeButton`](button.md) for an action without variants.
- [`WeMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`WeSplitButton(…)`

- `required String label`: The label.
- `required VoidCallback? onPressed`: Called when the label is pressed; null disables it.
- `required List<RawSplitAction> actions`: The actions in the menu.
- `Widget? icon`: An icon before the label.
- `String? menuLabel`: The name of the arrow for a screen reader.
- `WeStyle? menuStyle`: The style of the menu, over `WeThemeData.menuStyle`.

`WeSplitButton.primary(…)`: A green button, for the main action of a page.

## Choose how to save

Press Save to save the draft. Open the menu beside it and choose Save a copy instead.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
      WeSplitButton(
        label: 'Save',
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          WeSplitAction(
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
