# Action sheet: `showApplianceActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`ApplianceMenu`](menu.md) on a desktop.
- [`showApplianceBottomSheet`](bottom-sheet.md) for details or a short task.
- [`ApplianceDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showApplianceActionSheet(…)` gives `Future<void>`: Shows an `ApplianceActionSheet` with `actions` from the bottom of the screen, or in the middle of a window at least `dialogFrom` wide.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required List<ApplianceSheetAction> actions`: The actions to choose from.
- `Widget? title`: A title above the actions.
- `Widget? message`: A text below the title.
- `String? cancelLabel`: The label of the cancel button.
- `double? dialogFrom = 600`: The width of the window from which it is in the middle; null keeps it at the bottom.

## Its pieces

`ApplianceSheetAction(label, …)`: An action of an `ApplianceActionSheet`.

- `Widget label`: The label: a `Text` or any widget.
- `required VoidCallback onPressed`: Called when it is pressed; `showApplianceActionSheet` closes the sheet first.
- `bool isDestructiveAction = false`: Whether the action destroys something; it is then in the danger colour.

Used with it: [`ApplianceButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
      ApplianceButton(
        child: Text('File actions'),
        onPressed: () => showApplianceActionSheet(
          context: context,
          title: Text('File actions'),
          actions: [
            ApplianceSheetAction(
              Text('Pin'),
              onPressed: () => setState(() => pinned = true),
            ),
            ApplianceSheetAction(
              Text('Unpin'),
              onPressed: () => setState(() => pinned = false),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Text(pinned ? 'Pinned' : 'Unpinned'),
    ],
  );
}
```
