# Popover: `FrostedPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`FrostedTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`FrostedMenu`](menu.md) for a list of commands.
- [`FrostedDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`FrostedPopover(…)`

- `required Widget Function(BuildContext, MenuController, Widget?) builder`: Builds the control.
- `required Widget content`: What is in the panel.
- `Widget? child`: A widget for `builder` that isn't built again with the control.
- `double width = 288`: The width of the panel.
- `RawPopoverPlacement placement`: The side of the control and the distance from it.
- `String? semanticLabel`: The name of the panel for a screen reader.
- `MenuController? controller`: Opens and closes the panel from outside; null uses its own.
- `ValueChanged<bool>? onOpenChanged`: Called with whether the panel is open.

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

Used with it: [`FrostedButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Close it, then open it again with the keyboard.

```dart
import 'package:frosted_ui/frosted_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => FrostedPopover(
    semanticLabel: 'Sharing details',
    builder: (_, controller, child) => FrostedButton.glass(
      child: Text('Sharing details'),
      onPressed: () =>
          controller.isOpen ? controller.close() : controller.open(),
    ),
    content: const Text('Only invited people can read this file.'),
  );
}
```
