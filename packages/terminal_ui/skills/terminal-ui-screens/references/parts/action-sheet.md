# Action sheet: `showTermActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`TermMenu`](menu.md) on a desktop.
- [`TermSheet`](bottom-sheet.md) for details or a short task.
- [`TermDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showTermActionSheet<T>(…)` gives `Future<T?>`: Shows a few actions at the bottom of the screen.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required List<TermSheetAction<T>> actions`: The actions to choose from.
- `Widget? title`: A title above the actions.
- `Widget? message`: A text below the title.
- `String? cancelLabel`: The label of the cancel button.
- `double? dialogFrom = 600`: From `dialogFrom` wide they are in the middle of the window; null keeps them at the bottom.

## Its pieces

`TermSheetAction<T>(…)`: An action of `showTermActionSheet`.

- `required Widget label`: Its label.
- `required T value`: The result when it is chosen.
- `bool isDestructiveAction = false`: Whether it deletes something: it is red.

Used with it: [`TermButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
      TermButton(
        label: Text('File actions'),
        onPressed: () async {
          final choice = await showTermActionSheet<bool>(
            context: context,
            title: Text('File actions'),
            actions: const [
              TermSheetAction(label: Text('Pin'), value: true),
              TermSheetAction(label: Text('Unpin'), value: false),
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
