# Action sheet: `showKeycapActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`KeycapMenu`](menu.md) on a desktop.
- [`showKeycapBottomSheet`](bottom-sheet.md) for details or a short task.
- [`KeycapDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showKeycapActionSheet(…)` gives `Future<void>`: Shows a `KeycapActionSheet` with `actions` at the bottom of the screen.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required List<KeycapSheetAction> actions`: The actions to choose from.
- `Widget? title`: A title above the actions.
- `Widget? message`: A text below the title.
- `Widget? cancelLabel`: The label of the cancel button.
- `String? semanticLabel`: The name of the sheet for a screen reader.
- `double? dialogFrom = 600`: In a window of `dialogFrom` or wider it is in the middle, like a dialog; null keeps it at the bottom.

## Its pieces

`KeycapSheetAction(label, …)`: An action of `showKeycapActionSheet`.

- `Widget label`: The label.
- `required VoidCallback onPressed`: Called when it is pressed; `showKeycapActionSheet` closes the sheet first.
- `bool isDestructiveAction = false`: Whether it destroys something.
- `Widget? icon`: An icon before the label.
- `String? semanticLabel`: The name for a screen reader; null uses the text of `label`.

Used with it: [`KeycapButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
      KeycapButton(
        onPressed: () => showKeycapActionSheet(
          context: context,
          title: Text('File actions'),
          actions: [
            KeycapSheetAction(
              Text('Pin'),
              onPressed: () => setState(() => pinned = true),
            ),
            KeycapSheetAction(
              Text('Unpin'),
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
