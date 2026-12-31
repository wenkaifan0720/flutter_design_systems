# Action sheet: `showBrutalActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`BrutalMenu`](menu.md) on a desktop.
- [`showBrutalSheet`](bottom-sheet.md) for details or a short task.
- [`BrutalDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showBrutalActionSheet<T>(…)` gives `Future<T?>`: Asks the user to choose one of `actions`, in a sheet at the bottom of a phone or in the middle of a window of `dialogFrom` or wider.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required String title`: A title above the actions.
- `required List<BrutalSheetAction<T>> actions`: The actions to choose from.
- `String? message`: A text below the title.
- `String? cancelLabel`: The label of the cancel button.
- `double? dialogFrom = 600`: The width of the window from which it is in the middle; null keeps it at the bottom.

## Its pieces

`BrutalSheetAction<T>(…)`: A choice of `showBrutalActionSheet`.

- `required Widget label`: The label.
- `required T value`: What the sheet returns when this is chosen.
- `Widget? icon`: An icon before the label.
- `bool isDestructiveAction = false`: Whether the choice destroys something.

Used with it: [`BrutalButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
      BrutalButton(
        child: Text('File actions'),
        onPressed: () async {
          final choice = await showBrutalActionSheet<bool>(
            context: context,
            title: 'File actions',
            actions: const [
              BrutalSheetAction(label: Text('Pin'), value: true),
              BrutalSheetAction(label: Text('Unpin'), value: false),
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
