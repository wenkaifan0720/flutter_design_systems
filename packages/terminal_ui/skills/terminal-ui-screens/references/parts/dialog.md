# Dialog: `TermDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`TermPopover`](popover.md) for a note about one thing on the screen.
- [`TermSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showTermToast`](toast.md) to say that something is done.

## How it is made

`TermDialog(…)`

- `required Widget title`: Its title.
- `Widget? content`: What it says.
- `List<Widget> actions = const []`: Its buttons, the main one last.
- `Widget? footer`: The text in the bottom of the frame, such as "esc cancel".
- `int cols = 56`: Its greatest width, in cells.

Used with it: [`TermButton`](button.md).

## Read draft details

Open the details, then close the dialog. The focus goes back to the button that opened it.

```dart
import 'package:terminal_ui/terminal_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => TermButton.filled(
    label: Text('View draft details'),
    onPressed: () => showTermDialog(
      context: context,
      builder: (context) => TermDialog(
        title: Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          TermButton.filled(
            label: Text('Done'),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    ),
  );
}
```
