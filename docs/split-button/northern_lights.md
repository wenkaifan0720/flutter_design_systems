# Split button in Northern Lights

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/northern_lights.md) for an action without variants.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/northern_lights.md) when no variant is wanted more than the others.

Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui), added with `flutter pub add northern_lights_ui`. Setup, styles and palettes: [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights.md).

## Choose how to save

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
      AuroraSplitButton(
        label: 'Save',
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          AuroraSplitAction(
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
  const AuroraApp(
    home: Center(child: SaveOptions()),
  ),
);
```

## Parameters

- `label`: The text of the main button.
- `onPressed`: Called when the main button is pressed. Null disables it.
- `actions`: The other actions, shown in the menu.
- `icon`: An icon before the text.
- `menuLabel`: The name of the menu button, for a screen reader.

API: [AuroraSplitButton](https://pub.dev/documentation/northern_lights_ui/latest/northern_lights_ui/AuroraSplitButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Reach the primary action with Tab. Try the menu trigger, the arrow keys and Enter. Escape lets you leave a menu without choosing an action.
- **Screen readers.** The primary action and the menu trigger have separate names. The confirmation below the pair identifies which action ran.
- **Direction and type.** The menu trigger sits at the reading end of the pair. Open it with large text at a phone’s width to inspect its alignment and label.
