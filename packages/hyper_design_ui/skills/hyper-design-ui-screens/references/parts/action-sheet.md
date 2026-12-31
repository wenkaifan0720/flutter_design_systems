# Action sheet: `showHyperActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`HyperMenu`](menu.md) on a desktop.
- [`showHyperBottomSheet`](bottom-sheet.md) for details or a short task.
- [`showHyperDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showHyperActionSheet(…)` gives `Future<void>`: Opens a `HyperActionSheet` with `actions` at the bottom of the window, or as a dialog in the middle of one that is `dialogFrom` wide.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required List<HyperSheetAction> actions`: The actions to choose from.
- `Widget? title`: A title above the actions.
- `Widget? message`: A text below the title.
- `Widget? cancelLabel`: The label of the cancel button.
- `String? semanticLabel`: The name of the sheet for a screen reader.
- `double? dialogFrom = 600`: The width of the window from which it is in the middle; null keeps it at the bottom.

## Its pieces

`HyperSheetAction(label, …)`: An action of a `HyperActionSheet`.

- `String label`: Its label.
- `required VoidCallback? onPressed`: Called after the sheet has closed; null disables it.
- `Widget? icon`: The icon before its label.
- `bool isDestructiveAction = false`: Whether it deletes something: its label is red.

Used with it: [`HyperButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
      HyperButton(
        onPressed: () => showHyperActionSheet(
          context: context,
          title: const Text('File actions'),
          actions: [
            HyperSheetAction(
              'Pin',
              onPressed: () => setState(() => pinned = true),
            ),
            HyperSheetAction(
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
