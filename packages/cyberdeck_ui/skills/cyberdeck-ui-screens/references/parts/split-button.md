# Split button: `CyberdeckSplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`CyberdeckButton`](button.md) for an action without variants.
- [`CyberdeckMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`CyberdeckSplitButton(…)`

- `required Widget label`: The label.
- `required VoidCallback? onPressed`: Called when the label is pressed; null disables that side.
- `required List<RawSplitAction> actions`: The actions in the menu.
- `String? menuLabel`: The name of the arrow for a screen reader.
- `String? semanticLabel`: The name for a screen reader; null reads the `label`.
- `MenuController? controller`: Opens and closes the menu from outside.

## Its pieces

`RawSplitAction(…)`: An item in the menu of a `RawSplitButton`.

- `required String label`: The name, also for a screen reader.
- `required VoidCallback? onPressed`: Called when it is pressed, as the menu closes; null disables it.
- `Widget? labelWidget`: Shown in place of `label`; null shows `label`.
- `Widget? leading`: Shown before the label, such as an icon; null for none.
- `bool? checked`: Whether it is checked, for an item that turns something on and off; null for one without a check.
- `Object? data`: Anything else your builder needs to draw it.

## Choose how to save

Press Save to save the draft. Open the menu beside it and choose Save a copy instead.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
      CyberdeckSplitButton(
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
