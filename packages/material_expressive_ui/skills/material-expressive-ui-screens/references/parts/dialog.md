# Dialog: `ExpressiveDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`ExpressivePopover`](popover.md) for a note about one thing on the screen.
- [`showExpressiveBottomSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showExpressiveSnackBar`](toast.md) to say that something is done.

## How it is made

`ExpressiveDialog(…)`

- `Widget? title`: The title.
- `Widget? text`: The text below the title.
- `Widget? content`: Other content in place of `text`.
- `Widget? icon`: An icon above the title.
- `List<ExpressiveDialogAction> actions = const <ExpressiveDialogAction>[]`: The buttons, with the one that confirms last.

Has to be true: `text == null || content == null`.

Used with it: [`ExpressiveDialogAction`](over-the-page.md), [`ExpressiveFilledButton`](button.md).

## Read draft details

Open the details, then close the dialog. The focus goes back to the button that opened it.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => ExpressiveFilledButton(
    child: Text('View draft details'),
    onPressed: () => showExpressiveDialog<void>(
      context: context,
      builder: (_) => const ExpressiveDialog(
        title: Text('Draft details'),
        text: Text('Only visible to you until you publish'),
        actions: [ExpressiveDialogAction(Text('Done'))],
      ),
    ),
  );
}
```
