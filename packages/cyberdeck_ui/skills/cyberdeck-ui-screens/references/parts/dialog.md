# Dialog: `CyberdeckDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`CyberdeckPopover`](popover.md) for a note about one thing on the screen.
- [`showCyberdeckBottomSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showCyberdeckToast`](toast.md) to say that something is done.

## How it is made

`CyberdeckDialog(…)`

- `required Widget title`: The question or the message.
- `String? semanticLabel`: The name for a screen reader; null reads the `title`.
- `Widget? icon`: The icon before the title; null shows a diamond.
- `Widget? content`: A text, a field or anything else below the title.
- `List<Widget> actions = const []`: The buttons, the main one last.
- `bool isDestructiveAction = false`: Whether it is about deleting something: it is red.
- `bool capitals = true`: Whether the title is in capitals.

Used with it: [`CyberdeckButton`](button.md).

## Read draft details

Open the details, then close the dialog. The focus goes back to the button that opened it.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => CyberdeckButton.primary(
    onPressed: () => showCyberdeckDialog<void>(
      context: context,
      builder: (dialogContext) => CyberdeckDialog(
        title: Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          CyberdeckButton.primary(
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
