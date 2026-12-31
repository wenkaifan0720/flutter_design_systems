# Action sheet in Neumorphism

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/neumorphism.md) on a desktop.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/neumorphism.md) for details or a short task.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/neumorphism.md) for a question that has to be answered.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Choose a file action

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
      NeumorphicButton(
        child: Text('File actions'),
        onPressed: () async {
          final choice = await showNeumorphicActionSheet<bool>(
            context,
            title: 'File actions',
            actions: const [
              NeumorphicActionSheetAction(true, label: Text('Pin')),
              NeumorphicActionSheetAction(false, label: Text('Unpin')),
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

void main() => runApp(
  const NeumorphicApp(
    home: Center(child: FileActions()),
  ),
);
```

## Parameters

- `title`: A title above the actions.
- `actions`: The actions to choose from.
- `message`: A text below the title.
- `useRootNavigator`: Whether the sheet is over the whole app, not only inside the nearest navigator.
- `cancelLabel`: The label of the cancel button.

API: [showNeumorphicActionSheet](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/showNeumorphicActionSheet.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the sheet as it opens, and back to where it was as it closes. Tab goes through the actions, Enter or Space runs one, and Escape closes the sheet.
- **Screen readers.** Each action is read as a button with its words, Cancel too. The page behind is left out until the sheet closes.
- **Direction and type.** The actions follow the reading direction. Long words wrap, so name an action in two or three.
