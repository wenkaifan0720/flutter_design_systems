# Slide to confirm in Ant Design

Slide to confirm is a control that acts only once its knob is pushed all the way to the end; hold to confirm acts once a button is held down.

**Use it** for a step that must not happen by accident, such as paying or deleting.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/ant.md) for a step that is easy to take back.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/ant.md) when people need to read something before they decide.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Pay an invoice

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        AntSlideToConfirm(
          key: ValueKey(invoice),
          label: r'Slide to pay $48.00',
          workingLabel: 'Paying',
          doneLabel: 'Paid',
          onConfirm: pay,
        ),
        const SizedBox(height: 12),
        AntButton(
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
  const AntApp(
    home: Center(child: PayInvoice()),
  ),
);
```

## Delete a draft

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
          AntButton(
            onPressed: () => setState(() => deleted = false),
            child: Text('Undo'),
          )
        else
          AntHoldToConfirm(
            label: 'Hold to delete',
            isDestructiveAction: true,
            onConfirm: () => setState(() => deleted = true),
          ),
      ],
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: DeleteDraft()),
  ),
);
```

## Parameters

- `label`: The words on the track: what sliding does.
- `onConfirm`: Called at the end; null turns it off. While the Future it returns runs, it can't be slid again.
- `workingLabel`: The words while `onConfirm`'s Future runs; null: "Working".
- `doneLabel`: The words once it is done; null: "Done".
- `icon`: The icon on the knob; null: an arrow.
- `isDestructiveAction`: Whether it destroys something: it is red.
- `onError`: Hears what `onConfirm` failed with; null: Flutter's error report does.

API: [AntSlideToConfirm](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntSlideToConfirm-class.html)

## Parameters of AntHoldToConfirm

- `label`: The words on the button: what holding does.
- `onConfirm`: Called at the end of `duration`; null turns it off. While the Future it returns runs, it can't be held again.
- `duration`: How long it is held.

API: [AntHoldToConfirm](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntHoldToConfirm-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the knob and push it with the arrow keys. Hold Space or Enter on the button to fill it.
- **Without dragging.** Press the knob, then the place at the end of the track. A press beside the knob only shows where to take hold.
- **Screen readers.** Activate either control twice within five seconds. It says what to do after the first time, and reads out when it is working and when it is done.
- **Direction and type.** In right-to-left text the knob starts at the right and goes left. Long or large words wrap, and the track grows with them.
