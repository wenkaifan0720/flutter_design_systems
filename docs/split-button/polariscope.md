# Split button in Polariscope

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/polariscope.md) for an action without variants.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/polariscope.md) when no variant is wanted more than the others.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Choose how to save

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
      PolariscopeSplitButton(
        label: 'Save',
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          PolariscopeSplitAction(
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
  const PolariscopeApp(
    home: Center(child: SaveOptions()),
  ),
);
```

## Parameters

- `label`: The main action's words.
- `onPressed`: The main action; null turns the main key off.
- `actions`: The menu's actions.
- `icon`: An icon before the words.
- `menuLabel`: What a screen reader hears for the menu key.

API: [PolariscopeSplitButton](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeSplitButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space runs the action. Down opens the menu from either half, the arrow keys go through it, and Escape closes it. The focus goes back to the half that opened it.
- **Screen readers.** The two halves are read apart: the action by its words, and the other as the button of a menu.
- **Direction and type.** The half with the menu stands at the reading end.
