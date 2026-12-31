# Action sheet: `showLacquerActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`LacquerMenu`](menu.md) on a desktop.
- [`showLacquerBottomSheet`](bottom-sheet.md) for details or a short task.
- [`LacquerDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showLacquerActionSheet<T>(…)` gives `Future<T?>`: Shows a list of actions with a button to cancel: from the bottom on a phone, as a dialog in a window at least `dialogFrom` wide.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required List<LacquerSheetAction<T>> actions`: The actions to choose from.
- `Widget? title`: A title above the actions.
- `Widget? message`: A text below the title.
- `String? cancelLabel`: The label of the cancel button.
- `double? dialogFrom = 600`: The width of the window from which it is in the middle; null keeps it at the bottom.

## Its pieces

`LacquerSheetAction<T>(…)`: An action of `showLacquerActionSheet`.

- `required Widget label`: Its label.
- `required T value`: What the sheet returns when it is pressed.
- `Widget? icon`: An icon before the label.
- `bool isDestructiveAction = false`: Whether the action destroys something, such as deleting.
- `bool enabled = true`: Whether it can be chosen.

Used with it: [`LacquerButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
      LacquerButton(
        onPressed: () async {
          final choice = await showLacquerActionSheet<bool>(
            context: context,
            title: Text('File actions'),
            actions: const [
              LacquerSheetAction(label: Text('Pin'), value: true),
              LacquerSheetAction(label: Text('Unpin'), value: false),
            ],
          );
          if (mounted && choice != null) setState(() => pinned = choice);
        },
        child: const Text('File actions'),
      ),
      const SizedBox(height: 12),
      Text(pinned ? 'Pinned' : 'Unpinned'),
    ],
  );
}
```
