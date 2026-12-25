# Dialog: `FrostedDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`FrostedPopover`](popover.md) for a note about one thing on the screen.
- [`FrostedBottomSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showFrostedSnackBar`](toast.md) to say that something is done.

## How it is made

`FrostedDialog(…)`

- `required Widget title`: Heading that identifies the dialog.
- `Widget? message`: Text below the heading.
- `Widget? content`: Places a widget in the body.
- `List<Widget>? actions`: The page's own acts, in place of `cancelLabel` and `confirmLabel`; empty for none, when `content` carries its own keys.
- `Widget? confirmLabel`: Label for the confirming action.
- `Widget? cancelLabel`: Adds a separate cancel action.
- `VoidCallback? onConfirm`: What the confirming act does.
- `VoidCallback? onCancel`: What the declining act does.
- `bool isDestructiveAction = false`: Applies the destructive treatment to confirmation.

`FrostedDialog.show(context, …)` gives `Future<bool?>`: Raises a dialog over the whole app (the app's root navigator, `FrostedHost.navigatorOf`).

- `BuildContext context`
- `required String title`: Heading that identifies the dialog.
- `String? message`: Text below the heading.
- `Widget? content`: Places a widget in the body.
- `String? confirmLabel`: Label for the confirming action.
- `String? cancelLabel`: Adds a separate cancel action.
- `bool isDestructiveAction = false`: Applies the destructive treatment to confirmation.

Used with it: [`FrostedButton`](button.md).

## Read draft details

Open the details and dismiss the dialog to return to its trigger. Changing the theme closes the dialog so you can reopen it in the new palette.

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
