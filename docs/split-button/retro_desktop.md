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

- `label`: Name of the primary action.
- `onPressed`: Saves the current draft.
- `actions`: Supplies the alternate save action.
- `menuLabel`: Names the control that opens the alternate action.

API: [RetroDesktopSplitButton](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopSplitButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Reach the primary action with Tab. Try the menu trigger, the arrow keys and Enter. Escape lets you leave a menu without choosing an action.
- **Screen readers.** The primary action and the menu trigger have separate names. The confirmation below the pair identifies which action ran.
- **Direction and type.** The menu trigger sits at the reading end of the pair. Open it with large text at a phone’s width to inspect its alignment and label.
