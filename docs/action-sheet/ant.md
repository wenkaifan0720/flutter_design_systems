# Action sheet in Ant Design

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/ant.md) on a desktop.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/ant.md) for details or a short task.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/ant.md) for a question that has to be answered.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Choose a file action

The sheet closes first, then the chosen action runs.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
      AntButton(
        onPressed: () => showAntActionSheet(
          context: context,
          extra: const Text('File actions'),
          actions: [
            AntAction('Pin', onPressed: () => setState(() => pinned = true)),
            AntAction('Unpin', onPressed: () => setState(() => pinned = false)),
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
  const AntApp(
    home: Center(child: FileActions()),
  ),
);
```

## Parameters

- `context`: The context of the page it opens over.
- `actions`: What it offers, each an `AntAction`.
- `extra`: A quiet line over the actions.
- `cancelLabel`: The words of the row that closes it.
- `semanticLabel`: Its name for a screen reader.

API: [showAntActionSheet](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/showAntActionSheet.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the opener and press Enter. Move through the choices with Tab and activate one, or dismiss the sheet with Escape.
- **Screen readers.** The file actions have visible names. After the sheet closes, read the current pin state below the opener.
- **Direction and type.** Labels follow the page direction and text scale. Check both actions and Cancel at the narrow width.
