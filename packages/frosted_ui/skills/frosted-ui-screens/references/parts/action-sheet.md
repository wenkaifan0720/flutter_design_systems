# Action sheet: `FrostedActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`FrostedMenu`](menu.md) on a desktop.
- [`FrostedBottomSheet`](bottom-sheet.md) for details or a short task.
- [`FrostedDialog`](dialog.md) for a question that has to be answered.

## How it is made

`FrostedActionSheet<T>(…)`

- `required List<FrostedActionSheetAction<T>> actions`: Named options with typed return values.
- `Widget? title`: Heading above the choices.
- `Widget? message`: One sentence under the title.
- `Widget? cancelLabel`: Text on the dismissal button.

## Its pieces

`FrostedActionSheetAction<T>(label, …)`

- `Widget label`: The act's words.
- `T? value`: What the sheet's route pops with when it is chosen.
- `VoidCallback? onPressed`: What it does, once the sheet has closed.
- `bool isDestructiveAction = false`: Whether it is a loss (Delete).

Used with it: [`FrostedButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
      FrostedButton(
        onPressed: () async {
          final choice = await showFrostedActionSheet<bool>(
            context,
            builder: (_) => const FrostedActionSheet<bool>(
              title: Text('File actions'),
              actions: [
                FrostedActionSheetAction(Text('Pin'), value: true),
                FrostedActionSheetAction(Text('Unpin'), value: false),
              ],
            ),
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
