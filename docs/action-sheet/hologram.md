# Action sheet in Hologram

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/hologram.md) on a desktop.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/hologram.md) for details or a short task.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/hologram.md) for a question that has to be answered.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Choose a file action

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
      HologramButton(
        onPressed: () => showHologramActionSheet(
          context: context,
          title: const Text('File actions'),
          actions: [
            HologramSheetAction(
              const Text('Pin'),
              onPressed: () => setState(() => pinned = true),
            ),
            HologramSheetAction(
              const Text('Unpin'),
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
  const HologramApp(
    home: Center(child: FileActions()),
  ),
);
```

## Parameters

- `context`: Where it opens.
- `actions`: The choices: `HologramSheetAction`s, each with its words and a press; a loss marked `isDestructiveAction`.
- `title`: A line over the choices.
- `message`: Words under the title.
- `cancelLabel`: The cancel key's words; Cancel when null.

API: [showHologramActionSheet](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/showHologramActionSheet.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the opener and press Enter. Move through the choices with Tab and activate one, or dismiss the sheet with Escape.
- **Screen readers.** The file actions have visible names. After the sheet closes, read the current pin state below the opener.
- **Direction and type.** Labels follow the page direction and text scale. Check both actions and Cancel at the narrow width.
