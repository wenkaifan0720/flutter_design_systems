# Dialog: `LacquerDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`LacquerPopover`](popover.md) for a note about one thing on the screen.
- [`showLacquerBottomSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showLacquerToast`](toast.md) to say that something is done.

## How it is made

`LacquerDialog(…)`

- `Widget? title`: The title.
- `Widget? content`: The content below the title.
- `List<Widget> actions = const []`: The buttons, with the main one last.
- `AlignmentGeometry alignment = Alignment.center`: Where the text is, from side to side; in the middle by default.

Used with it: [`LacquerButton`](button.md).

## Read draft details

Open the details, then close the dialog. The focus goes back to the button that opened it.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => LacquerButton.primary(
    onPressed: () => showLacquerDialog<void>(
      context: context,
      builder: (dialogContext) => LacquerDialog(
        title: Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          LacquerButton.primary(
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
