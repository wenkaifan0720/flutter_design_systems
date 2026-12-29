# Action sheet in Art Deco

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/lacquer.md) on a desktop.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/lacquer.md) for details or a short task.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/lacquer.md) for a question that has to be answered.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Choose a file action

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
      LacquerButton(
        onPressed: () async {
          final choice = await showLacquerActionSheet<bool>(
            context: context,
            title: Text('File actions'),
            actions: const [
              LacquerSheetAction(label: Text('Pin'), value: true),
              LacquerSheetAction(label: Text('Unpin'), value: false),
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

void main() => runApp(
  const LacquerApp(
    home: Center(child: FileActions()),
  ),
);
```

## Parameters

- `context`: The context the sheet opens over.
- `actions`: Lists the choices in reading order.
- `title`: Names the item or set of actions.
- `message`: Optional explanation above the choices.
- `cancelLabel`: The label on the cancel action.

API: [showLacquerActionSheet](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/showLacquerActionSheet.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the sheet as it opens, and back to where it was as it closes. Tab goes through the actions, Enter or Space runs one, and Escape closes the sheet.
- **Screen readers.** Each action is read as a button with its words, Cancel too. The page behind is left out until the sheet closes.
- **Direction and type.** The actions follow the reading direction. Long words wrap, so name an action in two or three.
