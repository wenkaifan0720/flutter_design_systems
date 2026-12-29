# Action sheet in Pixel

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/pixel_art.md) on a desktop.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/pixel_art.md) for details or a short task.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/pixel_art.md) for a question that has to be answered.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Choose a file action

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
      PixelButton(
        onPressed: () => showPixelActionSheet(
          context: context,
          title: const Text('File actions'),
          actions: [
            PixelSheetAction(
              const Text('Pin'),
              onPressed: () => setState(() => pinned = true),
            ),
            PixelSheetAction(
              const Text('Unpin'),
              onPressed: () => setState(() => pinned = false),
            ),
          ],
        ),
        child: const Text('File actions'),
      ),
      const PixelGapY(6),
      PixelText(pinned ? 'Pinned' : 'Unpinned'),
    ],
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: FileActions()),
  ),
);
```

## Parameters

- `title`: Names the item or set of actions.
- `actions`: Lists the choices in reading order: each a `PixelSheetAction` with its label, a glyph if it has one, and the danger colour for one that destroys.
- `message`: Optional explanation above the choices.
- `cancelLabel`: The words on the Cancel key under the window; the locale's Cancel by default.

API: [showPixelActionSheet](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/showPixelActionSheet.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the sheet as it opens, and back to where it was as it closes. Tab goes through the actions, Enter or Space runs one, and Escape closes the sheet.
- **Screen readers.** Each action is read as a button with its words, Cancel too. The page behind is left out until the sheet closes.
- **Direction and type.** The actions follow the reading direction. Long words wrap, so name an action in two or three.
