# Dialog: `CarbonDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`CarbonPopover`](popover.md) for a note about one thing on the screen.
- [`showCarbonBottomSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showCarbonToast`](toast.md) to say that something is done.

## How it is made

`CarbonDialog(…)`

- `Widget? title`: The title, usually a `Text`.
- `Widget? label`: A small text above the title, such as the name of the item.
- `Widget? content`: The content; it scrolls when it is too high.
- `List<Widget> actions = const []`: The buttons at the bottom, the main action last.
- `CarbonModalSize size = CarbonModalSize.md`: How wide it is.
- `VoidCallback? onClose`: Called by the close button; null closes the dialog.
- `bool showClose = true`: Whether it has a close button.

## Its pieces

`CarbonModalSize`: `xs`, `sm`, `md`, `lg`

Used with it: [`CarbonButton`](button.md).

## Read draft details

Open the details, then close the dialog. The focus goes back to the button that opened it.

```dart
import 'package:carbon_ui/carbon_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => CarbonButton.primary(
    onPressed: () => showCarbonDialog<void>(
      context: context,
      builder: (dialogContext) => CarbonDialog(
        title: Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          CarbonButton.primary(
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
