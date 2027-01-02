# Split button: `Win95SplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`Win95Button`](button.md) for an action without variants.
- [`Win95Menu`](menu.md) when no variant is wanted more than the others.

## How it is made

`Win95SplitButton(…)`

- `required String label`: The name of the usual command.
- `required VoidCallback? onPressed`: Called when the label is pressed; null disables it, but not the menu.
- `required List<RawSplitAction> actions`: The other commands.
- `Widget? icon`: An icon before the label, 16 pixels wide and high.
- `String? menuLabel`: The name of the arrow for a screen reader.
- `Win95Style? menuStyle`: The style of its menu, over `Win95ThemeData.menuStyle`.

## Choose how to save

Press Save to save the draft. Open the menu beside it and choose Save a copy instead.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
      Win95SplitButton(
        label: 'Save',
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          Win95SplitAction(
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
