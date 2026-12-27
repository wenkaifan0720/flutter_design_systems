# Split button in Brutalism

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/brutal.md) for an action without variants.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/brutal.md) when no variant is wanted more than the others.

Package: [`brutal_ui`](https://pub.dev/packages/brutal_ui), added with `flutter pub add brutal_ui`. Setup, styles and palettes: [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal.md).

## Choose how to save

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
      BrutalSplitButton(
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          BrutalMenuItem(
            label: Text('Save a copy'),
            onPressed: () => setState(() => result = 'Copy saved'),
          ),
        ],
        child: const Text('Save'),
      ),
      const SizedBox(height: 12),
      Text(result),
    ],
  );
}

void main() => runApp(
  const BrutalApp(
    home: Center(child: SaveOptions()),
  ),
);
```

## Parameters

- `child`: The widget shown on the control.
- `onPressed`: Saves the current draft.
- `actions`: Supplies the alternate save action.
- `menuLabel`: Names the control that opens the alternate action.

API: [BrutalSplitButton](https://pub.dev/documentation/brutal_ui/latest/brutal_ui/BrutalSplitButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Reach the primary action with Tab. Try the menu trigger, the arrow keys and Enter. Escape lets you leave a menu without choosing an action.
- **Screen readers.** The primary action and the menu trigger have separate names. The confirmation below the pair identifies which action ran.
- **Direction and type.** The menu trigger sits at the reading end of the pair. Open it with large text at a phone’s width to inspect its alignment and label.
