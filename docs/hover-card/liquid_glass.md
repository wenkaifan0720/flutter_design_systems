# Hover card in Liquid Glass

A hover card previews what is behind a name while someone points at it.

**Use it** with a mouse, for a person or a page named in a text.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/liquid_glass.md) for a few words about a control.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/liquid_glass.md) for something people open with a press.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Preview a file owner

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
      GlassHoverCard(
        semanticLabel: 'Mara Chen',
        content: (_) => const Padding(
          padding: EdgeInsets.all(16),
          child: Text('Design lead in Toronto.'),
        ),
        onPressed: () => setState(() => showProfile = !showProfile),
        child: const Text('Mara Chen'),
      ),
      const SizedBox(height: 12),
      if (showProfile) const Text('Mara Chen · Design lead in Toronto.'),
    ],
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: PreviewOwner()),
  ),
);
```

## Parameters

- `content`: The content of the card.
- `child`: The text of the link, in semibold.
- `onPressed`: What following the link does; nothing when null.
- `openDelay`: How long a pointer rests on the link before the card comes; then `feel`'s `GlassPopoverFeel.delay` passes before it moves.
- `closeDelay`: How long after the pointer has left the link and the card the card goes; then `feel`'s `GlassPopoverFeel.closeDelay` passes before it moves.
- `kind`: Regular or clear.
- `semanticLabel`: What a screen reader calls the card.

API: [GlassHoverCard](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassHoverCard-class.html)

## Shared behaviour

- **Keyboard and focus.** The card opens as the keyboard reaches the name, and the focus stays on the name. Escape closes it.
- **Screen readers.** A finger has no hover, and some design systems leave the card out for a screen reader. Put nothing in it that isn’t also on the page the name opens.
- **Direction and type.** The card takes the side with room and stays inside the screen.
