# Action sheet: `showMinimalActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`MinimalMenu`](menu.md) on a desktop.
- [`showMinimalBottomSheet`](bottom-sheet.md) for details or a short task.
- [`MinimalDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showMinimalActionSheet(context, …)` gives `Future<void>`: Opens a `MinimalActionSheet` with a cancel button.

- `BuildContext context`: A context inside the app, below its navigator.
- `required List<MinimalActionSheetAction> actions`: The actions to choose from.
- `Widget? title`: A title above the actions.
- `Widget? message`: A text below the title.
- `double? dialogFrom = 600`: In a window at least `dialogFrom` wide it stands in the middle; null keeps it at the bottom.

## Its pieces

`MinimalActionSheetAction(label, …)`: An action in a `MinimalActionSheet`.

- `Widget label`: The label.
- `Widget? icon`: An icon before the label.
- `VoidCallback? onPressed`: Called when pressed; null disables it.
- `bool destructive = false`: Whether it deletes or discards something: its text is red.

Used with it: [`MinimalButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
      MinimalButton(
        child: Text('File actions'),
        onPressed: () => showMinimalActionSheet(
          context,
          title: Text('File actions'),
          actions: [
            MinimalActionSheetAction(
              Text('Pin'),
              onPressed: () => setState(() => pinned = true),
            ),
            MinimalActionSheetAction(
              Text('Unpin'),
              onPressed: () => setState(() => pinned = false),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Text(pinned ? 'Pinned' : 'Unpinned'),
    ],
  );
}
```
