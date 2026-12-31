# Dialog: `BrutalDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`BrutalPopover`](popover.md) for a note about one thing on the screen.
- [`showBrutalSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showBrutalToast`](toast.md) to say that something is done.

## How it is made

`BrutalDialog(…)`

- `required Widget title`: The title, a heading.
- `Widget? icon`: An icon above the title.
- `Widget? content`: The text below the title.
- `List<Widget> actions = const []`: The actions, usually `BrutalDialogAction`s, with the main one last.

Used with it: [`BrutalButton`](button.md), [`BrutalDialogAction`](over-the-page.md).

## Read draft details

Open the details, then close the dialog. The focus goes back to the button that opened it.

```dart
import 'package:brutal_ui/brutal_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => BrutalButton.filled(
    child: Text('View draft details'),
    onPressed: () => showBrutalDialog<void>(
      context: context,
      builder: (dialogContext) => BrutalDialog(
        title: Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          BrutalDialogAction(
            label: Text('Done'),
            isDefaultAction: true,
            onPressed: () => Navigator.pop(dialogContext),
          ),
        ],
      ),
    ),
  );
}
```
