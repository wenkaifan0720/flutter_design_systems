# Popover: `ComicPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`ComicTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`ComicMenuAnchor`](menu.md) for a list of commands.
- [`ComicDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`ComicPopover(…)`

- `required Widget Function(BuildContext, RawOverlayAnchor) anchorBuilder`: Builds the button.
- `required Widget Function(BuildContext, void Function()) builder`: Builds the content.
- `RawPopoverSide side = RawPopoverSide.below`: The side it prefers.
- `RawPopoverAlign align = RawPopoverAlign.start`: How it is aligned with the button.
- `double width = 320`: The largest width.
- `String? semanticLabel`: The name for a screen reader.
- `MenuController? controller`: Opens and closes the panel; null creates one.
- `ValueChanged<bool>? onOpenChanged`: Called with true when it opens and false when it closes.

## Its pieces

`RawOverlayAnchor(…)`: What `RawPopover.anchorBuilder` gets to open and close the popover.

- `required MenuController controller`: The popover's controller.
- `required bool isOpen`: Whether the popover is open; false as soon as it begins to close.
- `required VoidCallback open`: Opens it.
- `required VoidCallback close`: Closes it.
- `required VoidCallback toggle`: Opens or closes it.

`RawPopoverAlign`: `start`, `center`, `end`

`RawPopoverSide`: `below`, `above`, `start`, `end`

Used with it: [`ComicButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Close it, then open it again with the keyboard.

```dart
import 'package:comic_ui/comic_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => ComicPopover(
    semanticLabel: 'Sharing details',
    anchorBuilder: (_, anchor) =>
        ComicButton(onPressed: anchor.toggle, child: Text('Sharing details')),
    builder: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}
```
