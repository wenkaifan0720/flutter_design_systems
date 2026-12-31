# Hover card: `MinimalHoverCard`

A hover card previews what is behind a name while someone points at it.

**Use it** with a mouse, for a person or a page named in a text.

**Use instead:**

- [`MinimalTooltip`](tooltip.md) for a few words about a control.
- [`MinimalPopover`](popover.md) for something people open with a press.

## How it is made

`MinimalHoverCard(…)`

- `required Widget child`: What the card is about: a link, a name or an avatar.
- `required Widget card`: What the card holds.
- `MinimalSide side = MinimalSide.bottom`: The side of `child` where the card opens.
- `double width = 280`: The width of the card.

## Its pieces

`MinimalSide`: `top`, `bottom`, `start`, `end`

Used with it: [`MinimalLink`](link.md).

## Preview a file owner

Rest the pointer on Mara Chen to preview her role. Press her name to read the same on the page.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
      MinimalHoverCard(
        card: const Text('Design lead in Toronto.'),
        child: MinimalLink(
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
