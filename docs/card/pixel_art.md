# Card in Pixel

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/pixel_art.md) for many items of the same kind.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/pixel_art.md) for settings and other rows that belong together.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/pixel_art.md) for a single figure.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Pin a note

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class PinNote extends StatefulWidget {
  const PinNote({super.key});

  @override
  State<PinNote> createState() => _PinNoteState();
}

class _PinNoteState extends State<PinNote> {
  bool pinned = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: PixelCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Route note'),
            const PixelGapY(6),
            const Text('Meet at the west entrance.'),
            const PixelGapY(6),
            PixelButton(
              onPressed: () => setState(() => pinned = !pinned),
              child: Text(pinned ? 'Unpin' : 'Pin'),
            ),
          ],
        ),
      ),
    ),
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: PinNote()),
  ),
);
```

## Parameters

- `child`: What the card holds.
- `onTap`: Called when the card is pressed; a pressable card sinks onto its drop.
- `selected`: Whether it is the chosen one: its frame doubles in the fill colour.
- `padding`: The room inside, in art pixels.
- `semanticLabel`: What a screen reader says for a pressable card.
- `style`: Overrides, over PixelThemeData.cardStyle.

API: [PixelCard](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelCard-class.html)

## Shared behaviour

- **Keyboard and focus.** A card that is a button is one Tab stop. In any other card only the controls in it are.
- **Screen readers.** A card that is a button is read as one, with all its words. Keep other controls out of it, or they are hard to find.
- **Direction and type.** The content follows the reading direction, and the card grows with larger text.
