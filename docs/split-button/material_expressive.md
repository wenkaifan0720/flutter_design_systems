# Split button in Material 3 Expressive

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/material_expressive.md) for an action without variants.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/material_expressive.md) when no variant is wanted more than the others.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Choose how to save

Open Save options to choose a format. Escape closes the menu and returns focus to Save options.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
      ExpressiveSplitButton(
        Text('Save'),
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        menu: (context, close) => ExpressiveMenuSurface(
          groups: [
            ExpressiveMenuGroup([
              ExpressiveMenuItem(
                Text('Save a copy'),
                onPressed: () {
                  close();
                  setState(() => result = 'Copy saved');
                },
              ),
            ]),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Text(result),
    ],
  );
}

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: SaveOptions()),
  ),
);
```

## Parameters

- `label`: The label.
- `onPressed`: Called when the button is pressed; null disables it, but not the menu.
- `menu`: Builds the menu, usually an `ExpressiveMenu`.
- `menuLabel`: The arrow's name for a screen reader.

API: [ExpressiveSplitButton](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveSplitButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space runs the action. Down opens the menu from either half, the arrow keys go through it, and Escape closes it. The focus goes back to the half that opened it.
- **Screen readers.** The two halves are read apart: the action by its words, and the other as the button of a menu.
- **Direction and type.** The half with the menu stands at the reading end.
