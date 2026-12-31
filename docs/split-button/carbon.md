# Split button in IBM Carbon

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/carbon.md) for an action without variants.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/carbon.md) when no variant is wanted more than the others.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Choose how to save

```dart
import 'package:carbon_ui/carbon_ui.dart';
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
      CarbonSplitButton(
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
  const CarbonApp(
    home: Center(child: SaveOptions()),
  ),
);
```

## Parameters

- `label`: The label of the button, usually a `Text`.
- `onPressed`: Called when the button is pressed; null disables it, but not the menu.
- `actions`: The actions in the menu.
- `menuLabel`: The name of the menu's button for a screen reader; null uses a standard one.
- `semanticLabel`: The button's name for a screen reader; null uses the text of `label`.
- `style`: Its style, over `CarbonThemeData.splitButtonStyle` and the theme's style for its kind, `CarbonThemeData.buttonStyle` or `CarbonThemeData.primaryButtonStyle`.
- `menuStyle`: The menu's style, over `CarbonThemeData.menuStyle`, as `CarbonMenu.style`.

API: [CarbonSplitButton](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonSplitButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space runs the action. In most design systems Down opens the menu from either half. The arrow keys go through it, and Escape closes it. The focus goes back to the half that opened it.
- **Screen readers.** The two halves are read apart: the action by its label, and the other as the button of a menu.
- **Direction and type.** The half with the menu is at the reading end.
