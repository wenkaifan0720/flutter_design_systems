# Dialog: `FrostedDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`FrostedPopover`](popover.md) for a note about one thing on the screen.
- [`FrostedBottomSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showFrostedSnackBar`](toast.md) to say that something is done.

## How it is made

`FrostedDialog(…)`

- `required Widget title`: The title.
- `Widget? message`: The text below the title.
- `Widget? content`: What is between the text and the buttons.
- `List<Widget>? actions`: The buttons, instead of `cancelLabel` and `confirmLabel`, with the confirming one last.
- `Widget? confirmLabel`: The label of the confirming button.
- `Widget? cancelLabel`: The label of the button that cancels; null leaves it out.
- `VoidCallback? onConfirm`: Called by the confirming button.
- `VoidCallback? onCancel`: Called by the button that cancels.
- `bool isDestructiveAction = false`: Whether confirming loses something, which makes the button red.

`FrostedDialog.show(context, …)` gives `Future<bool?>`: Shows a dialog over the whole app.

- `BuildContext context`: A context inside the app, below its navigator.
- `required String title`: The title.
- `String? message`: The text below the title.
- `Widget? content`: What is between the text and the buttons.
- `String? confirmLabel`: The label of the confirming button.
- `String? cancelLabel`: The label of the button that cancels; null leaves it out.
- `bool isDestructiveAction = false`: Whether confirming loses something, which makes the button red.

Used with it: [`FrostedButton`](button.md).

## Read draft details

Open the details, then close the dialog. The focus goes back to the button that opened it.

```dart
import 'package:frosted_ui/frosted_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => FrostedButton(
    onPressed: () => FrostedDialog.show(
      context,
      title: 'Draft details',
      message: 'Only visible to you until you publish',
      confirmLabel: 'Done',
    ),
    child: Text('View draft details'),
  );
}
```
