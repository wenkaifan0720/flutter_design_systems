# Slide to confirm in Pixel

Slide to confirm is a control that acts only once its knob is pushed all the way to the end; hold to confirm acts once a button is held down.

**Use it** for a step that must not happen by accident, such as paying or deleting.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/pixel_art.md) for a step that is easy to take back.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/pixel_art.md) when people need to read something before they decide.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Pay an invoice

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        PixelText('Invoice $invoice, \$48.00'),
        const PixelGapY(6),
        PixelSlideToConfirm(
          key: ValueKey(invoice),
          label: r'Slide to pay $48.00',
          workingLabel: 'Paying',
          doneLabel: 'Paid',
          onConfirm: pay,
        ),
        const PixelGapY(6),
        PixelButton(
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
  const PixelApp(
    home: Center(child: PayInvoice()),
  ),
);
```

## Delete a draft

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        PixelText(deleted ? 'The draft is deleted' : 'Draft: Autumn plans'),
        const PixelGapY(6),
        if (deleted)
          PixelButton(
            onPressed: () => setState(() => deleted = false),
            child: Text('Undo'),
          )
        else
          PixelHoldToConfirm(
            label: 'Hold to delete',
            isDestructiveAction: true,
            onConfirm: () => setState(() => deleted = true),
          ),
      ],
    ),
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: DeleteDraft()),
  ),
);
```

## Parameters

- `label`: The label, which says what sliding does.
- `onConfirm`: Called at the end; null disables it.
- `workingLabel`: The label while `onConfirm` runs; "Working" in the app's language when null.
- `doneLabel`: The label when it is done; "Done" in the app's language when null.
- `isDestructiveAction`: Whether the action is destructive, such as deleting.
- `onError`: Called with the error when `onConfirm` fails; null reports it to Flutter.

API: [PixelSlideToConfirm](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelSlideToConfirm-class.html)

## Parameters of PixelHoldToConfirm

- `label`: The label, which says what holding does.
- `onConfirm`: Called when the button is full; null disables it.
- `workingLabel`: The label while `onConfirm` runs; "Working" in the app's language when null.
- `doneLabel`: The label when it is done; "Done" in the app's language when null.
- `isDestructiveAction`: Whether the action is destructive, such as deleting.
- `onError`: Called with the error when `onConfirm` fails; null reports it to Flutter.
- `duration`: How long it has to be held.

API: [PixelHoldToConfirm](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelHoldToConfirm-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the knob, push it to the end with the arrow keys and press Enter. For a button, hold Space or Enter until it is full.
- **Without dragging.** Press the knob, then the place at the end of the track. A press beside the knob only shows where to take hold.
- **Screen readers.** Press either control twice within five seconds. After the first press it says what to do, and it reads out when it is working and when it is done.
- **Direction and type.** In right-to-left text the knob starts at the right and goes left. Long or large words wrap, and the track grows with them.
