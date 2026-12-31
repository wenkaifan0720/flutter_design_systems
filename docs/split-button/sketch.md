# Split button in Sketch

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/sketch.md) for an action without variants.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/sketch.md) when no variant is wanted more than the others.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Choose how to save

```dart
import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core/ui_core.dart';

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
      SketchSplitButton(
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

void main() => runApp(
  const SketchApp(
    home: Center(child: SaveOptions()),
  ),
);
```

## Parameters

- `label`: The label of the first button.
- `onPressed`: Called when the first button is pressed; null disables it, but not the menu.
- `actions`: The menu's actions.
- `menuLabel`: The name of the menu's button for a screen reader.
- `style`: The style; it overrides `SketchThemeData.splitButtonStyle`.

API: [SketchSplitButton](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchSplitButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space runs the action. In most design systems Down opens the menu from either half. The arrow keys go through it, and Escape closes it. The focus goes back to the half that opened it.
- **Screen readers.** The two halves are read apart: the action by its label, and the other as the button of a menu.
- **Direction and type.** The half with the menu is at the reading end.
