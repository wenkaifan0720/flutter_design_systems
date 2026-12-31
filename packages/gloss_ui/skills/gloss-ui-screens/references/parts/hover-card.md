# Hover card: `GlossHoverCard`

A hover card previews what is behind a name while someone points at it.

**Use it** with a mouse, for a person or a page named in a text.

**Use instead:**

- [`GlossTooltip`](tooltip.md) for a few words about a control.
- [`GlossPopover`](popover.md) for something people open with a press.

## How it is made

`GlossHoverCard(…)`

- `required Widget child`: The link or the widget it is a preview of.
- `required WidgetBuilder content`: What the card holds.
- `double width = 280`: Its width.
- `String? semanticLabel`: The name for a screen reader.
- `MenuController? controller`: Opens and closes it from outside, as for a tap on a phone; null creates one.

Used with it: [`GlossLink`](link.md).

## Preview a file owner

Rest the pointer on Mara Chen to preview her role. Press her name to read the same on the page.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
      GlossHoverCard(
        content: (_) => const Text('Design lead in Toronto.'),
        child: GlossLink(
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
