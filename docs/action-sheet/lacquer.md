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

- **Keyboard and focus.** Tab to the opener and press Enter. Move through the choices with Tab and activate one, or dismiss the sheet with Escape.
- **Screen readers.** The file actions have visible names. After the sheet closes, read the current pin state below the opener.
- **Direction and type.** Labels follow the page direction and text scale. Check both actions and Cancel at the narrow width.
