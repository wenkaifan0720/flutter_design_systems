# Dialog: `StudioDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`StudioPopover`](popover.md) for a note about one thing on the screen.
- [`showStudioBottomSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showStudioToast`](toast.md) to say that something is done.

## How it is made

`StudioDialog(…)`

- `required Widget title`: The title.
- `Widget? content`: The content below the title.
- `List<Widget> actions = const []`: The buttons, the main one last.

Used with it: [`StudioButton`](button.md).

## Read draft details

Open the details, then close the dialog. The focus goes back to the button that opened it.

```dart
import 'package:studio_ui/studio_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => StudioButton.lit(
    Text('View draft details'),
    onPressed: () => showStudioDialog<void>(
      context: context,
      builder: (dialogContext) => StudioDialog(
        title: Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          StudioButton.lit(
            Text('Done'),
            onPressed: () => Navigator.pop(dialogContext),
          ),
        ],
      ),
    ),
  );
}
```
