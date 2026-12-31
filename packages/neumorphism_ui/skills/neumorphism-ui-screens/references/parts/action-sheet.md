# Action sheet: `showNeumorphicActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`showNeumorphicMenu`](menu.md) on a desktop.
- [`NeumorphicBottomSheet`](bottom-sheet.md) for details or a short task.
- [`NeumorphicDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showNeumorphicActionSheet<T>(context, …)` gives `Future<T?>`: Shows a `NeumorphicActionSheet` and completes with the value of the chosen action, or with null if the user cancels.

- `BuildContext context`: A context inside the app, below its navigator.
- `required List<NeumorphicActionSheetAction<T>> actions`: The actions to choose from.
- `String? title`: A title above the actions.
- `String? message`: A text below the title.
- `String? cancelLabel`: The label of the cancel button.
- `bool useRootNavigator = true`: Whether the sheet is over the whole app, not only inside the nearest navigator.

## Its pieces

`NeumorphicActionSheetAction<T>(value, …)`: An action of a `NeumorphicActionSheet`.

- `T value`: The value that `showNeumorphicActionSheet` returns for it.
- `required Widget label`: The label.
- `Widget? icon`: An icon before the label.
- `bool destructive = false`: Whether it destroys something, such as deleting.
- `bool enabled = true`: Whether it can be chosen.

Used with it: [`NeumorphicButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
      NeumorphicButton(
        child: Text('File actions'),
        onPressed: () async {
          final choice = await showNeumorphicActionSheet<bool>(
            context,
            title: 'File actions',
            actions: const [
              NeumorphicActionSheetAction(true, label: Text('Pin')),
              NeumorphicActionSheetAction(false, label: Text('Unpin')),
            ],
          );
          if (mounted && choice != null) setState(() => pinned = choice);
        },
      ),
      const SizedBox(height: 12),
      Text(pinned ? 'Pinned' : 'Unpinned'),
    ],
  );
}
```
