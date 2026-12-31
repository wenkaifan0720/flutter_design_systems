# Slide to confirm in Neumorphism

Slide to confirm is a control that acts only once its knob is pushed all the way to the end; hold to confirm acts once a button is held down.

**Use it** for a step that must not happen by accident, such as paying or deleting.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/neumorphism.md) for a step that is easy to take back.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/neumorphism.md) when people need to read something before they decide.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Pay an invoice

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        NeumorphicSlideToConfirm(
          key: ValueKey(invoice),
          label: r'Slide to pay $48.00',
          workingLabel: 'Paying',
          doneLabel: 'Paid',
          onConfirm: pay,
        ),
        const SizedBox(height: 12),
        NeumorphicButton(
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
  const NeumorphicApp(
    home: Center(child: PayInvoice()),
  ),
);
```

## Delete a draft

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
          NeumorphicButton(
            onPressed: () => setState(() => deleted = false),
            child: Text('Undo'),
          )
        else
          NeumorphicHoldToConfirm(
            label: 'Hold to delete',
            isDestructiveAction: true,
            onConfirm: () => setState(() => deleted = true),
          ),
      ],
    ),
  );
}

void main() => runApp(
  const NeumorphicApp(
    home: Center(child: DeleteDraft()),
  ),
);
```

## Parameters

- `label`: The text on the track, which says what it does.
- `onConfirm`: Called at the end; null disables it.
- `workingLabel`: The text while the Future of `onConfirm` runs; null says "Working" in the user's language.
- `doneLabel`: The text when it is done; null says "Done" in the user's language.
- `isDestructiveAction`: Whether it destroys something.
- `onError`: Called with the error when `onConfirm` fails; null reports it to Flutter.

API: [NeumorphicSlideToConfirm](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicSlideToConfirm-class.html)

## Parameters of NeumorphicHoldToConfirm

- `label`: The text on the button, which says what it does.
- `onConfirm`: Called when it has been held long enough; null disables it.
- `workingLabel`: The text while the Future of `onConfirm` runs; null says "Working" in the user's language.
- `doneLabel`: The text when it is done; null says "Done" in the user's language.
- `isDestructiveAction`: Whether it destroys something.
- `onError`: Called with the error when `onConfirm` fails; null reports it to Flutter.
- `duration`: How long it has to be held.

API: [NeumorphicHoldToConfirm](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicHoldToConfirm-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the knob, push it to the end with the arrow keys and press Enter. For a button, hold Space or Enter until it is full.
- **Without dragging.** Press the knob, then the place at the end of the track. A press beside the knob only shows where to take hold.
- **Screen readers.** Press either control twice within five seconds. After the first press it says what to do, and it reads out when it is working and when it is done.
- **Direction and type.** In right-to-left text the knob starts at the right and goes left. Long or large words wrap, and the track grows with them.
