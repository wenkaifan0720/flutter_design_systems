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

- `child`: What a pointer rests on.
- `card`: What the card says.
- `width`: Its width, in art pixels.

API: [PixelHoverCard](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelHoverCard-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the name and press Enter to open the profile. Moving the pointer away dismisses the hover preview.
- **Screen readers.** Read the name, activate it, then read the profile below. Some looks intentionally omit the hover copy from the accessibility tree.
- **Direction and type.** The profile text follows the page direction and wraps at large type. Check the floating copy at phone width too.
