# Action sheet: `showCivicActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`CivicMenu`](menu.md) on a desktop.
- [`showCivicBottomSheet`](bottom-sheet.md) for details or a short task.
- [`CivicDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showCivicActionSheet<T>(…)` gives `Future<T?>`: Opens a sheet with `actions` for one thing, such as a document, and a cancel button.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required List<CivicActionSheetAction<T>> actions`: The actions to choose from.
- `Widget? title`: A title above the actions.
- `Widget? message`: A text below the title.
- `String? cancelLabel`: The label of the cancel button.
- `bool useRootNavigator = true`: Whether it is over the whole app, not only over the nearest navigator.
- `double? dialogFrom = 600`: In a window of `dialogFrom` or wider it is a dialog in the middle.

## Its pieces

`CivicActionSheetAction<T>(…)`: An action of `showCivicActionSheet`.

- `required T value`: The value that `showCivicActionSheet` returns for it.
- `required String label`: The label.
- `Widget? labelWidget`: Shown instead of `label`, which still names it for a screen reader.
- `Widget? icon`: An icon before the label.
- `bool isDestructiveAction = false`: Whether the action is destructive, such as deleting.
- `bool enabled = true`: Whether it can be pressed.

Used with it: [`CivicButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:civic_ui/civic_ui.dart';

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
    spacing: 16,
    children: [
      CivicButton.secondary(
        expand: false,
        onPressed: () async {
          final pin = await showCivicActionSheet<bool>(
            context: context,
            title: Text('File actions'),
            actions: [
              CivicActionSheetAction(
                value: !pinned,
                label: pinned ? 'Unpin' : 'Pin',
              ),
            ],
          );
          if (mounted && pin != null) setState(() => pinned = pin);
        },
        child: const Text('File actions'),
      ),
      Text(pinned ? 'Pinned' : 'Unpinned'),
    ],
  );
}
```
