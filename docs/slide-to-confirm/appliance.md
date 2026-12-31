# Slide to confirm in Appliance

Slide to confirm is a control that acts only once its knob is pushed all the way to the end; hold to confirm acts once a button is held down.

**Use it** for a step that must not happen by accident, such as paying or deleting.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/appliance.md) for a step that is easy to take back.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/appliance.md) when people need to read something before they decide.

Package: [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. Setup, styles and palettes: [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md).

## Pay an invoice

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        ApplianceSlideToConfirm(
          key: ValueKey(invoice),
          label: r'Slide to pay $48.00',
          workingLabel: 'Paying',
          doneLabel: 'Paid',
          onConfirm: pay,
        ),
        const SizedBox(height: 12),
        ApplianceButton(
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
  const ApplianceApp(
    home: Center(child: PayInvoice()),
  ),
);
```

## Delete a draft

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
          ApplianceButton(
            onPressed: () => setState(() => deleted = false),
            child: Text('Undo'),
          )
        else
          ApplianceHoldToConfirm(
            label: 'Hold to delete',
            isDestructiveAction: true,
            onConfirm: () => setState(() => deleted = true),
          ),
      ],
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: DeleteDraft()),
  ),
);
```

## Parameters

- `label`: The text in it, which says what sliding does.
- `onConfirm`: Called at the end; null disables it.
- `workingLabel`: The text while the Future of `onConfirm` runs; null says "Working" in the user's language.
- `doneLabel`: The text when it is done; null says "Done" in the user's language.
- `isDestructiveAction`: Whether the action destroys something; the control is then in the danger colour.
- `onError`: Called with the error when `onConfirm` fails; null reports it to Flutter.

API: [ApplianceSlideToConfirm](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceSlideToConfirm-class.html)

## Parameters of ApplianceHoldToConfirm

- `label`: The label, which says what holding does.
- `onConfirm`: Called when it was held long enough; null disables it.
- `workingLabel`: The label while the Future of `onConfirm` runs; null says "Working" in the user's language.
- `doneLabel`: The label when it is done; null says "Done" in the user's language.
- `isDestructiveAction`: Whether the action destroys something; the label and the lights are then in the danger colour.
- `onError`: Called with the error when `onConfirm` fails; null reports it to Flutter.
- `duration`: How long it must be held.

API: [ApplianceHoldToConfirm](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceHoldToConfirm-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the knob, push it to the end with the arrow keys and press Enter. For a button, hold Space or Enter until it is full.
- **Without dragging.** Press the knob, then the place at the end of the track. A press beside the knob only shows where to take hold.
- **Screen readers.** Press either control twice within five seconds. After the first press it says what to do, and it reads out when it is working and when it is done.
- **Direction and type.** In right-to-left text the knob starts at the right and goes left. Long or large words wrap, and the track grows with them.
