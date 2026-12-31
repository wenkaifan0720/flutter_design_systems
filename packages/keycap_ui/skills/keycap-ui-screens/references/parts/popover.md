# Popover: `KeycapPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`KeycapTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`KeycapMenu`](menu.md) for a list of commands.
- [`KeycapDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`KeycapPopover(…)`

- `required Widget Function(BuildContext, RawOverlayAnchor) builder`: Builds the button, which opens the panel with the anchor it gets.
- `required Widget Function(BuildContext, void Function()) content`: Builds the content, with a function that closes the panel.
- `String? semanticLabel`: The name for a screen reader.
- `RawPopoverAlign align = RawPopoverAlign.start`: Whether it is in line with the start, the middle or the end of the button.
- `double width = 300`: The width.

## Its pieces

`RawOverlayAnchor(…)`: What `RawPopover.anchorBuilder` gets to open and close the popover.

- `required MenuController controller`: The popover's controller.
- `required bool isOpen`: Whether the popover is open; false as soon as it begins to close.
- `required VoidCallback open`: Opens it.
- `required VoidCallback close`: Closes it.
- `required VoidCallback toggle`: Opens or closes it.

`RawPopoverAlign`: `start`, `center`, `end`

Used with it: [`KeycapButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Close it, then open it again with the keyboard.

```dart
import 'package:keycap_ui/keycap_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => KeycapPopover(
    semanticLabel: 'Sharing details',
    builder: (_, anchor) => KeycapButton(
      onPressed: anchor.toggle,
      child: const Text('Sharing details'),
    ),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}
```
