# Slide to confirm in Liquid Glass

Slide to confirm is a control that acts only once its knob is pushed all the way to the end; hold to confirm acts once a button is held down.

**Use it** for a step that must not happen by accident, such as paying or deleting.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/liquid_glass.md) for a step that is easy to take back.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/liquid_glass.md) when people need to read something before they decide.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Pay an invoice

On a Mac, ask such things in an alert, as macOS does: the slide is for a phone and an iPad first.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
        GlassSlideToConfirm(
          key: ValueKey(invoice),
          label: r'Slide to pay $48.00',
          workingLabel: 'Paying',
          doneLabel: 'Paid',
          onConfirm: pay,
        ),
        const SizedBox(height: 12),
        GlassButton(
          onPressed: paid
              ? () => setState(() {
                  invoice++;
                  paid = false;
                })
              : null,
          child: const Text('Next invoice'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: PayInvoice()),
  ),
);
```

## Delete a draft

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
          GlassButton(
            onPressed: () => setState(() => deleted = false),
            child: const Text('Undo'),
          )
        else
          GlassHoldToConfirm(
            label: 'Hold to delete',
            isDestructiveAction: true,
            onConfirm: () => setState(() => deleted = true),
          ),
      ],
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: DeleteDraft()),
  ),
);
```

## Parameters

- `label`: The text on the track, which says what sliding does.
- `onConfirm`: The action. The control shows that it is working while the Future runs; null disables it.
- `workingLabel`: The text while the action runs; "Working" when null.
- `doneLabel`: The text when it is done; "Done" when null.
- `icon`: The sign on the knob; a chevron when null.
- `isDestructiveAction`: Whether it deletes or ends something: its knob is dyed red.
- `onError`: Hears what `onConfirm` failed with; Flutter's error report does when null.

API: [GlassSlideToConfirm](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassSlideToConfirm-class.html)

## Parameters of GlassHoldToConfirm

- `label`: The text on it, which says what holding does.
- `onConfirm`: The action. The control shows that it is working while the Future runs; null disables it.
- `workingLabel`: The text while the action runs; "Working" when null.
- `doneLabel`: The text when it is done; "Done" when null.
- `isDestructiveAction`: Whether it deletes or ends something. It is then red.
- `onError`: Hears what `onConfirm` failed with; Flutter's error report does when null.
- `duration`: How long it is held.

API: [GlassHoldToConfirm](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassHoldToConfirm-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the knob, push it to the end with the arrow keys and press Enter. For a button, hold Space or Enter until it is full.
- **Without dragging.** Press the knob, then the place at the end of the track. A press beside the knob only shows where to take hold.
- **Screen readers.** Activate either control twice within five seconds. It says what to do after the first time, and reads out when it is working and when it is done.
- **Direction and type.** In right-to-left text the knob starts at the right and goes left. Long or large words wrap, and the track grows with them.
