# Split button in Pixel

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/pixel_art.md) for an action without variants.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/pixel_art.md) when no variant is wanted more than the others.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Choose how to save

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
      PixelSplitButton(
        label: 'Save',
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          PixelSplitAction(
            label: 'Save a copy',
            onPressed: () => setState(() => result = 'Copy saved'),
          ),
        ],
      ),
      const PixelGapY(6),
      Text(result),
    ],
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: SaveOptions()),
  ),
);
```

## Parameters

- `label`: The main action's label.
- `onPressed`: Called when the button is pressed; null disables it, but not the menu.
- `actions`: The actions in the menu.
- `menuLabel`: The menu button's name for a screen reader.

API: [PixelSplitButton](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelSplitButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space runs the action. In most design systems Down opens the menu from either half. The arrow keys go through it, and Escape closes it. The focus goes back to the half that opened it.
- **Screen readers.** The two halves are read apart: the action by its label, and the other as the button of a menu.
- **Direction and type.** The half with the menu is at the reading end.
