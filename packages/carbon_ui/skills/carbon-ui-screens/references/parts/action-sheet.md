# Action sheet: `showCarbonActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`CarbonMenu`](menu.md) on a desktop.
- [`showCarbonBottomSheet`](bottom-sheet.md) for details or a short task.
- [`CarbonDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showCarbonActionSheet<T>(…)` gives `Future<T?>`: Shows a few actions to choose from at the bottom of the screen, with a "Cancel" button.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required List<CarbonSheetAction<T>> actions`: The actions to choose from.
- `Widget? title`: A title above the actions.
- `Widget? message`: A text below the title.
- `String? cancelLabel`: The label of the cancel button.
- `double? dialogFrom = 600`: In a window at least `dialogFrom` wide it is a dialog in the middle.

## Its pieces

`CarbonSheetAction<T>(…)`: One of the actions in `showCarbonActionSheet`.

- `required String label`: Its label.
- `required T value`: What `showCarbonActionSheet` returns when it is chosen.
- `Widget? icon`: An icon before the label.
- `bool isDestructiveAction = false`: Whether it deletes something: it is red.
- `bool enabled = true`: Whether it can be chosen.

Used with it: [`CarbonButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
      CarbonButton(
        onPressed: () async {
          final choice = await showCarbonActionSheet<bool>(
            context: context,
            title: Text('File actions'),
            actions: const [
              CarbonSheetAction(label: 'Pin', value: true),
              CarbonSheetAction(label: 'Unpin', value: false),
            ],
          );
          if (mounted && choice != null) setState(() => pinned = choice);
        },
        child: const Text('File actions'),
      ),
      const SizedBox(height: 12),
      Text(pinned ? 'Pinned' : 'Unpinned'),
    ],
  );
}
```
