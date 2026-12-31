# Hover card: `ComicHoverCard`

A hover card previews what is behind a name while someone points at it.

**Use it** with a mouse, for a person or a page named in a text.

**Use instead:**

- [`ComicTooltip`](tooltip.md) for a few words about a control.
- [`ComicPopover`](popover.md) for something people open with a press.

## How it is made

`ComicHoverCard(…)`

- `required Widget child`: The widget that the card is about.
- `required Widget card`: The content of the card.
- `RawPopoverSide side = RawPopoverSide.below`: The side of `child` where it opens, when there is space.
- `RawPopoverAlign align = RawPopoverAlign.start`: How it is aligned with `child`.
- `double width = 280`: The width of the card.
- `String? semanticLabel`: The name of the card for a screen reader.
- `MenuController? controller`: Opens and closes it from outside, as for a tap on a phone; null creates one.

## Its pieces

`RawPopoverAlign`: `start`, `center`, `end`

`RawPopoverSide`: `below`, `above`, `start`, `end`

Used with it: [`ComicLink`](link.md).

## Preview a file owner

Rest the pointer on Mara Chen to preview her role. Press her name to read the same on the page.

```dart
import 'package:comic_ui/comic_ui.dart';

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
      ComicHoverCard(
        card: const Text('Design lead in Toronto.'),
        child: ComicLink(
          Text('Mara Chen'),
          onPressed: () => setState(() => showProfile = !showProfile),
        ),
      ),
      const SizedBox(height: 12),
      if (showProfile) const Text('Mara Chen · Design lead in Toronto.'),
    ],
  );
}
```
