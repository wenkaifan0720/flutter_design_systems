# Action sheet in Frosted Glass

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/frosted.md) on a desktop.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/frosted.md) for details or a short task.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/frosted.md) for a question that has to be answered.

Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`. Setup, styles and palettes: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md).

## Choose a file action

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

void main() => runApp(
  const FrostedApp(
    home: Center(child: FileActions()),
  ),
);
```

## Parameters

- `title`: What the actions are for.
- `actions`: The actions.
- `cancelLabel`: The label of the button to cancel; null uses "Cancel" in the reader's language.

API: [FrostedActionSheet](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedActionSheet-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the sheet as it opens, and back to where it was as it closes. Tab goes through the actions, Enter or Space runs one, and Escape closes the sheet.
- **Screen readers.** Each action is read as a button with its words, Cancel too. The page behind is left out until the sheet closes.
- **Direction and type.** The actions follow the reading direction. Long words wrap, so name an action in two or three.
