# Popover: `HologramPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`HologramTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`HologramMenu`](menu.md) for a list of commands.
- [`showHologramDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`HologramPopover(…)`

- `required Widget Function(BuildContext, RawOverlayAnchor) builder`: Builds the button that opens it.
- `required Widget Function(BuildContext, void Function()) content`: Builds what is in it.
- `String? semanticLabel`: Its label for a screen reader.
- `RawPopoverAlign align = RawPopoverAlign.start`: How it is aligned with the button: with its start, its centre or its end.
- `double width = 300`: Its greatest width.

## Its pieces

`RawOverlayAnchor(…)`: What `RawPopover.anchorBuilder` gets to open and close the popover.

- `required MenuController controller`: The popover's controller.
- `required bool isOpen`: Whether the popover is open; false as soon as it begins to close.
- `required VoidCallback open`: Opens it.
- `required VoidCallback close`: Closes it.
- `required VoidCallback toggle`: Opens or closes it.

`RawPopoverAlign`: `start`, `center`, `end`

Used with it: [`HologramButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Close it, then open it again with the keyboard.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => HologramPopover(
    semanticLabel: 'Sharing details',
    builder: (_, anchor) => HologramButton(
      onPressed: anchor.toggle,
      child: const Text('Sharing details'),
    ),
    content: (_, _) => const Text('Only invited people can read this file.'),
  );
}
```
