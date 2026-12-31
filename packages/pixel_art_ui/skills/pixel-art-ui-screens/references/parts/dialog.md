# Dialog: `PixelDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`PixelPopover`](popover.md) for a note about one thing on the screen.
- [`showPixelBottomSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showPixelToast`](toast.md) to say that something is done.

## How it is made

`PixelDialog(…)`

- `required Widget title`: The title.
- `Widget? content`: What it says, or a form.
- `List<Widget> actions = const []`: The buttons, with the main one last.
- `String? semanticLabel`: The name for a screen reader; `title` when null.

Used with it: [`PixelButton`](button.md).

## Read draft details

Open the details, then close the dialog. The focus goes back to the button that opened it.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => PixelButton.primary(
    onPressed: () => showPixelDialog<void>(
      context: context,
      builder: (dialogContext) => PixelDialog(
        title: const Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          PixelButton.primary(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Done'),
          ),
        ],
      ),
    ),
    child: const Text('View draft details'),
  );
}
```
