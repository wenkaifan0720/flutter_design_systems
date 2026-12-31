# Action sheet: `showStudioActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`StudioMenu`](menu.md) on a desktop.
- [`showStudioBottomSheet`](bottom-sheet.md) for details or a short task.
- [`StudioDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showStudioActionSheet<T>(…)` gives `Future<T?>`: Asks the user to choose one of `actions`, from the bottom of the screen, with a button to cancel.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required String title`: A title above the actions.
- `required List<StudioSheetAction<T>> actions`: The actions to choose from.
- `String? message`: A text below the title.
- `String cancelLabel = 'Cancel'`: The label of the cancel button.
- `double? dialogFrom = 600`: In a window that is at least `dialogFrom` wide it stands in the middle.

## Its pieces

`StudioSheetAction<T>(…)`: An action of `showStudioActionSheet`.

- `required Widget label`: The label.
- `required T value`: The value that choosing it gives.
- `Widget? icon`: An icon before the label.
- `bool isDestructiveAction = false`: Whether it destroys something; its label is then in the danger colour.

Used with it: [`StudioButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:studio_ui/studio_ui.dart';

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
      StudioButton(
        Text('File actions'),
        onPressed: () async {
          final choice = await showStudioActionSheet<bool>(
            context: context,
            title: 'File actions',
            actions: const [
              StudioSheetAction(label: Text('Pin'), value: true),
              StudioSheetAction(label: Text('Unpin'), value: false),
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
