# Dialog: `GlossDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`GlossPopover`](popover.md) for a note about one thing on the screen.
- [`showGlossSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showGlossToast`](toast.md) to say that something is done.

## How it is made

`GlossDialog(…)`

- `required Widget title`: What it asks.
- `Widget? content`: What it says.
- `List<GlossDialogAction> actions = const []`: The buttons, in reading order, the confirming one last.

Used with it: [`GlossButton`](button.md), [`GlossDialogAction`](over-the-page.md).

## Read draft details

Open the details, then close the dialog. The focus goes back to the button that opened it.

```dart
import 'package:gloss_ui/gloss_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => GlossButton.filled(
    child: Text('View draft details'),
    onPressed: () => showGlossDialog(
      context: context,
      builder: (context) => GlossDialog(
        title: Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          GlossDialogAction(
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
