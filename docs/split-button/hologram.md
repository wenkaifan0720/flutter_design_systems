# Split button in Hologram

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/hologram.md) for an action without variants.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/hologram.md) when no variant is wanted more than the others.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Choose how to save

`HologramSplitButton.primary` is the dense projection for a screen's main action.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
      HologramSplitButton.primary(
        label: 'Save',
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          HologramSplitAction(
            label: 'Save a copy',
            onPressed: () => setState(() => result = 'Copy saved'),
          ),
          HologramSplitAction(
            label: 'Save as template',
            onPressed: () => setState(() => result = 'Template saved'),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text(result),
    ],
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: SaveOptions()),
  ),
);
```

## Parameters

- `label`: The main key's words.
- `onPressed`: The main key's press; null turns it off.
- `actions`: The menu's commands: `HologramSplitAction`s, each with a label and a press.
- `icon`: The main key's glyph.
- `menuLabel`: What a screen reader calls the menu key.
- `style`: Overrides, over `HologramThemeData.splitButtonStyle`.

API: [HologramSplitButton](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramSplitButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space runs the action. Down opens the menu from either half, the arrow keys go through it, and Escape closes it. The focus goes back to the half that opened it.
- **Screen readers.** The two halves are read apart: the action by its words, and the other as the button of a menu.
- **Direction and type.** The half with the menu stands at the reading end.
