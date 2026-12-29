# Action sheet in Nothing OS

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/nothing.md) on a desktop.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/nothing.md) for details or a short task.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/nothing.md) for a question that has to be answered.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Choose a file action

The sheet closes first, then the chosen action runs.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
      NothingButton(
        onPressed: () => showNothingActionSheet(
          context: context,
          title: const Text('File actions'),
          actions: [
            NothingSheetAction(
              'Pin',
              onPressed: () => setState(() => pinned = true),
            ),
            NothingSheetAction(
              'Unpin',
              onPressed: () => setState(() => pinned = false),
            ),
          ],
        ),
        child: const Text('File actions'),
      ),
      const SizedBox(height: 12),
      Text(pinned ? 'Pinned' : 'Unpinned'),
    ],
  );
}

void main() => runApp(
  const NothingApp(
    home: Center(child: FileActions()),
  ),
);
```

## Parameters

- `context`: A context inside the app, below its navigator.
- `actions`: The choices. Each `NothingSheetAction` has a label and `onPressed`, and can have an icon or `isDestructiveAction`.
- `title`: A heading above the choices.
- `message`: A line of text under the heading.
- `cancelLabel`: The text of the Cancel button.

API: [showNothingActionSheet](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/showNothingActionSheet.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the sheet as it opens, and back to where it was as it closes. Tab goes through the actions, Enter or Space runs one, and Escape closes the sheet.
- **Screen readers.** Each action is read as a button with its words, Cancel too. The page behind is left out until the sheet closes.
- **Direction and type.** The actions follow the reading direction. Long words wrap, so name an action in two or three.
