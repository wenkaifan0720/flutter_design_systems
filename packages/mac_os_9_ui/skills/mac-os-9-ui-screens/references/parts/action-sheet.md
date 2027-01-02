# Action sheet: `showMacOs9ActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`MacOs9Menu`](menu.md) on a desktop.
- [`showMacOs9BottomSheet`](bottom-sheet.md) for details or a short task.
- [`showMacOs9Dialog`](dialog.md) for a question that has to be answered.

## How it is made

`showMacOs9ActionSheet(…)` gives `Future<void>`: Asks what to do with something: a few rows at the bottom of a phone, in a dialog on a desktop.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required List<MacOs9SheetAction> actions`: The actions to choose from.
- `Widget? title`: A title above the actions.
- `Widget? message`: A text below the title.

## Its pieces

`MacOs9SheetAction(label, …)`: One thing to do in `showMacOs9ActionSheet`.

- `String label`: What it is called.
- `required VoidCallback? onPressed`: Does it, after the sheet has closed.
- `Widget? icon`: A picture before the label, 16 pixels wide and high.
- `bool isDestructive = false`: Whether something is lost by it; its label is red.

Used with it: [`MacOs9Button`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
      MacOs9Button(
        onPressed: () => showMacOs9ActionSheet(
          context: context,
          title: const Text('File actions'),
          actions: [
            MacOs9SheetAction(
              'Pin',
              onPressed: () => setState(() => pinned = true),
            ),
            MacOs9SheetAction(
              'Unpin',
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
