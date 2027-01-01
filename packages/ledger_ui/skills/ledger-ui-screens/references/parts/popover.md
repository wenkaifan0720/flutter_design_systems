# Popover: `LedgerPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`LedgerTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`LedgerMenuAnchor`](menu.md) for a list of commands.
- [`LedgerDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`LedgerPopover(…)`

- `required Widget Function(BuildContext, RawOverlayAnchor) anchor`: Builds the button that opens it.
- `required Widget child`: What is in the card.
- `required String semanticLabel`: The name of the card for a screen reader.
- `Widget? title`: The title of the card.
- `double width = 320`: Its greatest width.
- `bool alignEnd = false`: Whether it is aligned with the end of the button instead of the start.
- `ValueChanged<bool>? onOpenChanged`: Called with whether it is open, as it opens and as it begins to close.

Has to be true: `width > 0`.

## Its pieces

`RawOverlayAnchor(…)`: What `RawPopover.anchorBuilder` gets to open and close the popover.

- `required MenuController controller`: The popover's controller.
- `required bool isOpen`: Whether the popover is open; false as soon as it begins to close.
- `required VoidCallback open`: Opens it.
- `required VoidCallback close`: Closes it.
- `required VoidCallback toggle`: Opens or closes it.

Used with it: [`LedgerButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Close it, then open it again with the keyboard.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => LedgerPopover(
    semanticLabel: 'Sharing details',
    anchor: (_, anchor) =>
        LedgerButton(Text('Sharing details'), onPressed: anchor.toggle),
    child: const Text('Only invited people can read this file.'),
  );
}
```
