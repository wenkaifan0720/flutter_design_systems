# Action sheet: `showHologramActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`HologramMenu`](menu.md) on a desktop.
- [`showHologramBottomSheet`](bottom-sheet.md) for details or a short task.
- [`showHologramDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showHologramActionSheet(…)` gives `Future<void>`: Shows a `HologramActionSheet` with `actions` at the bottom of the window, or in the middle of a window at least `dialogFrom` wide.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required List<HologramSheetAction> actions`: The actions to choose from.
- `Widget? title`: A title above the actions.
- `Widget? message`: A text below the title.
- `Widget? cancelLabel`: The label of the cancel button.
- `String? semanticLabel`: The name of the sheet for a screen reader.
- `double? dialogFrom = 600`: The width of the window from which it is in the middle; null keeps it at the bottom.

## Its pieces

`HologramSheetAction(label, …)`: An action in a `HologramActionSheet`.

- `Widget label`: The label: a `Text` or any widget.
- `required VoidCallback onPressed`: Called when it is pressed; `showHologramActionSheet` closes the sheet first.
- `bool isDestructiveAction = false`: Whether the action destroys something; it is then in the danger colour.
- `Widget? icon`: An icon before the label.
- `String? semanticLabel`: A label for a screen reader to read instead of `label`.

Used with it: [`HologramButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
      HologramButton(
        onPressed: () => showHologramActionSheet(
          context: context,
          title: const Text('File actions'),
          actions: [
            HologramSheetAction(
              const Text('Pin'),
              onPressed: () => setState(() => pinned = true),
            ),
            HologramSheetAction(
              const Text('Unpin'),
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
