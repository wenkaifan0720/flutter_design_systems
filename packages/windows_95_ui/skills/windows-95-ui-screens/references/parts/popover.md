# Popover: `Win95Popover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`Win95Tooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`Win95Menu`](menu.md) for a list of commands.
- [`showWin95Dialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`Win95Popover(…)`

- `required Widget Function(BuildContext, RawOverlayAnchor) builder`: Builds the control, which opens the pane with `anchor.toggle`.
- `required Widget Function(BuildContext, void Function()) content`: Builds what is in the pane.
- `String? semanticLabel`: The name of the pane for a screen reader.
- `RawPopoverSide side = RawPopoverSide.below`: The side of the control where it opens; the other one when there is no room.
- `bool alignEnd = false`: Whether it ends where the control ends, instead of beginning with it.
- `int width = 240`: How wide it is at most, in pixels.

## Its pieces

`RawOverlayAnchor(…)`: What `RawPopover.anchorBuilder` gets to open and close the popover.

- `required MenuController controller`: The popover's controller.
- `required bool isOpen`: Whether the popover is open; false as soon as it begins to close.
- `required VoidCallback open`: Opens it.
- `required VoidCallback close`: Closes it.
- `required VoidCallback toggle`: Opens or closes it.

`RawPopoverSide`: `below`, `above`, `start`, `end`

Used with it: [`Win95Button`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Close it, then open it again with the keyboard.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => Win95Popover(
    semanticLabel: 'Sharing details',
    builder: (_, anchor) => Win95Button(
      onPressed: anchor.toggle,
      child: const Text('Sharing details'),
    ),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}
```
