# Hover card: `FrostedHoverCard`

A hover card previews what is behind a name while someone points at it.

**Use it** with a mouse, for a person or a page named in a text.

**Use instead:**

- [`FrostedTooltip`](tooltip.md) for a few words about a control.
- [`FrostedPopover`](popover.md) for something people open with a press.

## How it is made

`FrostedHoverCard(…)`

- `required Widget child`: The link that anchors the preview.
- `required Widget content`: The short profile shown on pointer hover.
- `double width = 300`: Maximum width of the card.
- `RawPopoverPlacement placement`: Which side of `child` the card prefers, and how far off.
- `String? semanticLabel`: What a screen reader calls the card.

Used with it: [`FrostedLink`](link.md).

## Preview a file owner

Rest the pointer on Mara Chen to preview her role. Activate her name to read the same detail in the page.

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
