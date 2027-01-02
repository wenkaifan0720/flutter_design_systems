# Action sheet in Mac OS 9

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/mac_os_9.md) on a desktop.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/mac_os_9.md) for details or a short task.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/mac_os_9.md) for a question that has to be answered.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Choose a file action

On a computer it opens as a dialog. The sheet closes first, then the action runs.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
      MacOs9Button(
        onPressed: () => showMacOs9ActionSheet(
          context: context,
          title: const Text('File actions'),
          actions: [
            MacOs9SheetAction(
              'Pin',
              onPressed: () => setState(() => pinned = true),
            ),
            MacOs9SheetAction(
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
  const MacOs9App(
    home: Center(child: FileActions()),
  ),
);
```

## Parameters

- `actions`: The actions to choose from.
- `title`: A title above the actions.
- `message`: A text below the title.

API: [showMacOs9ActionSheet](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/showMacOs9ActionSheet.html)

## Parameters of MacOs9SheetAction

- `label`: What it is called.
- `onPressed`: Does it, after the sheet has closed.
- `icon`: A picture before the label, 16 pixels wide and high.
- `isDestructive`: Whether something is lost by it; its label is red.

API: [MacOs9SheetAction](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9SheetAction-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the sheet as it opens, and back to where it was as it closes. Tab goes through the actions, Enter or Space runs one, and Escape closes the sheet.
- **Screen readers.** Each action is read as a button with its label, Cancel too. The page behind is left out until the sheet closes.
- **Direction and type.** The actions follow the reading direction. Long words wrap, so name an action in two or three.
