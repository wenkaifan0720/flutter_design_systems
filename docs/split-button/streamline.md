# Split button in Streamline

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/streamline.md) for an action without variants.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/streamline.md) when no variant is wanted more than the others.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Choose how to save

Two keys in one bezel: the main action and a chevron key that opens its menu.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
      StreamlineSplitButton(
        label: 'Save',
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          StreamlineSplitAction(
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
  const StreamlineApp(
    home: Center(child: SaveOptions()),
  ),
);
```

## Parameters

- `label`: The label of the first button.
- `onPressed`: Called when the first button is pressed; null disables it.
- `actions`: The actions in the menu.
- `icon`: An icon before the label.
- `menuLabel`: The name of the menu's button for a screen reader.

API: [StreamlineSplitButton](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineSplitButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space runs the action. Down opens the menu from either half, the arrow keys go through it, and Escape closes it. The focus goes back to the half that opened it.
- **Screen readers.** The two halves are read apart: the action by its words, and the other as the button of a menu.
- **Direction and type.** The half with the menu stands at the reading end.
