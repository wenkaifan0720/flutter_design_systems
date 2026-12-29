# Slide to confirm in Nothing OS

Slide to confirm is a control that acts only once its knob is pushed all the way to the end; hold to confirm acts once a button is held down.

**Use it** for a step that must not happen by accident, such as paying or deleting.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/nothing.md) for a step that is easy to take back.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/nothing.md) when people need to read something before they decide.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Pay an invoice

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
        NothingSlideToConfirm(
          key: ValueKey(invoice),
          label: r'Slide to pay $48.00',
          workingLabel: 'Paying',
          doneLabel: 'Paid',
          onConfirm: pay,
        ),
        const SizedBox(height: 12),
        NothingButton(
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

void main() => runApp(
  const NothingApp(
    home: Center(child: PayInvoice()),
  ),
);
```

## Delete a draft

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
          NothingButton(
            onPressed: () => setState(() => deleted = false),
            child: Text('Undo'),
          )
        else
          NothingHoldToConfirm(
            label: 'Hold to delete',
            isDestructiveAction: true,
            onConfirm: () => setState(() => deleted = true),
          ),
      ],
    ),
  );
}

void main() => runApp(
  const NothingApp(
    home: Center(child: DeleteDraft()),
  ),
);
```

## Parameters

- `label`: What it asks for, such as “Slide to pay”.
- `onConfirm`: The action. It shows that it is working while the Future runs, and goes back if that throws.
- `workingLabel`: The words while the action runs.
- `doneLabel`: The words once it is done.
- `icon`: The sign on the disc. An arrow by default.
- `isDestructiveAction`: Draws it in red, for an action that destroys something.
- `onError`: Hears what the action failed with.
- `style`: The style of this slide: `backgroundColor` is the disc and its pill, `iconColor` what stands on them, and `borderRadius` how round it is.

API: [NothingSlideToConfirm](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingSlideToConfirm-class.html)

## Parameters of NothingHoldToConfirm

- `label`: What it asks for, such as “Hold to delete”.
- `onConfirm`: The action. It shows that it is working while the Future runs, and goes back if that throws.
- `workingLabel`: The words while the action runs.
- `doneLabel`: The words once it is done.
- `isDestructiveAction`: Draws it in red, for an action that destroys something.
- `onError`: Hears what the action failed with.
- `duration`: How long to hold.
- `style`: The style of this button: `backgroundColor` is what it fills with, `side` its edge, and `borderRadius` how round it is.

API: [NothingHoldToConfirm](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingHoldToConfirm-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the knob and push it with the arrow keys. Hold Space or Enter on the button to fill it.
- **Without dragging.** Press the knob, then the place at the end of the track. A press beside the knob only shows where to take hold.
- **Screen readers.** Activate either control twice within five seconds. It says what to do after the first time, and reads out when it is working and when it is done.
- **Direction and type.** In right-to-left text the knob starts at the right and goes left. Long or large words wrap, and the track grows with them.
