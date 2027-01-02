# Split button: `MacOs9SplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`MacOs9Button`](button.md) for an action without variants.
- [`MacOs9Menu`](menu.md) when no variant is wanted more than the others.

## How it is made

`MacOs9SplitButton(…)`

- `required String label`: The name of the usual action.
- `required VoidCallback? onPressed`: Called with a press of the label.
- `required List<RawSplitAction> actions`: The other actions.
- `Widget? icon`: A picture before the label, 16 pixels wide.
- `String? menuLabel`: What screen readers say for the arrow.
- `MacOs9Style? menuStyle`: The style of the menu, over `MacOs9ThemeData.menuStyle`.

## Choose how to save

Press Save to save the draft. Open the menu beside it and choose Save a copy instead.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
      MacOs9SplitButton(
        label: 'Save',
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          MacOs9SplitAction(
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
```
