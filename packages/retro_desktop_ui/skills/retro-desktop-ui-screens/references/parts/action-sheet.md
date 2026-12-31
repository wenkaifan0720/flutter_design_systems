# Action sheet: `showRetroDesktopActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`RetroDesktopMenuAnchor`](menu.md) on a desktop.
- [`RetroDesktopBottomSheet`](bottom-sheet.md) for details or a short task.
- [`RetroDesktopDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showRetroDesktopActionSheet(context, …)` gives `Future<void>`: Opens a `RetroDesktopActionSheet`, which closes when an action is chosen, before that is called.

- `BuildContext context`: A context inside the app, below its navigator.
- `required List<RetroDesktopActionSheetAction> actions`: The actions to choose from.
- `String? title`: A title above the actions.
- `String? message`: A text below the title.
- `String? cancelLabel`: The label of the cancel button.

## Its pieces

`RetroDesktopActionSheetAction(label, …)`: An action of a `RetroDesktopActionSheet`.

- `String label`: Its label.
- `required VoidCallback onPressed`: Called when pressed.
- `bool destructive = false`: Whether it deletes something.
- `Widget? icon`: The icon before its label.

Used with it: [`RetroDesktopButton`](button.md), [`RetroDesktopSurface`](page.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class FileActions extends StatefulWidget {
  const FileActions({super.key});
  @override
  State<FileActions> createState() => _FileActionsState();
}

class _FileActionsState extends State<FileActions> {
  bool pinned = false;

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RetroDesktopButton(
          Text('File actions'),
          onPressed: () => showRetroDesktopActionSheet(
            context,
            title: 'File actions',
            actions: [
              RetroDesktopActionSheetAction(
                'Pin',
                onPressed: () => setState(() => pinned = true),
              ),
              RetroDesktopActionSheetAction(
                'Unpin',
                onPressed: () => setState(() => pinned = false),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(pinned ? 'Pinned' : 'Unpinned'),
      ],
    ),
  );
}
```
