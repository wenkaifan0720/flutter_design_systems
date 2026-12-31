# Slide to confirm in Polariscope

Slide to confirm is a control that acts only once its knob is pushed all the way to the end; hold to confirm acts once a button is held down.

**Use it** for a step that must not happen by accident, such as paying or deleting.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/polariscope.md) for a step that is easy to take back.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/polariscope.md) when people need to read something before they decide.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Pay an invoice

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
        PolariscopeSlideToConfirm(
          key: ValueKey(invoice),
          label: r'Slide to pay $48.00',
          workingLabel: 'Paying',
          doneLabel: 'Paid',
          onConfirm: pay,
        ),
        const SizedBox(height: 12),
        PolariscopeButton(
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
  const PolariscopeApp(
    home: Center(child: PayInvoice()),
  ),
);
```

## Delete a draft

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
          PolariscopeButton(
            onPressed: () => setState(() => deleted = false),
            child: Text('Undo'),
          )
        else
          PolariscopeHoldToConfirm(
            label: 'Hold to delete',
            isDestructiveAction: true,
            onConfirm: () => setState(() => deleted = true),
          ),
      ],
    ),
  );
}

void main() => runApp(
  const PolariscopeApp(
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

API: [PolariscopeSlideToConfirm](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeSlideToConfirm-class.html)

## Parameters of PolariscopeHoldToConfirm

- `label`: The label, which says what holding does.
- `onConfirm`: Called when the button is full; null disables it.
- `workingLabel`: The label while `onConfirm` runs; "Working" in the app's language when null.
- `doneLabel`: The label when it is done; "Done" in the app's language when null.
- `isDestructiveAction`: Whether the action is destructive, such as deleting.
- `onError`: Called with the error when `onConfirm` fails; null reports it to Flutter.
- `duration`: How long it has to be held.

API: [PolariscopeHoldToConfirm](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeHoldToConfirm-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the knob, push it to the end with the arrow keys and press Enter. For a button, hold Space or Enter until it is full.
- **Without dragging.** Press the knob, then the place at the end of the track. A press beside the knob only shows where to take hold.
- **Screen readers.** Press either control twice within five seconds. After the first press it says what to do, and it reads out when it is working and when it is done.
- **Direction and type.** In right-to-left text the knob starts at the right and goes left. Long or large words wrap, and the track grows with them.
