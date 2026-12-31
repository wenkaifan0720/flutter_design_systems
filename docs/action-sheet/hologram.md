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

- `context`: A context inside the app, below its navigator.
- `actions`: The actions to choose from.
- `title`: A title above the actions.
- `message`: A text below the title.
- `cancelLabel`: The label of the cancel button.

API: [showHologramActionSheet](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/showHologramActionSheet.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the sheet as it opens, and back to where it was as it closes. Tab goes through the actions, Enter or Space runs one, and Escape closes the sheet.
- **Screen readers.** Each action is read as a button with its label, Cancel too. The page behind is left out until the sheet closes.
- **Direction and type.** The actions follow the reading direction. Long words wrap, so name an action in two or three.
