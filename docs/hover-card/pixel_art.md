# Hover card in Pixel

A hover card previews what is behind a name while someone points at it.

**Use it** with a mouse, for a person or a page named in a text.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/pixel_art.md) for a few words about a control.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/pixel_art.md) for something people open with a press.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Preview a file owner

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
      PixelHoverCard(
        card: (_) => const PixelText('Design lead in Toronto.'),
        child: PixelLink(
          const Text('Mara Chen'),
          onPressed: () => setState(() => showProfile = !showProfile),
        ),
      ),
      const PixelGapY(6),
      if (showProfile) const PixelText('Mara Chen · Design lead in Toronto.'),
    ],
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: PreviewOwner()),
  ),
);
```

## Parameters

- `child`: The widget that the card is about.
- `card`: Builds the content of the card.
- `width`: The width of the card, in art pixels.

API: [PixelHoverCard](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelHoverCard-class.html)

## Shared behaviour

- **Keyboard and focus.** The card opens as the keyboard reaches the name, and the focus stays on the name. Escape closes it.
- **Screen readers.** A finger has no hover, and some design systems leave the card out for a screen reader. Put nothing in it that isn’t also on the page the name opens.
- **Direction and type.** The card takes the side with room and stays inside the screen.
