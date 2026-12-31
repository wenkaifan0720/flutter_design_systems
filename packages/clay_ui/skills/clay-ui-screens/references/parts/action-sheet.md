# Action sheet: `showClayActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`ClayMenu`](menu.md) on a desktop.
- [`showClayBottomSheet`](bottom-sheet.md) for details or a short task.
- [`ClayDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showClayActionSheet<T>(…)` gives `Future<T?>`: Shows `actions` in a sheet with a Cancel button, and completes with the value of the chosen one, or with null.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required List<ClaySheetAction<T>> actions`: The actions to choose from.
- `String? title`: A title above the actions.
- `String? message`: A text below the title.
- `String? cancelLabel`: The label of the cancel button.
- `double? dialogFrom = 600`: In a window of `dialogFrom` or wider it is in the middle, like a dialog.

## Its pieces

`ClaySheetAction<T>(…)`: An action of `showClayActionSheet`.

- `required Widget label`: The label.
- `required T value`: The value that `showClayActionSheet` completes with when it is chosen.
- `Widget? icon`: An icon before the label.
- `bool isDestructiveAction = false`: Whether it destroys something.
- `bool enabled = true`: Whether it can be chosen.

Used with it: [`ClayButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:clay_ui/clay_ui.dart';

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
      ClayButton(
        child: Text('File actions'),
        onPressed: () async {
          final choice = await showClayActionSheet<bool>(
            context: context,
            title: 'File actions',
            actions: const [
              ClaySheetAction(label: Text('Pin'), value: true),
              ClaySheetAction(label: Text('Unpin'), value: false),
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
