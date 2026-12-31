# Toast or snackbar: `LedgerToast.show`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`LedgerBanner`](banner.md) for a message that stays.
- [`LedgerDialog`](dialog.md) for a question that has to be answered.
- [`LedgerSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`LedgerToast.show(context, message, …)` gives `RawToastController?`: Shows `message`.

- `BuildContext context`: A context inside the app.
- `String message`: The text of the toast.
- `Widget icon = const Icon(LucideIcons.check)`
- `String? actionLabel`: The label of the button, such as "Undo".
- `VoidCallback? onActionPressed`: Called when the button is pressed.

## Its pieces

`LedgerToaster(…)`

- `required Widget child`: What the toasts are shown over.

Used with it: [`LedgerButton`](button.md).

## Confirm a save

Press Save draft twice. Each message has its number, so you see whether this design system shows them together, one after the other, or the new one in place of the old.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => LedgerToaster(
    child: Center(
      child: Builder(
        builder: (context) => LedgerButton(
          Text('Save draft'),
          onPressed: () =>
              LedgerToast.show(context, 'Revision ${++revision} saved'),
        ),
      ),
    ),
  );
}
```
