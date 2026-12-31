# Hover card: `ClayHoverCard`

A hover card previews what is behind a name while someone points at it.

**Use it** with a mouse, for a person or a page named in a text.

**Use instead:**

- [`ClayTooltip`](tooltip.md) for a few words about a control.
- [`ClayPopover`](popover.md) for something people open with a press.

## How it is made

`ClayHoverCard(…)`

- `required Widget child`: The widget that opens it.
- `required WidgetBuilder content`: The content of the panel.
- `double width = 280`: The width.
- `String? semanticLabel`: The name for a screen reader.
- `MenuController? controller`: Opens and closes the card, as with a tap on a phone; null creates one.

Used with it: [`ClayLink`](link.md).

## Preview a file owner

Rest the pointer on Mara Chen to preview her role. Press her name to read the same on the page.

```dart
import 'package:clay_ui/clay_ui.dart';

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
      ClayHoverCard(
        content: (_) => const Text('Design lead in Toronto.'),
        child: ClayLink(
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
