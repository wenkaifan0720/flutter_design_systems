# Split button in Civic

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/civic.md) for an action without variants.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/civic.md) when no variant is wanted more than the others.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Choose how to save

```dart
import 'package:civic_ui/civic_ui.dart';

class SaveOptions extends StatefulWidget {
  const SaveOptions({super.key});
  @override
  State<SaveOptions> createState() => _SaveOptionsState();
}

class _SaveOptionsState extends State<SaveOptions> {
  String status = 'Unsaved draft';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      CivicSplitButton(
        label: Text('Save'),
        menuLabel: 'Save options',
        expand: false,
        onPressed: () => setState(() => status = 'Draft saved'),
        actions: [
          CivicSplitAction(
            'Save a copy',
            onPressed: () => setState(() => status = 'Copy saved'),
          ),
        ],
      ),
      Text(status),
    ],
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: SaveOptions()),
  ),
);
```

## Parameters

- `label`: Says the main action.
- `onPressed`: Runs the main action.
- `actions`: The other actions, in the menu beside it.
- `menuLabel`: Names the button that opens the menu.
- `expand`: Controls whether it fills its row.

API: [CivicSplitButton](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicSplitButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Reach the primary action with Tab. Try the menu trigger, the arrow keys and Enter. Escape lets you leave a menu without choosing an action.
- **Screen readers.** The primary action and the menu trigger have separate names. The confirmation below the pair identifies which action ran.
- **Direction and type.** The menu trigger sits at the reading end of the pair. Open it with large text at a phone’s width to inspect its alignment and label.
