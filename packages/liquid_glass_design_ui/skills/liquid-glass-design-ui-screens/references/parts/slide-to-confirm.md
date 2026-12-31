# Slide to confirm: `GlassSlideToConfirm`

Slide to confirm is a control that acts only once its knob is pushed all the way to the end; hold to confirm acts once a button is held down.

**Use it** for a step that must not happen by accident, such as paying or deleting.

**Use instead:**

- [`GlassButton`](button.md) for a step that is easy to take back.
- [`showGlassAlert`](dialog.md) when people need to read something before they decide.

## How it is made

`GlassSlideToConfirm(…)`

- `required String label`: The text on the track, which says what sliding does.
- `required RawConfirmCallback? onConfirm`: The action. The control shows that it is working while the Future runs; null disables it.
- `String? workingLabel`: The text while the action runs; "Working" when null.
- `String? doneLabel`: The text when it is done; "Done" when null.
- `Widget? icon`: The sign on the knob; a chevron when null.
- `bool isDestructiveAction = false`: Whether it deletes or ends something: its knob is dyed red.
- `RawConfirmErrorCallback? onError`: Hears what `onConfirm` failed with; Flutter's error report does when null.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `Brightness? brightness`: Light or dark; null follows the platform.

Used with it: [`GlassButton`](button.md), [`GlassHoldToConfirm`](rows-and-forms.md).

## Pay an invoice

Push the knob to the end to pay. Let go early and it goes back. The payment takes a second, then the next invoice can be paid.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
        GlassSlideToConfirm(
          key: ValueKey(invoice),
          label: r'Slide to pay $48.00',
          workingLabel: 'Paying',
          doneLabel: 'Paid',
          onConfirm: pay,
        ),
        const SizedBox(height: 12),
        GlassButton(
          onPressed: paid
              ? () => setState(() {
                  invoice++;
                  paid = false;
                })
              : null,
          child: const Text('Next invoice'),
        ),
      ],
    ),
  );
}
```

## Delete a draft

Hold the button until it has filled. Let go early and it empties again. Undo brings the draft back.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
          GlassButton(
            onPressed: () => setState(() => deleted = false),
            child: const Text('Undo'),
          )
        else
          GlassHoldToConfirm(
            label: 'Hold to delete',
            isDestructiveAction: true,
            onConfirm: () => setState(() => deleted = true),
          ),
      ],
    ),
  );
}
```
