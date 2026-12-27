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

- `label`: Name of the primary action.
- `onPressed`: Saves the current draft.
- `menu`: Supplies the alternate save action.
- `menuLabel`: Names the control that opens the alternate action.

API: [ExpressiveSplitButton](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveSplitButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Reach the primary action with Tab. Try the menu trigger, the arrow keys and Enter. Escape lets you leave a menu without choosing an action.
- **Screen readers.** The primary action and the menu trigger have separate names. The confirmation below the pair identifies which action ran.
- **Direction and type.** The menu trigger sits at the reading end of the pair. Open it with large text at a phone’s width to inspect its alignment and label.
