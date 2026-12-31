# Popover: `CyberdeckPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`CyberdeckTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`CyberdeckMenu`](menu.md) for a list of commands.
- [`CyberdeckDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`CyberdeckPopover(…)`

- `required RawOverlayAnchorBuilder anchorBuilder`: Builds the button that opens it.
- `required RawPopoverOverlayBuilder overlayBuilder`: Builds what is in the panel.
- `MenuController? controller`: Opens and closes it from outside.
- `RawPopoverPlacement placement`: Where it is beside the button.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`RawPopoverPlacement(…)`: Where a popover opens relative to its anchor.

- `RawPopoverSide side = RawPopoverSide.below`: The side it opens on when there is space.
- `RawPopoverAlign align = RawPopoverAlign.start`: How it lines up with the anchor.
- `double gap = 4`: The space between the anchor and the popover.
- `double margin = 8`: The least space to the edges of the screen, inside the safe area.
- `bool flip = true`: Whether it may open on the opposite side when its own has too little space.
- `double preferredExtent = 200`: The space it needs on its side; with less, it opens on the opposite side if that has more.
- `RawPopoverFit fit = RawPopoverFit.scroll`: Whether it gets smaller and scrolls, as a list, or needs its whole size, as a calendar.
- `bool matchAnchorWidth = true`: Whether it is as wide as its anchor, as the list of a select.
- `double maxWidth = 320`: How wide it may get for a wide item with `matchAnchorWidth`.

Has to be true: `maxWidth > 0`.

Used with it: [`CyberdeckButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Close it, then open it again with the keyboard.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => CyberdeckPopover(
    semanticLabel: 'Sharing details',
    anchorBuilder: (_, anchor) => CyberdeckButton(
      onPressed: anchor.toggle,
      child: const Text('Sharing details'),
    ),
    overlayBuilder: (_, _) =>
        const Text('Only invited people can read this file.'),
  );
}
```
