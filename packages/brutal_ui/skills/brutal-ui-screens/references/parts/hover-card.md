# Hover card: `BrutalHoverCard`

A hover card previews what is behind a name while someone points at it.

**Use it** with a mouse, for a person or a page named in a text.

**Use instead:**

- [`BrutalTooltip`](tooltip.md) for a few words about a control.
- [`BrutalPopover`](popover.md) for something people open with a press.

## How it is made

`BrutalHoverCard(…)`

- `required Widget child`: What the box is about.
- `required WidgetBuilder content`: Builds the content.
- `double width = 300`: The greatest width.
- `MenuController? controller`: Opens and closes the box from outside, as with a tap on a phone; null uses one of its own.

Used with it: [`BrutalLink`](link.md).

## Preview a file owner

Rest the pointer on Mara Chen to preview her role. Press her name to read the same on the page.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
      BrutalHoverCard(
        content: (_) => const Text('Design lead in Toronto.'),
        child: BrutalLink(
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
