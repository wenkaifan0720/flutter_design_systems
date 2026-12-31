# Hover card: `HologramHoverCard`

A hover card previews what is behind a name while someone points at it.

**Use it** with a mouse, for a person or a page named in a text.

**Use instead:**

- [`HologramTooltip`](tooltip.md) for a few words about a control.
- [`HologramPopover`](popover.md) for something people open with a press.

## How it is made

`HologramHoverCard(…)`

- `required WidgetBuilder card`: Builds what is in the panel.
- `required Widget child`: The widget it is about.
- `double width = 280`: Its greatest width.

Used with it: [`HologramLink`](link.md).

## Preview a file owner

Rest the pointer on Mara Chen to preview her role. Press her name to read the same on the page.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
      HologramHoverCard(
        card: (_) => const Text('Design lead in Toronto.'),
        child: HologramLink(
          const Text('Mara Chen'),
          onPressed: () => setState(() => showProfile = !showProfile),
        ),
      ),
      const SizedBox(height: 12),
      if (showProfile) const Text('Mara Chen · Design lead in Toronto.'),
    ],
  );
}
```
