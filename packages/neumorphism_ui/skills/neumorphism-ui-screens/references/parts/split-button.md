# Split button: `NeumorphicSplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`NeumorphicButton`](button.md) for an action without variants.
- [`showNeumorphicMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`NeumorphicSplitButton(…)`

- `required Widget label`: The label of the first button.
- `required VoidCallback? onPressed`: Called when the first button is pressed; null disables it, but not the menu.
- `required List<NeumorphicSplitAction> actions`: The menu's actions.
- `String? menuLabel`: The name of the menu's button for a screen reader; null says "More options" in the user's language.

## Its pieces

`NeumorphicSplitAction(…)`: An action in the menu of a `NeumorphicSplitButton`.

- `required Widget label`: The label.
- `required VoidCallback? onPressed`: Called when it is picked, after the menu has closed; null disables it.
- `Widget? icon`: An icon before the label.

## Choose how to save

Press Save to save the draft. Open the menu beside it and choose Save a copy instead.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
      NeumorphicSplitButton(
        label: Text('Save'),
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          NeumorphicSplitAction(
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
