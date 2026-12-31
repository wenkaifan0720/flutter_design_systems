# Hover card: `PixelHoverCard`

A hover card previews what is behind a name while someone points at it.

**Use it** with a mouse, for a person or a page named in a text.

**Use instead:**

- [`PixelTooltip`](tooltip.md) for a few words about a control.
- [`PixelPopover`](popover.md) for something people open with a press.

## How it is made

`PixelHoverCard(…)`

- `required WidgetBuilder card`: Builds the content of the card.
- `required Widget child`: The widget that the card is about.
- `int width = 140`: The width of the card, in art pixels.

Used with it: [`PixelGapY`](page.md), [`PixelLink`](link.md), [`PixelText`](drawn-in-pixels.md).

## Preview a file owner

Rest the pointer on Mara Chen to preview her role. Press her name to read the same on the page.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
      PixelHoverCard(
        card: (_) => const PixelText('Design lead in Toronto.'),
        child: PixelLink(
          const Text('Mara Chen'),
          onPressed: () => setState(() => showProfile = !showProfile),
        ),
      ),
      const PixelGapY(6),
      if (showProfile) const PixelText('Mara Chen · Design lead in Toronto.'),
    ],
  );
}
```
