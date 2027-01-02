# Slide to confirm

Slide to confirm is a control that acts only once its knob is pushed all the way to the end; hold to confirm acts once a button is held down.

**Use it** for a step that must not happen by accident, such as paying or deleting.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button.md) for a step that is easy to take back.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog.md) when people need to read something before they decide.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/slide-to-confirm/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/slide-to-confirm/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/slide-to-confirm/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/slide-to-confirm/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/slide-to-confirm/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/slide-to-confirm/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/slide-to-confirm/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/slide-to-confirm/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/slide-to-confirm/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/slide-to-confirm/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/slide-to-confirm/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/slide-to-confirm/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/slide-to-confirm/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/slide-to-confirm/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/slide-to-confirm/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/slide-to-confirm/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/slide-to-confirm/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/slide-to-confirm/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/slide-to-confirm/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/slide-to-confirm/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/slide-to-confirm/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/slide-to-confirm/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/slide-to-confirm/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/slide-to-confirm/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/slide-to-confirm/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/slide-to-confirm/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/slide-to-confirm/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/slide-to-confirm/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/slide-to-confirm/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/slide-to-confirm/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/slide-to-confirm/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/slide-to-confirm/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/slide-to-confirm/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/slide-to-confirm/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/slide-to-confirm/cupertino.md).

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

- `label`: The label, which says what sliding does.
- `onConfirm`: Called at the end; null disables it.
- `workingLabel`: The label while `onConfirm` runs; "Working" in the app's language when null.
- `doneLabel`: The label when it is done; "Done" in the app's language when null.
- `icon`: The icon on the handle; an arrow when null.
- `isDestructiveAction`: Whether the action is destructive, such as deleting.
- `onError`: Called with the error when `onConfirm` fails; when null, Flutter reports it.

API: [AntSlideToConfirm](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntSlideToConfirm-class.html)

## Parameters of AntHoldToConfirm

- `label`: The label, which says what holding does.
- `onConfirm`: Called when it was held long enough; null disables it.
- `duration`: How long it must be held.

API: [AntHoldToConfirm](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntHoldToConfirm-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the knob, push it to the end with the arrow keys and press Enter. For a button, hold Space or Enter until it is full.
- **Without dragging.** Press the knob, then the place at the end of the track. A press beside the knob only shows where to take hold.
- **Screen readers.** Press either control twice within five seconds. After the first press it says what to do, and it reads out when it is working and when it is done.
- **Direction and type.** In right-to-left text the knob starts at the right and goes left. Long or large words wrap, and the track grows with them.
