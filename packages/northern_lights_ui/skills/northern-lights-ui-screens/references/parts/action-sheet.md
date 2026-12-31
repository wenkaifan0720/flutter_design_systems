# Action sheet: `showAuroraActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`AuroraMenu`](menu.md) on a desktop.
- [`showAuroraBottomSheet`](bottom-sheet.md) for details or a short task.
- [`showAuroraDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showAuroraActionSheet(…)` gives `Future<void>`: Opens an `AuroraActionSheet` with `actions` at the bottom of the window, or in the middle of one that is at least `dialogFrom` wide.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required List<AuroraSheetAction> actions`: The actions to choose from.
- `Widget? title`: A title above the actions.
- `Widget? message`: A text below the title.
- `Widget? cancelLabel`: The label of the cancel button.
- `String? semanticLabel`: The name of the sheet for a screen reader.
- `double? dialogFrom = 600`: The width of the window from which it is in the middle; null keeps it at the bottom.

## Its pieces

`AuroraSheetAction(label, …)`: An action of an `AuroraActionSheet`.

- `String label`: Its label.
- `required VoidCallback? onPressed`: Called after the sheet has closed; null disables it.
- `Widget? icon`: The icon before its label.
- `bool isDestructiveAction = false`: Whether it deletes something: its label is red.

Used with it: [`AuroraButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
      AuroraButton(
        onPressed: () => showAuroraActionSheet(
          context: context,
          title: const Text('File actions'),
          actions: [
            AuroraSheetAction(
              'Pin',
              onPressed: () => setState(() => pinned = true),
            ),
            AuroraSheetAction(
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
