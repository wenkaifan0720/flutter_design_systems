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

- `label`: The main action's label.
- `onPressed`: The main action; null turns the main part off (the menu stays).
- `actions`: The menu's actions.
- `menuLabel`: The menu part's name to a screen reader.
- `style`: Overrides, over the theme's style for its kind: `RawStyle.backgroundColor`, `RawStyle.sideColor`, `RawStyle.foregroundColor`, `RawStyle.corners`.

API: [SketchSplitButton](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchSplitButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space runs the action. Down opens the menu from either half, the arrow keys go through it, and Escape closes it. The focus goes back to the half that opened it.
- **Screen readers.** The two halves are read apart: the action by its words, and the other as the button of a menu.
- **Direction and type.** The half with the menu stands at the reading end.
