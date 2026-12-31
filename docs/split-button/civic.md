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

- `label`: The label.
- `onPressed`: Called when the main action is pressed; null disables both halves.
- `actions`: The entries of the menu, in order.
- `menuLabel`: The name of the second half, for a screen reader and its tooltip; "More options" in the app's language when null.
- `expand`: Whether it fills the available width; when null, only in a window below 600 wide.

API: [CivicSplitButton](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicSplitButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space runs the action. In most design systems Down opens the menu from either half. The arrow keys go through it, and Escape closes it. The focus goes back to the half that opened it.
- **Screen readers.** The two halves are read apart: the action by its label, and the other as the button of a menu.
- **Direction and type.** The half with the menu is at the reading end.
