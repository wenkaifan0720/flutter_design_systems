# Action sheet: `showGlossActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`GlossMenu`](menu.md) on a desktop.
- [`showGlossSheet`](bottom-sheet.md) for details or a short task.
- [`GlossDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showGlossActionSheet<T>(…)` gives `Future<T?>`: Shows a list of actions with a cancel button: from the bottom on a phone, in the middle in a window at least `dialogFrom` wide.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required List<GlossSheetAction<T>> actions`: The actions to choose from.
- `Widget? title`: A title above the actions.
- `Widget? message`: A text below the title.
- `Widget? cancelLabel`: The label of the cancel button.
- `double? dialogFrom = 600`: The width of the window from which it is in the middle; null keeps it at the bottom.

## Its pieces

`GlossSheetAction<T>(…)`: A button in an action sheet.

- `required Widget label`: Its text.
- `String? semanticLabel`: The name for a screen reader, where the label isn't text.
- `required T value`: What the sheet returns when it is pressed.
- `Widget? icon`: An icon; an `Icon` takes the button's size and colour.
- `bool isDestructiveAction = false`: Whether it destroys something, which makes its text red.
- `bool enabled = true`: Whether it can be used.

Used with it: [`GlossButton`](button.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
      GlossButton(
        child: Text('File actions'),
        onPressed: () async {
          final choice = await showGlossActionSheet<bool>(
            context: context,
            title: Text('File actions'),
            actions: const [
              GlossSheetAction(label: Text('Pin'), value: true),
              GlossSheetAction(label: Text('Unpin'), value: false),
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
