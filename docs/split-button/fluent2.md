# Split button in Fluent 2

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/fluent2.md) for an action without variants.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/fluent2.md) when no variant is wanted more than the others.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent 2](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Choose how to save

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
      Fluent2SplitButton(
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          Fluent2SplitAction(
            'Save a copy',
            onPressed: () => setState(() => result = 'Copy saved'),
          ),
        ],
        child: Text('Save'),
      ),
      const SizedBox(height: 12),
      Text(result),
    ],
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: SaveOptions()),
  ),
);
```

## Parameters

- `child`: The widget shown on the control.
- `onPressed`: Saves the current draft.
- `actions`: Supplies the alternate save action.
- `menuLabel`: Names the control that opens the alternate action.

API: [Fluent2SplitButton](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2SplitButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Reach the primary action with Tab. Try the menu trigger, the arrow keys and Enter. Escape lets you leave a menu without choosing an action.
- **Screen readers.** The primary action and the menu trigger have separate names. The confirmation below the pair identifies which action ran.
- **Direction and type.** The menu trigger sits at the reading end of the pair. Open it with large text at a phone’s width to inspect its alignment and label.
