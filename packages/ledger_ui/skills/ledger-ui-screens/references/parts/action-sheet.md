# Action sheet: `LedgerActionSheet.show`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`LedgerMenuAnchor`](menu.md) on a desktop.
- [`LedgerSheet.show`](bottom-sheet.md) for details or a short task.
- [`LedgerDialog`](dialog.md) for a question that has to be answered.

## How it is made

`LedgerActionSheet.show<T>(context, …)` gives `Future<T?>`: Shows `actions` in a sheet with `title`.

- `BuildContext context`: A context inside the app, below its navigator.
- `required String title`: A title above the actions.
- `required List<LedgerSheetAction<T>> actions`: The actions.
- `String? message`: The text above the actions.
- `String? cancelLabel`: The label of the cancel button.

## Its pieces

`LedgerSheetAction<T>(label, …)`: An action of a `LedgerActionSheet`.

- `String label`: Its label.
- `required T value`: The result when it is chosen.
- `Widget? icon`: Its icon.
- `bool isDestructiveAction = false`: Whether it deletes something: it is red.

Used with it: [`LedgerButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
      LedgerButton(
        Text('File actions'),
        onPressed: () async {
          final choice = await LedgerActionSheet.show<bool>(
            context,
            title: 'File actions',
            actions: const [
              LedgerSheetAction('Pin', value: true),
              LedgerSheetAction('Unpin', value: false),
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
