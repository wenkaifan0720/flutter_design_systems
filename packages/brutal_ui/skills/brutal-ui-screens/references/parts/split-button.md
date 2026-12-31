# Split button: `BrutalSplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`BrutalButton`](button.md) for an action without variants.
- [`BrutalMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`BrutalSplitButton(…)`

- `required VoidCallback? onPressed`: Called when the main action is pressed; null disables it.
- `required List<BrutalMenuItem> actions`: The items of the menu.
- `required Widget child`: The label of the main action: a `Text` or any widget.
- `bool filled = false`: Whether both are in the accent colour, for the main action of a page.
- `String? menuLabel`: The label of the second button for a screen reader; null uses "More options" in the reader's language.

## Its pieces

`BrutalMenuItem(…)`: An item of a `BrutalMenu`.

- `required Widget label`: The label.
- `required VoidCallback? onPressed`: Called when the item is chosen; null disables it.
- `Widget? icon`: An icon before the label.
- `bool? checked`: Whether the item is the current choice; its text is then bold, with a mark at the end.
- `String? shortcut`: The shortcut shown at the end, as a text such as `⌘S`.
- `MenuSerializableShortcut? activator`: The shortcut shown at the end when there is no `shortcut`, as the platform writes it: `⌘S` on a Mac and `Ctrl+S` elsewhere.
- `bool isDestructiveAction = false`: Whether the item destroys something.

## Choose how to save

Press Save to save the draft. Open the menu beside it and choose Save a copy instead.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
      BrutalSplitButton(
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          BrutalMenuItem(
            label: Text('Save a copy'),
            onPressed: () => setState(() => result = 'Copy saved'),
          ),
        ],
        child: const Text('Save'),
      ),
      const SizedBox(height: 12),
      Text(result),
    ],
  );
}
```
