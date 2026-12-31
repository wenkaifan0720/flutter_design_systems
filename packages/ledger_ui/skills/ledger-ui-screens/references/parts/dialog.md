# Dialog: `LedgerDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`LedgerPopover`](popover.md) for a note about one thing on the screen.
- [`LedgerSheet.show`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`LedgerToast.show`](toast.md) to say that something is done.

## How it is made

`LedgerDialog(…)`

- `required Widget title`: The title.
- `Widget? body`: The text below the title.
- `List<Widget> children = const []`: What is below the text, such as a field.
- `LedgerDialogType type = LedgerDialogType.confirm`: What it asks, which sets its buttons; not used with `actions`.
- `Widget? confirmLabel`: The label of the main button; null says "Confirm", "Delete" or "Got it" by `type`.
- `Widget? cancelLabel`: The label of the cancel button; null says "Cancel" in the app's language.
- `VoidCallback? onConfirmPressed`: Called by the main button; null disables it.
- `VoidCallback? onCancelPressed`: Called by the cancel button; null closes the dialog.
- `List<LedgerDialogAction>? actions`: Buttons in place of the two of `type`, the main one last.

Has to be true: `actions == null || (confirmLabel == null && cancelLabel == null && onConfirmPressed == null && onCancelPressed == null)`.

`LedgerDialog.show(context, …)` gives `Future<bool?>`: Shows a dialog over the page.

- `BuildContext context`: A context inside the app, below its navigator.
- `required String title`: The title.
- `String? body`: The text below the title.
- `List<Widget> children = const []`: What is below the text, such as a field.
- `LedgerDialogType type = LedgerDialogType.confirm`: What it asks, which sets its buttons; not used with `actions`.
- `String? confirmLabel`: The label of the main button; null says "Confirm", "Delete" or "Got it" by `type`.
- `String? cancelLabel`: The label of the cancel button; null says "Cancel" in the app's language.

`LedgerDialog.showActions<T>(context, …)` gives `Future<T?>`: Shows a dialog with `actions` over the page.

- `BuildContext context`: A context inside the app, below its navigator.
- `required String title`: The title.
- `required List<LedgerDialogAction> actions`: Buttons in place of the two of `type`, the main one last.
- `String? body`: The text below the title.
- `List<Widget> children = const []`: What is below the text, such as a field.

## Its pieces

`LedgerDialogAction(label, …)`: A button of a `LedgerDialog` that has `LedgerDialog.actions`.

- `String label`: Its label.
- `VoidCallback? onPressed`: Called when pressed.
- `Object? value`: The result of `LedgerDialog.showActions` when this button is pressed.
- `bool isDefaultAction = false`: Whether it is the main button: it is green.
- `bool isDestructiveAction = false`: Whether it deletes something: it is red.

`LedgerDialogType`: `confirm`, `destructive`, `acknowledge`

Used with it: [`LedgerButton`](button.md).

## Read draft details

Open the details, then close the dialog. The focus goes back to the button that opened it.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => LedgerButton.filled(
    Text('View draft details'),
    onPressed: () => LedgerDialog.show(
      context,
      title: 'Draft details',
      body: 'Only visible to you until you publish',
      type: LedgerDialogType.acknowledge,
      confirmLabel: 'Done',
    ),
  );
}
```
