# Action sheet: `showPixelActionSheet`

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [`PixelMenu`](menu.md) on a desktop.
- [`showPixelBottomSheet`](bottom-sheet.md) for details or a short task.
- [`PixelDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showPixelActionSheet(…)` gives `Future<void>`: Opens a `PixelActionSheet` at the bottom of the window, or in the middle from a window width of `dialogFrom`.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required List<PixelSheetAction> actions`: The actions to choose from.
- `Widget? title`: A title above the actions.
- `Widget? message`: A text below the title.
- `Widget? cancelLabel`: The label of the cancel button.
- `String? semanticLabel`: The name of the sheet for a screen reader.
- `double? dialogFrom = 600`: The width of the window from which it is in the middle; null keeps it at the bottom.

## Its pieces

`PixelSheetAction(label, …)`: An action of a `PixelActionSheet`.

- `Widget label`: The label, usually a `Text`.
- `required VoidCallback onPressed`: Called when it is chosen, after `showPixelActionSheet` has closed the sheet.
- `bool isDestructiveAction = false`: Whether the action destroys something.
- `Widget? icon`: An icon before the label.
- `String? semanticLabel`: The name for a screen reader, when `label` isn't a text.

Used with it: [`PixelButton`](button.md), [`PixelGapY`](page.md), [`PixelText`](drawn-in-pixels.md).

## Choose a file action

Open File actions and choose Pin or Unpin. The page shows the result after the sheet closes. Reopen it and cancel to keep the current state.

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
```
