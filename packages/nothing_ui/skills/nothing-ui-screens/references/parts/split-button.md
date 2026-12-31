# Split button: `NothingSplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`NothingButton`](button.md) for an action without variants.
- [`NothingMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`NothingSplitButton(…)`

- `required String label`: The label.
- `required VoidCallback? onPressed`: Called when the label is pressed; null disables that side.
- `required List<RawSplitAction> actions`: The actions in the menu.
- `Widget? icon`: The icon before the label.
- `String? menuLabel`: The name of the arrow for a screen reader.
- `NothingStyle? menuStyle`: The style of the menu, over `NothingThemeData.menuStyle`.

`NothingSplitButton.primary(…)`: A main button, which is filled.

## Choose how to save

Press Save to save the draft. Open the menu beside it and choose Save a copy instead.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
      NothingSplitButton(
        label: 'Save',
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          NothingSplitAction(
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
