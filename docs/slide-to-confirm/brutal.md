# Slide to confirm in Brutalism

Slide to confirm is a control that acts only once its knob is pushed all the way to the end; hold to confirm acts once a button is held down.

**Use it** for a step that must not happen by accident, such as paying or deleting.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/brutal.md) for a step that is easy to take back.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/brutal.md) when people need to read something before they decide.

Package: [`brutal_ui`](https://pub.dev/packages/brutal_ui), added with `flutter pub add brutal_ui`. Setup, styles and palettes: [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal.md).

## Pay an invoice

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
        BrutalSlideToConfirm(
          key: ValueKey(invoice),
          label: r'Slide to pay $48.00',
          workingLabel: 'Paying',
          doneLabel: 'Paid',
          onConfirm: pay,
        ),
        const SizedBox(height: 12),
        BrutalButton(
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
  const BrutalApp(
    home: Center(child: PayInvoice()),
  ),
);
```

## Delete a draft

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
          BrutalButton(
            onPressed: () => setState(() => deleted = false),
            child: Text('Undo'),
          )
        else
          BrutalHoldToConfirm(
            label: 'Hold to delete',
            isDestructiveAction: true,
            onConfirm: () => setState(() => deleted = true),
          ),
      ],
    ),
  );
}

void main() => runApp(
  const BrutalApp(
    home: Center(child: DeleteDraft()),
  ),
);
```

## Parameters

- `label`: What sliding does.
- `onConfirm`: Called when the block reaches the end; null disables it.
- `workingLabel`: The label while the Future runs; null uses "Working".
- `doneLabel`: The label when it is done; null uses "Done".
- `isDestructiveAction`: Whether this destroys something; the block and the track behind it are then red.
- `onError`: Called with an error of `onConfirm`; null reports it to Flutter.

API: [BrutalSlideToConfirm](https://pub.dev/documentation/brutal_ui/latest/brutal_ui/BrutalSlideToConfirm-class.html)

## Parameters of BrutalHoldToConfirm

- `label`: What holding does.
- `onConfirm`: Called when the button is full; null disables it.
- `workingLabel`: The label while the Future runs; null uses "Working".
- `doneLabel`: The label when it is done; null uses "Done".
- `isDestructiveAction`: Whether this destroys something; the button is then red.
- `onError`: Called with an error of `onConfirm`; null reports it to Flutter.
- `duration`: How long it has to be held.

API: [BrutalHoldToConfirm](https://pub.dev/documentation/brutal_ui/latest/brutal_ui/BrutalHoldToConfirm-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the knob, push it to the end with the arrow keys and press Enter. For a button, hold Space or Enter until it is full.
- **Without dragging.** Press the knob, then the place at the end of the track. A press beside the knob only shows where to take hold.
- **Screen readers.** Press either control twice within five seconds. After the first press it says what to do, and it reads out when it is working and when it is done.
- **Direction and type.** In right-to-left text the knob starts at the right and goes left. Long or large words wrap, and the track grows with them.
