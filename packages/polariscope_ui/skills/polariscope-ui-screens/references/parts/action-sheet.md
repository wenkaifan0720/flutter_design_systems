# Action sheet: `showPolariscopeActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`PolariscopeMenu`](menu.md) on a desktop.
- [`showPolariscopeBottomSheet`](bottom-sheet.md) for details or a short task.
- [`showPolariscopeDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showPolariscopeActionSheet(…)` gives `Future<void>`: Opens a `PolariscopeActionSheet` with `actions`.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required List<PolariscopeSheetAction> actions`: The actions to choose from.
- `Widget? title`: A title above the actions.
- `Widget? message`: A text below the title.
- `Widget? cancelLabel`: The label of the cancel button.
- `String? semanticLabel`: The name of the sheet for a screen reader.
- `double? dialogFrom = 600`: In a window at least `dialogFrom` wide it is a dialog in the middle; null keeps it at the bottom.

## Its pieces

`PolariscopeSheetAction(label, …)`: An action of a `PolariscopeActionSheet`.

- `String label`: The label.
- `required VoidCallback onPressed`: Called when it is pressed.
- `Widget? icon`: An icon before the label; null for none.
- `bool isDestructiveAction = false`: Whether the action destroys something, such as deleting.

Used with it: [`PolariscopeButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
      PolariscopeButton(
        onPressed: () => showPolariscopeActionSheet(
          context: context,
          title: const Text('File actions'),
          actions: [
            PolariscopeSheetAction(
              'Pin',
              onPressed: () => setState(() => pinned = true),
            ),
            PolariscopeSheetAction(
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
