# Popover: `WePopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`WeTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`WeMenu`](menu.md) for a list of commands.
- [`showWeDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`WePopover(…)`

- `required Widget Function(BuildContext, RawOverlayAnchor) builder`: Builds the button.
- `required Widget Function(BuildContext, void Function()) content`: Builds the content.
- `String? semanticLabel`: The name for a screen reader.
- `double width = 320`: The largest width.
- `bool alignEnd = false`: Whether its end is at the end of the button instead of its start at the start.

## Its pieces

`RawOverlayAnchor(…)`: What `RawPopover.anchorBuilder` gets to open and close the popover.

- `required MenuController controller`: The popover's controller.
- `required bool isOpen`: Whether the popover is open; false as soon as it begins to close.
- `required VoidCallback open`: Opens it.
- `required VoidCallback close`: Closes it.
- `required VoidCallback toggle`: Opens or closes it.

Used with it: [`WeButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Close it, then open it again with the keyboard.

```dart
import 'package:we_design_ui/we_design_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => WePopover(
    semanticLabel: 'Sharing details',
    builder: (_, anchor) => WeButton(
      onPressed: anchor.toggle,
      child: const Text('Sharing details'),
    ),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}
```
