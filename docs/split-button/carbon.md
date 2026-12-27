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

- `label`: The main action's label, on one line (a `Text` takes the label style).
- `onPressed`: The main action; null turns the main part off (the menu stays).
- `actions`: The menu's actions.
- `menuLabel`: The menu part's name to a screen reader.
- `semanticLabel`: The main action's name to a screen reader; null: `label`'s text.
- `style`: Overrides, over `CarbonThemeData.splitButtonStyle` (then the theme's style for its kind, `CarbonThemeData.buttonStyle` or `CarbonThemeData.primaryButtonStyle`): each part's fill (`RawStyle.backgroundColor`), its line (`RawStyle.side`, else `RawStyle.sideColor`), its outline (`RawStyle.shape`, `RawStyle.borderRadius` or `RawStyle.corners`) and `RawStyle.shadows`; each part, for its state (selected while its menu is open): its overlay (`RawStyle.overlayColor`), its text (`RawStyle.foregroundColor`, `RawStyle.textStyle`) and the chevron (`RawStyle.iconColor`, `RawStyle.iconSize`), the main part's room (`RawStyle.padding`), each part's size (`RawStyle.minimumSize`, `RawStyle.maximumSize`, `RawStyle.fixedSize`) and target (`RawStyle.tapTargetSize`).
- `menuStyle`: Overrides for the menu it opens, over `CarbonThemeData.menuStyle`, as `CarbonMenu.style` reads them.

API: [CarbonSplitButton](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonSplitButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Reach the primary action with Tab. Try the menu trigger, the arrow keys and Enter. Escape lets you leave a menu without choosing an action.
- **Screen readers.** The primary action and the menu trigger have separate names. The confirmation below the pair identifies which action ran.
- **Direction and type.** The menu trigger sits at the reading end of the pair. Open it with large text at a phone’s width to inspect its alignment and label.
