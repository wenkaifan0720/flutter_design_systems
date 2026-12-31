# Split button in Retro Desktop

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/retro_desktop.md) for an action without variants.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/retro_desktop.md) when no variant is wanted more than the others.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Choose how to save

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class SaveOptions extends StatefulWidget {
  const SaveOptions({super.key});

  @override
  State<SaveOptions> createState() => _SaveOptionsState();
}

class _SaveOptionsState extends State<SaveOptions> {
  String result = 'Unsaved draft';

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RetroDesktopSplitButton(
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
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: SaveOptions()),
  ),
);
```

## Parameters

- `label`: The label.
- `onPressed`: Called when the button is pressed; null disables it with its menu.
- `actions`: The actions in the menu.
- `menuLabel`: The name of the arrow for a screen reader; null takes one in the app's language.

API: [RetroDesktopSplitButton](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopSplitButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space runs the action. In most design systems Down opens the menu from either half. The arrow keys go through it, and Escape closes it. The focus goes back to the half that opened it.
- **Screen readers.** The two halves are read apart: the action by its label, and the other as the button of a menu.
- **Direction and type.** The half with the menu is at the reading end.
