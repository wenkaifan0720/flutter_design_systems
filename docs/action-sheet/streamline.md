# Action sheet in Streamline

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/streamline.md) on a desktop.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/streamline.md) for details or a short task.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/streamline.md) for a question that has to be answered.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Choose a file action

The chosen action runs after the sheet has closed.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
      StreamlineButton(
        onPressed: () => showStreamlineActionSheet(
          context: context,
          title: const Text('File actions'),
          actions: [
            StreamlineSheetAction(
              'Pin',
              onPressed: () => setState(() => pinned = true),
            ),
            StreamlineSheetAction(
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
  const StreamlineApp(
    home: Center(child: FileActions()),
  ),
);
```

## Parameters

- `context`: A context under the app's navigator.
- `actions`: The choices: each a `StreamlineSheetAction` with a label, `onPressed`, an optional icon and `isDestructiveAction`.
- `title`: A heading over the choices.
- `message`: A line under the heading.
- `cancelLabel`: The words on the separate Cancel plate.

API: [showStreamlineActionSheet](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/showStreamlineActionSheet.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the sheet as it opens, and back to where it was as it closes. Tab goes through the actions, Enter or Space runs one, and Escape closes the sheet.
- **Screen readers.** Each action is read as a button with its words, Cancel too. The page behind is left out until the sheet closes.
- **Direction and type.** The actions follow the reading direction. Long words wrap, so name an action in two or three.
