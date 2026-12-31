# Action sheet: `showAntActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`AntDropdown`](menu.md) on a desktop.
- [`showAntPopup`](bottom-sheet.md) for details or a short task.
- [`showAntModal`](dialog.md) for a question that has to be answered.

## How it is made

`showAntActionSheet(…)` gives `Future<void>`: Opens an `AntActionSheet` with `actions` at the bottom of the screen.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required List<AntAction> actions`: The actions to choose from.
- `Widget? extra`: A text above the actions.
- `Widget? cancelLabel`: The label of the cancel button.
- `String? semanticLabel`: The name of the sheet for a screen reader.
- `double? dialogFrom = 600`: In a window of `dialogFrom` or wider it is a dialog in the middle; null keeps it at the bottom.

## Its pieces

`AntAction(label, …)`: An action of an `AntActionSheet`.

- `String label`: The label.
- `required VoidCallback? onPressed`: Called when the action is pressed, after the sheet has closed; null disables it.
- `String? description`: A second line below the label.
- `bool danger = false`: Whether the action is destructive, such as deleting.
- `bool chosen = false`: Whether it is the current choice.

Used with it: [`AntButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
      AntButton(
        onPressed: () => showAntActionSheet(
          context: context,
          extra: const Text('File actions'),
          actions: [
            AntAction('Pin', onPressed: () => setState(() => pinned = true)),
            AntAction('Unpin', onPressed: () => setState(() => pinned = false)),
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
