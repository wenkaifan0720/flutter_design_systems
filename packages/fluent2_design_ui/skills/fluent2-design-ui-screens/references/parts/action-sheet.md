# Action sheet: `showFluent2ActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`Fluent2Menu`](menu.md) on a desktop.
- [`Fluent2BottomSheet`](bottom-sheet.md) for details or a short task.
- [`Fluent2Dialog`](dialog.md) for a question that has to be answered.

## How it is made

`showFluent2ActionSheet<T>(context, …)` gives `Future<T?>`: Opens a `Fluent2ActionSheet` and returns the value of the chosen action; null when the user cancels.

- `BuildContext context`: A context inside the app, below its navigator.
- `required List<Fluent2ActionSheetAction<T>> actions`: The actions to choose from.
- `String? title`: A title above the actions.
- `String? message`: A text below the title.
- `String? cancelLabel`: The label of the cancel button.
- `double? dialogFrom = 600`: From a window width of `dialogFrom` it is a dialog; with null it always comes from the bottom.

## Its pieces

`Fluent2ActionSheetAction<T>(value, label, …)`: An action of a `Fluent2ActionSheet`.

- `T value`: The value it stands for.
- `String label`: The label.
- `Widget? labelWidget`: Shown instead of `label`, which still names it for a screen reader.
- `Widget? icon`: An icon before the label.
- `bool destructive = false`: Whether it is red, for an action that deletes something.
- `bool enabled = true`: Whether it can be used.

Used with it: [`Fluent2Button`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
      Fluent2Button(
        onPressed: () async {
          final choice = await showFluent2ActionSheet<bool>(
            context,
            title: 'File actions',
            actions: const [
              Fluent2ActionSheetAction(true, 'Pin'),
              Fluent2ActionSheetAction(false, 'Unpin'),
            ],
          );
          if (mounted && choice != null) setState(() => pinned = choice);
        },
        child: Text('File actions'),
      ),
      const SizedBox(height: 12),
      Text(pinned ? 'Pinned' : 'Unpinned'),
    ],
  );
}
```
