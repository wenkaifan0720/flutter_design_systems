# Dialog: `ApplianceDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`AppliancePopover`](popover.md) for a note about one thing on the screen.
- [`showApplianceBottomSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showApplianceToast`](toast.md) to say that something is done.

## How it is made

`ApplianceDialog(…)`

- `Widget? icon`: An icon above the title.
- `Widget? title`: The title: a `Text` or any widget.
- `Widget? content`: The text or widget below the title.
- `List<Widget> actions = const []`: The buttons, the main one last.

Used with it: [`ApplianceButton`](button.md).

## Read draft details

Open the details, then close the dialog. The focus goes back to the button that opened it.

```dart
import 'package:appliance_ui/appliance_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => ApplianceButton.filled(
    child: Text('View draft details'),
    onPressed: () => showApplianceDialog<void>(
      context: context,
      builder: (dialogContext) => ApplianceDialog(
        title: Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          ApplianceButton.filled(
            child: Text('Done'),
            onPressed: () => Navigator.pop(dialogContext),
          ),
        ],
      ),
    ),
  );
}
```
