# Action sheet in Cyberdeck

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/cyberdeck.md) on a desktop.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/cyberdeck.md) for details or a short task.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/cyberdeck.md) for a question that has to be answered.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberdeck](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Choose a file action

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
      CyberdeckButton(
        onPressed: () => showCyberdeckActionSheet(
          context: context,
          title: Text('File actions'),
          actions: [
            CyberdeckActionSheetItem(
              label: Text('Pin'),
              onPressed: () => setState(() => pinned = true),
            ),
            CyberdeckActionSheetItem(
              label: Text('Unpin'),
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
  const CyberdeckApp(
    home: Center(child: FileActions()),
  ),
);
```

## Parameters

- `context`: The context the sheet opens over.
- `title`: Names the item or set of actions.
- `actions`: The choices in reading order: `CyberdeckActionSheetItem`s, a loss marked `isDestructive`.

API: [showCyberdeckActionSheet](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/showCyberdeckActionSheet.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the opener and press Enter. Move through the choices with Tab and activate one, or dismiss the sheet with Escape.
- **Screen readers.** The file actions have visible names. After the sheet closes, read the current pin state below the opener.
- **Direction and type.** Labels follow the page direction and text scale. Check both actions and Cancel at the narrow width.
