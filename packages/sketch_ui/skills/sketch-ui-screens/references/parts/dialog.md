# Dialog: `SketchDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`SketchPopover`](popover.md) for a note about one thing on the screen.
- [`showSketchBottomSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showSketchToast`](toast.md) to say that something is done.

## How it is made

`SketchDialog(…)`

- `Widget? title`: The title, usually a `Text`.
- `Widget? content`: The content below the title.
- `List<Widget> actions = const []`: The buttons, the main one last.

Used with it: [`SketchButton`](button.md).

## Read draft details

Open the details, then close the dialog. The focus goes back to the button that opened it.

```dart
import 'package:sketch_ui/sketch_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => SketchButton.primary(
    onPressed: () => showSketchDialog<void>(
      context: context,
      builder: (dialogContext) => SketchDialog(
        title: Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          SketchButton.primary(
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
