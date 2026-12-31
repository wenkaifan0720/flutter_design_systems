# Slide to confirm: `FrostedSlideToConfirm`

Slide to confirm is a control that acts only once its knob is pushed all the way to the end; hold to confirm acts once a button is held down.

**Use it** for a step that must not happen by accident, such as paying or deleting.

**Use instead:**

- [`FrostedButton`](button.md) for a step that is easy to take back.
- [`FrostedDialog`](dialog.md) when people need to read something before they decide.

## How it is made

`FrostedSlideToConfirm(…)`

- `required String label`: The text on the track.
- `required RawConfirmCallback? onConfirm`: Called at the end; null disables it.
- `String? workingLabel`: The text while the Future runs; null uses "Working".
- `String? doneLabel`: The text when it is done; null uses "Done".
- `Widget? icon`: The icon on the knob; null uses an arrow.
- `bool isDestructiveAction = false`: Whether it deletes something, which makes it red.
- `RawConfirmErrorCallback? onError`: Called when `onConfirm` fails; null reports the error to Flutter.
- `FocusNode? focusNode`: The focus node; null uses its own.
- `bool autofocus = false`: Whether it gets the focus when it first appears.

## Its pieces

`FrostedHoldToConfirm(…)`: A button that has to be held until it is full, for what must not happen by accident, such as deleting.

- `required String label`: The label.
- `required RawConfirmCallback? onConfirm`: Called when it is full; null disables it.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it has to be held.
- `String? workingLabel`: The text while the Future runs; null uses "Working".
- `String? doneLabel`: The text when it is done; null uses "Done".
- `Widget? icon`: The icon before the label; null for none.
- `bool isDestructiveAction = false`: Whether it deletes something, which makes it red.
- `RawConfirmErrorCallback? onError`: Called when `onConfirm` fails; null reports the error to Flutter.
- `FocusNode? focusNode`: The focus node; null uses its own.
- `bool autofocus = false`: Whether it gets the focus when it first appears.

Used with it: [`FrostedButton`](button.md).

## Pay an invoice

Push the knob to the end to pay. Let go early and it goes back. The payment takes a second, then the next invoice can be paid.

```dart
import 'package:frosted_ui/frosted_ui.dart';

class PayInvoice extends StatefulWidget {
  const PayInvoice({super.key});
  @override
  State<PayInvoice> createState() => _PayInvoiceState();
}

class _PayInvoiceState extends State<PayInvoice> {
  var invoice = 214;
  var paid = false;

  Future<void> pay() async {
    // Your payment goes here. If it throws, the slide goes back.
    await Future<void>.delayed(const Duration(seconds: 1));
    if (mounted) setState(() => paid = true);
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Invoice $invoice, \$48.00'),
        const SizedBox(height: 12),
        FrostedSlideToConfirm(
          key: ValueKey(invoice),
          label: r'Slide to pay $48.00',
          workingLabel: 'Paying',
          doneLabel: 'Paid',
          onConfirm: pay,
        ),
        const SizedBox(height: 12),
        FrostedButton(
          onPressed: paid
              ? () => setState(() {
                  invoice++;
                  paid = false;
                })
              : null,
          child: Text('Next invoice'),
        ),
      ],
    ),
  );
}
```

## Delete a draft

Hold the button until it has filled. Let go early and it empties again. Undo brings the draft back.

```dart
import 'package:frosted_ui/frosted_ui.dart';

class DeleteDraft extends StatefulWidget {
  const DeleteDraft({super.key});
  @override
  State<DeleteDraft> createState() => _DeleteDraftState();
}

class _DeleteDraftState extends State<DeleteDraft> {
  var deleted = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(deleted ? 'The draft is deleted' : 'Draft: Autumn plans'),
        const SizedBox(height: 12),
        if (deleted)
          FrostedButton(
            onPressed: () => setState(() => deleted = false),
            child: Text('Undo'),
          )
        else
          FrostedHoldToConfirm(
            label: 'Hold to delete',
            isDestructiveAction: true,
            onConfirm: () => setState(() => deleted = true),
          ),
      ],
    ),
  );
}
```
