# Action sheet: `showSpectrumActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`SpectrumMenu`](menu.md) on a desktop.
- [`showSpectrumBottomSheet`](bottom-sheet.md) for details or a short task.
- [`showSpectrumDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showSpectrumActionSheet(…)` gives `Future<void>`: Opens a sheet at the bottom of the screen with `actions` for one thing.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required List<SpectrumSheetAction> actions`: The actions to choose from.
- `Widget? title`: A title above the actions.
- `Widget? message`: A text below the title.
- `String? semanticLabel`: The name of the sheet for a screen reader.
- `double? dialogFrom = 600`: In a window of `dialogFrom` or wider it is a dialog in the middle; null keeps it at the bottom.

## Its pieces

`SpectrumSheetAction(label, …)`: A row of `showSpectrumActionSheet`.

- `String label`: The label.
- `required VoidCallback? onPressed`: Called when pressed, after the sheet has closed; null disables it.
- `Widget? icon`: An icon before the label.
- `String? description`: A second line below the label.
- `bool isDestructiveAction = false`: Whether the action is destructive, such as deleting.

Used with it: [`SpectrumButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
      SpectrumButton(
        onPressed: () => showSpectrumActionSheet(
          context: context,
          title: const Text('File actions'),
          actions: [
            SpectrumSheetAction(
              'Pin',
              onPressed: () => setState(() => pinned = true),
            ),
            SpectrumSheetAction(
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
