# Dialog: `MinimalDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`MinimalPopover`](popover.md) for a note about one thing on the screen.
- [`showMinimalBottomSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showMinimalSnackBar`](toast.md) to say that something is done.

## How it is made

`MinimalDialog(…)`

- `required Widget title`: The question.
- `Widget? message`: What confirming does, in one or two sentences.
- `Widget? confirmLabel`: The label of the confirm button; `MinimalLocalizations.ok` when null.
- `Widget? cancelLabel`: The label of the cancel button; null leaves the button out.
- `bool destructive = false`: Whether confirming deletes something: the confirm button is red, and an open dialog starts with the focus on the cancel button.
- `VoidCallback? onConfirm`: Called by the confirm button.
- `VoidCallback? onCancel`: Called by the cancel button.
- `List<RawDialogAction>? actions`: The answers, in place of the confirm and cancel buttons: the one that cancels first, the main one last.
- `bool? autofocus`: Whether a dialog in the page itself takes the focus when it first appears; Enter then confirms.
- `bool? elevated`: Whether it has a shadow; when null, only an open dialog has one.

Has to be true: `actions == null || (confirmLabel == null && cancelLabel == null && onConfirm == null && onCancel == null && !destructive)`.

## Its pieces

`RawDialogAction(…)`: A button of a `RawAlertDialog`.

- `required String label`: Its text, also its name for a screen reader.
- `required VoidCallback? onPressed`: Called when it is pressed, usually with a `Navigator.pop`; null disables it.
- `Widget? labelWidget`: Shown in place of `label`, such as an icon with text; null shows `label`.
- `bool isDefaultAction = false`: Whether it is the main action, such as Save.
- `bool isDestructiveAction = false`: Whether it deletes or discards something.
- `Object? data`: Anything your `RawAlertDialog.actionBuilder` needs to draw it, such as an icon.

Used with it: [`MinimalButton`](button.md).

## Read draft details

Open the details, then close the dialog. The focus goes back to the button that opened it.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => MinimalButton(
    child: Text('View draft details'),
    onPressed: () => showMinimalDialog<bool>(
      context,
      builder: (_) => const MinimalDialog(
        title: Text('Draft details'),
        message: Text('Only visible to you until you publish'),
        confirmLabel: Text('Done'),
      ),
    ),
  );
}
```
