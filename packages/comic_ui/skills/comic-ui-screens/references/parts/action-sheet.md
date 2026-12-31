# Action sheet: `showComicActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`ComicMenuAnchor`](menu.md) on a desktop.
- [`ComicBottomSheet`](bottom-sheet.md) for details or a short task.
- [`ComicDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showComicActionSheet<T>(context, …)` gives `Future<T?>`: Opens a `ComicActionSheet` and completes with the value of the chosen action, or with null.

- `BuildContext context`: A context inside the app, below its navigator.
- `required List<ComicSheetAction<T>> actions`: The actions to choose from.
- `Widget? title`: A title above the actions.
- `Widget? message`: A text below the title.
- `String? cancelLabel`: The label of the cancel button.
- `double? dialogFrom = 600`: In a window at least `dialogFrom` wide it is in the middle.

## Its pieces

`ComicSheetAction<T>(label, …)`: An action of a `ComicActionSheet`.

- `String label`: Its text.
- `Widget? labelWidget`: The label as a widget, shown in place of `label`.
- `required T value`: What the sheet returns when it is pressed.
- `Widget? icon`: An icon before the label.
- `bool isDestructiveAction = false`: Whether the action is destructive, such as deleting.
- `bool enabled = true`: Whether it can be chosen.

Used with it: [`ComicButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:comic_ui/comic_ui.dart';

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
      ComicButton(
        child: Text('File actions'),
        onPressed: () async {
          final choice = await showComicActionSheet<bool>(
            context,
            title: Text('File actions'),
            actions: const [
              ComicSheetAction('Pin', value: true),
              ComicSheetAction('Unpin', value: false),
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
