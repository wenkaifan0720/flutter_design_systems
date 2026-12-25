# Action sheet in Sketch

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/sketch.md) on a desktop.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/sketch.md) for details or a short task.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/sketch.md) for a question that has to be answered.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Choose a file action

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
      SketchButton(
        onPressed: () async {
          final choice = await showSketchActionSheet<bool>(
            context: context,
            title: Text('File actions'),
            actions: const [
              SketchSheetAction(label: 'Pin', value: true),
              SketchSheetAction(label: 'Unpin', value: false),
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
  const SketchApp(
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

API: [showSketchActionSheet](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/showSketchActionSheet.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the opener and press Enter. Move through the choices with Tab and activate one, or dismiss the sheet with Escape.
- **Screen readers.** The file actions have visible names. After the sheet closes, read the current pin state below the opener.
- **Direction and type.** Labels follow the page direction and text scale. Check both actions and Cancel at the narrow width.
