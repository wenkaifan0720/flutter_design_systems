# Dialog: `ClayDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`ClayPopover`](popover.md) for a note about one thing on the screen.
- [`showClayBottomSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showClayToast`](toast.md) to say that something is done.

## How it is made

`ClayDialog(…)`

- `required Widget title`: The title, usually a `Text`.
- `Widget? icon`: An icon above the title.
- `Widget? content`: A text or other widgets below the title.
- `List<ClayDialogAction> actions = const []`: The buttons, with the one that cancels first.

Used with it: [`ClayButton`](button.md), [`ClayDialogAction`](over-the-page.md).

## Read draft details

Open the details, then close the dialog. The focus goes back to the button that opened it.

```dart
import 'package:clay_ui/clay_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => ClayButton.filled(
    child: Text('View draft details'),
    onPressed: () => showClayDialog(
      context: context,
      builder: (context) => ClayDialog(
        title: Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          ClayDialogAction(
            label: Text('Done'),
            isDefaultAction: true,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    ),
  );
}
```
