# Action sheet in Windows 95

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/windows_95.md) on a desktop.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/windows_95.md) for details or a short task.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/windows_95.md) for a question that has to be answered.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Choose a file action

On a computer it opens as a dialog. The sheet closes first, then the action runs.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
      Win95Button(
        onPressed: () => showWin95ActionSheet(
          context: context,
          title: const Text('File actions'),
          actions: [
            Win95SheetAction(
              'Pin',
              onPressed: () => setState(() => pinned = true),
            ),
            Win95SheetAction(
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
  const Win95App(
    home: Center(child: FileActions()),
  ),
);
```

## Parameters

- `actions`: The actions to choose from.
- `title`: A title above the actions.
- `message`: A text below the title.

API: [showWin95ActionSheet](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/showWin95ActionSheet.html)

## Parameters of Win95SheetAction

- `label`: What it is called.
- `onPressed`: Does it, after the sheet has closed.
- `icon`: A picture before the label, 16 pixels wide and high.
- `isDestructive`: Whether something is lost by it; its label is red.

API: [Win95SheetAction](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95SheetAction-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the sheet as it opens, and back to where it was as it closes. Tab goes through the actions, Enter or Space runs one, and Escape closes the sheet.
- **Screen readers.** Each action is read as a button with its label, Cancel too. The page behind is left out until the sheet closes.
- **Direction and type.** The actions follow the reading direction. Long words wrap, so name an action in two or three.
