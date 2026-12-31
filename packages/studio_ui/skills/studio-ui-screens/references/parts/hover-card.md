# Hover card: `StudioHoverCard`

A hover card previews what is behind a name while someone points at it.

**Use it** with a mouse, for a person or a page named in a text.

**Use instead:**

- [`StudioTooltip`](tooltip.md) for a few words about a control.
- [`StudioPopover`](popover.md) for something people open with a press.

## How it is made

`StudioHoverCard(…)`

- `required Widget child`: The widget the pointer rests on.
- `required WidgetBuilder content`: Builds the content.
- `double width = 300`: The largest width.
- `MenuController? controller`: Opens and closes the card from outside, as on a tap; null opens it only for the pointer.

Used with it: [`StudioLink`](link.md).

## Preview a file owner

Rest the pointer on Mara Chen to preview her role. Press her name to read the same on the page.

```dart
import 'package:studio_ui/studio_ui.dart';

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
      StudioHoverCard(
        content: (_) => const Text('Design lead in Toronto.'),
        child: StudioLink(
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
