# Action sheet: `showOneActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`OneMenu`](menu.md) on a desktop.
- [`showOneBottomSheet`](bottom-sheet.md) for details or a short task.
- [`showOneDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showOneActionSheet(…)` gives `Future<void>`: Opens a `OneActionSheet` with `actions` at the bottom of the window, or in the middle of one that is `dialogFrom` wide.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required List<OneSheetAction> actions`: The actions to choose from.
- `Widget? title`: A title above the actions.
- `Widget? message`: A text below the title.
- `Widget? cancelLabel`: The label of the cancel button.
- `String? semanticLabel`: The name of the sheet for a screen reader.
- `double? dialogFrom = 600`: The width of the window from which it is in the middle; null keeps it at the bottom.

## Its pieces

`OneSheetAction(label, …)`: An action of a `OneActionSheet`.

- `String label`: Its label.
- `required VoidCallback? onPressed`: Called after the sheet has closed; null disables it.
- `Widget? icon`: The icon before its label.
- `bool isDestructiveAction = false`: Whether it deletes something: its label is red.

Used with it: [`OneButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
      OneButton(
        onPressed: () => showOneActionSheet(
          context: context,
          title: const Text('File actions'),
          actions: [
            OneSheetAction(
              'Pin',
              onPressed: () => setState(() => pinned = true),
            ),
            OneSheetAction(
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
