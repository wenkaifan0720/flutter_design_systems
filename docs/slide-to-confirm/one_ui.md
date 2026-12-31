# Slide to confirm in One UI

Slide to confirm is a control that acts only once its knob is pushed all the way to the end; hold to confirm acts once a button is held down.

**Use it** for a step that must not happen by accident, such as paying or deleting.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/one_ui.md) for a step that is easy to take back.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/one_ui.md) when people need to read something before they decide.

Package: [`one_design_ui`](https://pub.dev/packages/one_design_ui), added with `flutter pub add one_design_ui`. Setup, styles and palettes: [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/one_ui.md).

## Pay an invoice

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
        OneSlideToConfirm(
          key: ValueKey(invoice),
          label: r'Slide to pay $48.00',
          workingLabel: 'Paying',
          doneLabel: 'Paid',
          onConfirm: pay,
        ),
        const SizedBox(height: 12),
        OneButton(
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
  const OneApp(
    home: Center(child: PayInvoice()),
  ),
);
```

## Delete a draft

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
          OneButton(
            onPressed: () => setState(() => deleted = false),
            child: Text('Undo'),
          )
        else
          OneHoldToConfirm(
            label: 'Hold to delete',
            isDestructiveAction: true,
            onConfirm: () => setState(() => deleted = true),
          ),
      ],
    ),
  );
}

void main() => runApp(
  const OneApp(
    home: Center(child: DeleteDraft()),
  ),
);
```

## Parameters

- `label`: The label, for what sliding does.
- `onConfirm`: Called at the end; null disables it.
- `workingLabel`: The label while `onConfirm` is running; null is "Working".
- `doneLabel`: The label when it is done; null is "Done".
- `icon`: The icon on the knob; null shows an arrow.
- `isDestructiveAction`: Whether it deletes something: it is red.
- `onError`: Called with the error if `onConfirm` fails; null reports it to Flutter.
- `style`: Its style, over `OneThemeData.confirmStyle`: the track (`OneStyle.backgroundColor`), the icon on the knob (`OneStyle.iconColor`) and its size, the text and the corners.

API: [OneSlideToConfirm](https://pub.dev/documentation/one_design_ui/latest/one_design_ui/OneSlideToConfirm-class.html)

## Parameters of OneHoldToConfirm

- `label`: The label, for what holding does.
- `onConfirm`: Called after `duration`; null disables it.
- `workingLabel`: The label while `onConfirm` is running; null is "Working".
- `doneLabel`: The label when it is done; null is "Done".
- `isDestructiveAction`: Whether it deletes something: it is red.
- `onError`: Called with the error if `onConfirm` fails; null reports it to Flutter.
- `duration`: How long it must be held.
- `style`: Its style, over `OneThemeData.confirmStyle`: the background, the outline, the text, the icon, the corners, the space inside and the smallest size.

API: [OneHoldToConfirm](https://pub.dev/documentation/one_design_ui/latest/one_design_ui/OneHoldToConfirm-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the knob, push it to the end with the arrow keys and press Enter. For a button, hold Space or Enter until it is full.
- **Without dragging.** Press the knob, then the place at the end of the track. A press beside the knob only shows where to take hold.
- **Screen readers.** Press either control twice within five seconds. After the first press it says what to do, and it reads out when it is working and when it is done.
- **Direction and type.** In right-to-left text the knob starts at the right and goes left. Long or large words wrap, and the track grows with them.
