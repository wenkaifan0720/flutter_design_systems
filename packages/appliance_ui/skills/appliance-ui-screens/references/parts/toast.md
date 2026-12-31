# Toast or snackbar: `showApplianceToast`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`ApplianceBanner`](banner.md) for a message that stays.
- [`ApplianceDialog`](dialog.md) for a question that has to be answered.
- [`ApplianceSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showApplianceToast(context, message, …)` gives `RawToastController`: Shows a toast with `message`, and a button when `actionLabel` and `onAction` are given, as "Undo".

- `BuildContext context`: A context inside the app.
- `String message`: The text of the toast.
- `String? title`: A title above the text.
- `String? actionLabel`: The label of the button, such as "Undo".
- `VoidCallback? onAction`: Called when the button is pressed.
- `Duration? duration`: How long the toast stays: by default 4 seconds, or 10 with a button.
- `bool persist = false`: Whether the toast stays until it is closed.

## Its pieces

`ApplianceToaster(…)`: Shows the toasts of `showApplianceToast` over `child`, at the bottom of the screen.

- `required Widget child`: The app.

Used with it: [`ApplianceButton`](button.md).

## Confirm a save

Press Save draft twice. Each message has its number, so you see how two of them are shown.

```dart
import 'package:appliance_ui/appliance_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => ApplianceToaster(
    child: Center(
      child: Builder(
        builder: (context) => ApplianceButton(
          child: Text('Save draft'),
          onPressed: () =>
              showApplianceToast(context, 'Revision ${++revision} saved'),
        ),
      ),
    ),
  );
}
```
