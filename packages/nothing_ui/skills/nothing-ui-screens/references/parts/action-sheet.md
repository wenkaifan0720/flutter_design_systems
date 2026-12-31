# Action sheet: `showNothingActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`NothingMenu`](menu.md) on a desktop.
- [`showNothingBottomSheet`](bottom-sheet.md) for details or a short task.
- [`showNothingDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showNothingActionSheet(…)` gives `Future<void>`: Opens a `NothingActionSheet` with `actions` at the bottom of the window.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required List<NothingSheetAction> actions`: The actions to choose from.
- `Widget? title`: A title above the actions.
- `Widget? message`: A text below the title.
- `Widget? cancelLabel`: The label of the cancel button.
- `String? semanticLabel`: The name of the sheet for a screen reader.

## Its pieces

`NothingSheetAction(label, …)`: An action of a `NothingActionSheet`.

- `String label`: Its label.
- `required VoidCallback? onPressed`: Called after the sheet has closed; null disables it.
- `Widget? icon`: The icon before its label.
- `bool isDestructiveAction = false`: Whether it deletes something: its label is red.

Used with it: [`NothingButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
      NothingButton(
        onPressed: () => showNothingActionSheet(
          context: context,
          title: const Text('File actions'),
          actions: [
            NothingSheetAction(
              'Pin',
              onPressed: () => setState(() => pinned = true),
            ),
            NothingSheetAction(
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
