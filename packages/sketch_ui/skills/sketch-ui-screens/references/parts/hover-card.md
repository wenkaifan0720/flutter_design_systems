# Hover card: `SketchHoverCard`

A hover card previews what is behind a name while someone points at it.

**Use it** with a mouse, for a person or a page named in a text.

**Use instead:**

- [`SketchTooltip`](tooltip.md) for a few words about a control.
- [`SketchPopover`](popover.md) for something people open with a press.

## How it is made

`SketchHoverCard(…)`

- `required Widget child`: The widget that opens it.
- `required WidgetBuilder content`: Builds the content.
- `double? width`: The width; null uses the style's, or else 280.
- `String? semanticLabel`: The name for a screen reader.

Used with it: [`SketchLink`](link.md).

## Preview a file owner

Rest the pointer on Mara Chen to preview her role. Press her name to read the same on the page.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
      SketchHoverCard(
        content: (_) => const Text('Design lead in Toronto.'),
        child: SketchLink(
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
