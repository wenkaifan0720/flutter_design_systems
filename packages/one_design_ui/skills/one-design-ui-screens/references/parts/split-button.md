# Split button: `OneSplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`OneButton`](button.md) for an action without variants.
- [`OneMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`OneSplitButton(…)`

- `required String label`: The label.
- `required VoidCallback? onPressed`: Called when the label is pressed; null disables that side.
- `required List<RawSplitAction> actions`: The actions in the menu.
- `Widget? icon`: The icon before the label.
- `String? menuLabel`: The name of the arrow for a screen reader.
- `OneButtonSize size = OneButtonSize.medium`: Its size.
- `OneStyle? menuStyle`: The style of the menu, over `OneThemeData.menuStyle`.

`OneSplitButton.primary(…)`: A main button, in the accent colour.

## Its pieces

`OneButtonSize`: `large`, `medium`, `small`

## Choose how to save

Press Save to save the draft. Open the menu beside it and choose Save a copy instead.

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
      OneSplitButton(
        label: 'Save',
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          OneSplitAction(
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
