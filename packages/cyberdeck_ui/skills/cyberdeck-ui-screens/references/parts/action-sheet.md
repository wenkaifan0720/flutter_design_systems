# Action sheet: `showCyberdeckActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`CyberdeckMenu`](menu.md) on a desktop.
- [`showCyberdeckBottomSheet`](bottom-sheet.md) for details or a short task.
- [`CyberdeckDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showCyberdeckActionSheet(…)` gives `Future<void>`: Shows a `CyberdeckActionSheet`: at the bottom on a phone, and as a dialog on a wider window.

- `required BuildContext context`: A context inside the app, below its navigator.
- `Widget? title`: A title above the actions.
- `String? semanticLabel`: The name of the sheet for a screen reader.
- `required List<CyberdeckActionSheetItem> actions`: The actions to choose from.

## Its pieces

`CyberdeckActionSheetItem(…)`: An action of a `CyberdeckActionSheet`.

- `required Widget label`: The label.
- `required VoidCallback onPressed`: Called when it is chosen.
- `Widget? icon`: The icon before the label.
- `bool isDestructiveAction = false`: Whether it deletes something: it is red.

Used with it: [`CyberdeckButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

class FileActions extends StatefulWidget {
  const FileActions({super.key});
  @override
  State<FileActions> createState() => _FileActionsState();
}

class _FileActionsState extends State<FileActions> {
  bool pinned = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      CyberdeckButton(
        onPressed: () => showCyberdeckActionSheet(
          context: context,
          title: Text('File actions'),
          actions: [
            CyberdeckActionSheetItem(
              label: Text('Pin'),
              onPressed: () => setState(() => pinned = true),
            ),
            CyberdeckActionSheetItem(
              label: Text('Unpin'),
              onPressed: () => setState(() => pinned = false),
            ),
          ],
        ),
        child: const Text('File actions'),
      ),
      const SizedBox(height: 12),
      Text(pinned ? 'Pinned' : 'Unpinned'),
    ],
  );
}
```
