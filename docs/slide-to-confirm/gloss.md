# Slide to confirm in Gloss

Slide to confirm is a control that acts only once its knob is pushed all the way to the end; hold to confirm acts once a button is held down.

**Use it** for a step that must not happen by accident, such as paying or deleting.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/gloss.md) for a step that is easy to take back.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/gloss.md) when people need to read something before they decide.

Package: [`gloss_ui`](https://pub.dev/packages/gloss_ui), added with `flutter pub add gloss_ui`. Setup, styles and palettes: [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/gloss.md).

## Pay an invoice

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
        GlossSlideToConfirm(
          key: ValueKey(invoice),
          label: r'Slide to pay $48.00',
          workingLabel: 'Paying',
          doneLabel: 'Paid',
          onConfirm: pay,
        ),
        const SizedBox(height: 12),
        GlossButton(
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
  const GlossApp(
    home: Center(child: PayInvoice()),
  ),
);
```

## Delete a draft

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
          GlossButton(
            onPressed: () => setState(() => deleted = false),
            child: Text('Undo'),
          )
        else
          GlossHoldToConfirm(
            label: 'Hold to delete',
            isDestructiveAction: true,
            onConfirm: () => setState(() => deleted = true),
          ),
      ],
    ),
  );
}

void main() => runApp(
  const GlossApp(
    home: Center(child: DeleteDraft()),
  ),
);
```

## Parameters

- `label`: The text, saying what sliding does.
- `onConfirm`: Called at the end; null disables it.
- `workingLabel`: The text while `onConfirm`'s Future runs; "Working" when null.
- `doneLabel`: The text when it is done; "Done" when null.
- `isDestructiveAction`: Whether it destroys something, which makes it red.
- `onError`: Called with what `onConfirm` failed with; when null, Flutter reports the error.

API: [GlossSlideToConfirm](https://pub.dev/documentation/gloss_ui/latest/gloss_ui/GlossSlideToConfirm-class.html)

## Parameters of GlossHoldToConfirm

- `label`: The label, saying what holding does.
- `onConfirm`: Called once it is full; null disables the button.
- `workingLabel`: The label while `onConfirm`'s Future runs; "Working" when null.
- `doneLabel`: The label when it is done; "Done" when null.
- `isDestructiveAction`: Whether it destroys something, which makes it red.
- `onError`: Called with what `onConfirm` failed with; when null, Flutter reports the error.
- `duration`: How long it has to be held.

API: [GlossHoldToConfirm](https://pub.dev/documentation/gloss_ui/latest/gloss_ui/GlossHoldToConfirm-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the knob, push it to the end with the arrow keys and press Enter. For a button, hold Space or Enter until it is full.
- **Without dragging.** Press the knob, then the place at the end of the track. A press beside the knob only shows where to take hold.
- **Screen readers.** Press either control twice within five seconds. After the first press it says what to do, and it reads out when it is working and when it is done.
- **Direction and type.** In right-to-left text the knob starts at the right and goes left. Long or large words wrap, and the track grows with them.
