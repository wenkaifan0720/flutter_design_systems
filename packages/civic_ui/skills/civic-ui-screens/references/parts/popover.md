# Popover: `CivicPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`CivicTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`CivicMenu`](menu.md) for a list of commands.
- [`CivicDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`CivicPopover(…)`

- `required Widget Function(BuildContext, RawOverlayAnchor) builder`: Builds the button.
- `required Widget content`: The content.
- `Widget? title`: The title.
- `String? semanticLabel`: The name for a screen reader; `title` when null.
- `double width = 320`: The width; less on a narrow screen.
- `MenuController? controller`: Opens and closes the panel; null creates one.
- `ValueChanged<bool>? onOpenChanged`: Called with true when it opens and false when it closes.
- `RawPopoverSide side = RawPopoverSide.below`: The side of the button where it opens; the opposite one when there is no space.
- `RawPopoverAlign align = RawPopoverAlign.start`: Which side of the button it is aligned with.

## Its pieces

`RawOverlayAnchor(…)`: What `RawPopover.anchorBuilder` gets to open and close the popover.

- `required MenuController controller`: The popover's controller.
- `required bool isOpen`: Whether the popover is open; false as soon as it begins to close.
- `required VoidCallback open`: Opens it.
- `required VoidCallback close`: Closes it.
- `required VoidCallback toggle`: Opens or closes it.

`RawPopoverAlign`: `start`, `center`, `end`

`RawPopoverSide`: `below`, `above`, `start`, `end`

Used with it: [`CivicButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Close it, then open it again with the keyboard.

```dart
import 'package:civic_ui/civic_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => CivicPopover(
    title: Text('Sharing details'),
    content: const Text('Only invited people can read this file.'),
    builder: (context, anchor) => CivicButton.secondary(
      expand: false,
      onPressed: anchor.toggle,
      child: const Text('Sharing details'),
    ),
  );
}
```
