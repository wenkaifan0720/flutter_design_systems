# Slide to confirm in Mac OS 9

Slide to confirm is a control that acts only once its knob is pushed all the way to the end; hold to confirm acts once a button is held down.

**Use it** for a step that must not happen by accident, such as paying or deleting.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/mac_os_9.md) for a step that is easy to take back.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/mac_os_9.md) when people need to read something before they decide.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Pay an invoice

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

void main() => runApp(
  const MacOs9App(
    home: Center(child: PayInvoice()),
  ),
);
```

## Delete a draft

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

void main() => runApp(
  const MacOs9App(
    home: Center(child: DeleteDraft()),
  ),
);
```

## Parameters

- `label`: What the slide does.
- `onConfirm`: Called at the end.
- `workingLabel`: What it says while the `Future` of `onConfirm` runs.
- `doneLabel`: What it says when that is done.
- `isDestructiveAction`: Whether something is lost by it: the slide is red.
- `onError`: Called if `onConfirm` throws.

API: [MacOs9SlideToConfirm](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9SlideToConfirm-class.html)

## Parameters of MacOs9HoldToConfirm

- `label`: What the button does.
- `onConfirm`: Called at the end.
- `duration`: How long it is held.
- `workingLabel`: What it says while the `Future` of `onConfirm` runs.
- `doneLabel`: What it says when that is done.
- `isDestructiveAction`: Whether something is lost by it: it fills in red.
- `onError`: Called if `onConfirm` throws.

API: [MacOs9HoldToConfirm](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9HoldToConfirm-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the knob, push it to the end with the arrow keys and press Enter. For a button, hold Space or Enter until it is full.
- **Without dragging.** Press the knob, then the place at the end of the track. A press beside the knob only shows where to take hold.
- **Screen readers.** Press either control twice within five seconds. After the first press it says what to do, and it reads out when it is working and when it is done.
- **Direction and type.** In right-to-left text the knob starts at the right and goes left. Long or large words wrap, and the track grows with them.
