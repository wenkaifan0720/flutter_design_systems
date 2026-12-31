# Hover card: `LacquerHoverCard`

A hover card previews what is behind a name while someone points at it.

**Use it** with a mouse, for a person or a page named in a text.

**Use instead:**

- [`LacquerTooltip`](tooltip.md) for a few words about a control.
- [`LacquerPopover`](popover.md) for something people open with a press.

## How it is made

`LacquerHoverCard(…)`

- `required Widget child`: The widget that the card is about.
- `required WidgetBuilder content`: Builds the content.
- `double width = 280`: Its width.
- `String? semanticLabel`: The name for a screen reader.

Used with it: [`LacquerLink`](link.md).

## Preview a file owner

Rest the pointer on Mara Chen to preview her role. Press her name to read the same on the page.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
      LacquerHoverCard(
        content: (_) => const Text('Design lead in Toronto.'),
        child: LacquerLink(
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
