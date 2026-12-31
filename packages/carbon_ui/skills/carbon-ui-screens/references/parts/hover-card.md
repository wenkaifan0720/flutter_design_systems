# Hover card: `CarbonHoverCard`

A hover card previews what is behind a name while someone points at it.

**Use it** with a mouse, for a person or a page named in a text.

**Use instead:**

- [`CarbonTooltip`](tooltip.md) for a few words about a control.
- [`CarbonPopover`](popover.md) for something people open with a press.

## How it is made

`CarbonHoverCard(…)`

- `required Widget child`: What the panel is about.
- `required WidgetBuilder content`: Builds the content.
- `double? width`: Its width; null uses the style's, or as much as the content needs, up to 368.
- `String? semanticLabel`: The name for a screen reader.

Used with it: [`CarbonLink`](link.md).

## Preview a file owner

Rest the pointer on Mara Chen to preview her role. Press her name to read the same on the page.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
      CarbonHoverCard(
        content: (_) => const Text('Design lead in Toronto.'),
        child: CarbonLink(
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
