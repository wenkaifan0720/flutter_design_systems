# Slide to confirm in Fluent

Slide to confirm is a control that acts only once its knob is pushed all the way to the end; hold to confirm acts once a button is held down.

**Use it** for a step that must not happen by accident, such as paying or deleting.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/fluent2.md) for a step that is easy to take back.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/fluent2.md) when people need to read something before they decide.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Pay an invoice

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
        Fluent2SlideToConfirm(
          key: ValueKey(invoice),
          label: r'Slide to pay $48.00',
          workingLabel: 'Paying',
          doneLabel: 'Paid',
          onConfirm: pay,
        ),
        const SizedBox(height: 12),
        Fluent2Button(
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
  const Fluent2App(
    home: Center(child: PayInvoice()),
  ),
);
```

## Delete a draft

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
          Fluent2Button(
            onPressed: () => setState(() => deleted = false),
            child: Text('Undo'),
          )
        else
          Fluent2HoldToConfirm(
            label: 'Hold to delete',
            isDestructiveAction: true,
            onConfirm: () => setState(() => deleted = true),
          ),
      ],
    ),
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: DeleteDraft()),
  ),
);
```

## Parameters

- `label`: The text on the track, such as "Slide to pay".
- `onConfirm`: Called when the user has confirmed; null disables it.
- `workingLabel`: The text while the Future of `onConfirm` runs; "Working" in the app's language when null.
- `doneLabel`: The text when it is done; "Done" in the app's language when null.
- `isDestructiveAction`: Whether it deletes something, which makes it red.
- `onError`: Called with the error when `onConfirm` fails; when null, the error goes to Flutter's error report.

API: [Fluent2SlideToConfirm](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2SlideToConfirm-class.html)

## Parameters of Fluent2HoldToConfirm

- `label`: The label, such as "Hold to delete".
- `onConfirm`: Called when the user has confirmed; null disables it.
- `workingLabel`: The text while the Future of `onConfirm` runs; "Working" in the app's language when null.
- `doneLabel`: The text when it is done; "Done" in the app's language when null.
- `isDestructiveAction`: Whether it deletes something, which makes it red.
- `onError`: Called with the error when `onConfirm` fails; when null, the error goes to Flutter's error report.
- `duration`: How long it has to be held.

API: [Fluent2HoldToConfirm](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2HoldToConfirm-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the knob, push it to the end with the arrow keys and press Enter. For a button, hold Space or Enter until it is full.
- **Without dragging.** Press the knob, then the place at the end of the track. A press beside the knob only shows where to take hold.
- **Screen readers.** Press either control twice within five seconds. After the first press it says what to do, and it reads out when it is working and when it is done.
- **Direction and type.** In right-to-left text the knob starts at the right and goes left. Long or large words wrap, and the track grows with them.
