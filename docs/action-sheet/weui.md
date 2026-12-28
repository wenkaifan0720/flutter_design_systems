# Action sheet in WeUI

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/weui.md) on a desktop.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/weui.md) for details or a short task.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/weui.md) for a question that has to be answered.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Choose a file action

The sheet closes first, then the chosen action runs. In a wide window it is a menu at the pointer.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
      WeButton(
        onPressed: () => showWeActionSheet(
          context: context,
          title: const Text('File actions'),
          actions: [
            WeSheetAction(
              'Pin',
              onPressed: () => setState(() => pinned = true),
            ),
            WeSheetAction(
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
  const WeApp(
    home: Center(child: FileActions()),
  ),
);
```

## Parameters

- `context`: A context under the app's navigator.
- `actions`: The choices: each a `WeSheetAction` with a label, `onPressed`, an optional icon and `isDestructiveAction`.
- `title`: A heading over the choices.
- `message`: A line under the heading.
- `cancelLabel`: The words on the separate Cancel button.
- `semanticLabel`: Names the sheet for a screen reader when it has no title.

API: [showWeActionSheet](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/showWeActionSheet.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the opener and press Enter. Move through the choices with Tab and activate one, or dismiss the sheet with Escape.
- **Screen readers.** The file actions have visible names. After the sheet closes, read the current pin state below the opener.
- **Direction and type.** Labels follow the page direction and text scale. Check both actions and Cancel at the narrow width.
