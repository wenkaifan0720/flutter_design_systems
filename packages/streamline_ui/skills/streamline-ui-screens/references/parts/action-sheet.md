# Action sheet: `showStreamlineActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`StreamlineMenu`](menu.md) on a desktop.
- [`showStreamlineBottomSheet`](bottom-sheet.md) for details or a short task.
- [`showStreamlineDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showStreamlineActionSheet(…)` gives `Future<void>`: Shows a `StreamlineActionSheet` with `actions` at the bottom of the screen, or in the middle of a window at least `dialogFrom` wide.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required List<StreamlineSheetAction> actions`: The actions to choose from.
- `Widget? title`: A title above the actions.
- `Widget? message`: A text below the title.
- `Widget? cancelLabel`: The label of the cancel button.
- `String? semanticLabel`: The name of the sheet for a screen reader.
- `double? dialogFrom = 600`: The width of the window from which it is in the middle; null keeps it at the bottom.

## Its pieces

`StreamlineSheetAction(label, …)`: One choice of a `StreamlineActionSheet`.

- `String label`: Its text.
- `required VoidCallback onPressed`: Called when it is chosen.
- `Widget? icon`: An icon before the text.
- `bool isDestructiveAction = false`: Whether it destroys something.

Used with it: [`StreamlineButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
      StreamlineButton(
        onPressed: () => showStreamlineActionSheet(
          context: context,
          title: const Text('File actions'),
          actions: [
            StreamlineSheetAction(
              'Pin',
              onPressed: () => setState(() => pinned = true),
            ),
            StreamlineSheetAction(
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
