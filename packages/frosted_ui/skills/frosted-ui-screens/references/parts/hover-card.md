# Hover card: `FrostedHoverCard`

A hover card previews what is behind a name while someone points at it.

**Use it** with a mouse, for a person or a page named in a text.

**Use instead:**

- [`FrostedTooltip`](tooltip.md) for a few words about a control.
- [`FrostedPopover`](popover.md) for something people open with a press.

## How it is made

`FrostedHoverCard(…)`

- `required Widget child`: What the pointer has to be over.
- `required Widget content`: What is in the card.
- `double width = 300`: The width of the card.
- `RawPopoverPlacement placement`: The side of the `child` and the distance from it.
- `String? semanticLabel`: The name of the card for a screen reader.
- `MenuController? controller`: Opens and closes the card from outside, as by a press on a phone; null uses its own.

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

Used with it: [`FrostedLink`](link.md).

## Preview a file owner

Rest the pointer on Mara Chen to preview her role. Press her name to read the same on the page.

```dart
import 'package:frosted_ui/frosted_ui.dart';

class PreviewOwner extends StatefulWidget {
  const PreviewOwner({super.key});
  @override
  State<PreviewOwner> createState() => _PreviewOwnerState();
}

class _PreviewOwnerState extends State<PreviewOwner> {
  bool showProfile = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      FrostedHoverCard(
        content: const Text('Design lead in Toronto.'),
        child: FrostedLink(
          'Mara Chen',
          link: 'Mara Chen',
          onPressed: () => setState(() => showProfile = !showProfile),
        ),
      ),
      const SizedBox(height: 12),
      if (showProfile) const Text('Mara Chen · Design lead in Toronto.'),
    ],
  );
}
```
