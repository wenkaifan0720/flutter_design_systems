# Dialog: `KeycapDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`KeycapPopover`](popover.md) for a note about one thing on the screen.
- [`showKeycapBottomSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showKeycapToast`](toast.md) to say that something is done.

## How it is made

`KeycapDialog(…)`

- `Widget? title`: The title, usually a `Text`.
- `Widget? content`: A text or other widgets below the title.
- `List<Widget> actions = const []`: The buttons, the main one last.

Used with it: [`KeycapButton`](button.md).

## Read draft details

Open the details, then close the dialog. The focus goes back to the button that opened it.

```dart
import 'package:keycap_ui/keycap_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => KeycapButton.accent(
    onPressed: () => showKeycapDialog<void>(
      context: context,
      builder: (dialogContext) => KeycapDialog(
        title: Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          KeycapButton.accent(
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
