# Action sheet: `showWin95ActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`Win95Menu`](menu.md) on a desktop.
- [`showWin95BottomSheet`](bottom-sheet.md) for details or a short task.
- [`showWin95Dialog`](dialog.md) for a question that has to be answered.

## How it is made

`showWin95ActionSheet(…)` gives `Future<void>`: Asks what to do with something: a few rows at the bottom of a phone, in a dialog on a desktop.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required List<Win95SheetAction> actions`: The actions to choose from.
- `Widget? title`: A title above the actions.
- `Widget? message`: A text below the title.

## Its pieces

`Win95SheetAction(label, …)`: One thing to do in `showWin95ActionSheet`.

- `String label`: What it is called.
- `required VoidCallback? onPressed`: Does it, after the sheet has closed.
- `Widget? icon`: A picture before the label, 16 pixels wide and high.
- `bool isDestructive = false`: Whether something is lost by it; its label is red.

Used with it: [`Win95Button`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
      Win95Button(
        onPressed: () => showWin95ActionSheet(
          context: context,
          title: const Text('File actions'),
          actions: [
            Win95SheetAction(
              'Pin',
              onPressed: () => setState(() => pinned = true),
            ),
            Win95SheetAction(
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
