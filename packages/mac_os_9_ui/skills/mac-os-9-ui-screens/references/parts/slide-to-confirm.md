# Slide to confirm: `MacOs9SlideToConfirm`

Slide to confirm is a control that acts only once its knob is pushed all the way to the end; hold to confirm acts once a button is held down.

**Use it** for a step that must not happen by accident, such as paying or deleting.

**Use instead:**

- [`MacOs9Button`](button.md) for a step that is easy to take back.
- [`showMacOs9Dialog`](dialog.md) when people need to read something before they decide.

## How it is made

`MacOs9SlideToConfirm(…)`

- `required String label`: What the slide does.
- `required RawConfirmCallback? onConfirm`: Called at the end.
- `String? workingLabel`: What it says while the `Future` of `onConfirm` runs.
- `String? doneLabel`: What it says when that is done.
- `bool isDestructiveAction = false`: Whether something is lost by it: the slide is red.
- `RawConfirmErrorCallback? onError`: Called if `onConfirm` throws.
- `FocusNode? focusNode`: The focus of the slide.
- `bool autofocus = false`: Whether it takes the focus when it appears.

Used with it: [`MacOs9Button`](button.md), [`MacOs9HoldToConfirm`](rows-and-forms.md).

## Pay an invoice

Push the knob to the end to pay. Let go early and it goes back. The payment takes a second, then the next invoice can be paid.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
        MacOs9SlideToConfirm(
          key: ValueKey(invoice),
          label: r'Slide to pay $48.00',
          workingLabel: 'Paying',
          doneLabel: 'Paid',
          onConfirm: pay,
        ),
        const SizedBox(height: 12),
        MacOs9Button(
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
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
          MacOs9Button(
            onPressed: () => setState(() => deleted = false),
            child: Text('Undo'),
          )
        else
          MacOs9HoldToConfirm(
            label: 'Hold to delete',
            isDestructiveAction: true,
            onConfirm: () => setState(() => deleted = true),
          ),
      ],
    ),
  );
}
```
