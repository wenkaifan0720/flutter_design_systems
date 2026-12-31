# Split button: `CivicSplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`CivicButton`](button.md) for an action without variants.
- [`CivicMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`CivicSplitButton(…)`

- `required Widget label`: The label.
- `required VoidCallback? onPressed`: Called when the main action is pressed; null disables both halves.
- `required List<CivicSplitAction> actions`: The entries of the menu, in order.
- `String? menuLabel`: The name of the second half, for a screen reader and its tooltip; "More options" in the app's language when null.
- `bool? expand`: Whether it fills the available width; when null, only in a window below 600 wide.
- `MenuController? controller`: Opens and closes the menu; null creates one.

`CivicSplitButton.secondary(…)`: Another action.

## Its pieces

`CivicSplitAction(label, …)`: An entry in the menu of a `CivicSplitButton`.

- `String label`: The label.
- `required VoidCallback? onPressed`: Called when it is picked, after the menu has closed; null disables it.
- `Widget? labelWidget`: Shown instead of `label`, which still names it for a screen reader.
- `Widget? icon`: An icon before the label.
- `bool isDestructiveAction = false`: Whether the action is destructive, such as deleting.

## Choose how to save

Press Save to save the draft. Open the menu beside it and choose Save a copy instead.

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
```
