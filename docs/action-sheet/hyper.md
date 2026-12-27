# Action sheet in HyperOS

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/hyper.md) on a desktop.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/hyper.md) for details or a short task.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/hyper.md) for a question that has to be answered.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Choose a file action

The sheet closes first, then the chosen action runs.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
      HyperButton(
        onPressed: () => showHyperActionSheet(
          context: context,
          title: const Text('File actions'),
          actions: [
            HyperSheetAction(
              'Pin',
              onPressed: () => setState(() => pinned = true),
            ),
            HyperSheetAction(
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
  const HyperApp(
    home: Center(child: FileActions()),
  ),
);
```

## Parameters

- `context`: A context inside the app, below its navigator.
- `actions`: The choices. Each `HyperSheetAction` has a label and `onPressed`, and can have an icon or `isDestructiveAction`.
- `title`: A heading above the choices.
- `message`: A line of text under the heading.
- `cancelLabel`: The text of the Cancel button.
- `style`: The levers for this sheet: `corners` is how round it is, and `accent` colours Cancel.

API: [showHyperActionSheet](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/showHyperActionSheet.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the opener and press Enter. Move through the choices with Tab and activate one, or dismiss the sheet with Escape.
- **Screen readers.** The file actions have visible names. After the sheet closes, read the current pin state below the opener.
- **Direction and type.** Labels follow the page direction and text scale. Check both actions and Cancel at the narrow width.
