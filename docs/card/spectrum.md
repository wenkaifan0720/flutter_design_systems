# Card in Adobe Spectrum

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/spectrum.md) for many items of the same kind.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/spectrum.md) for settings and other rows that belong together.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/spectrum.md) for a single figure.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Pin a note

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
      child: SpectrumCard(
        title: const Text('Route note'),
        description: const Text('Meet at the west entrance.'),
        footer: SpectrumButton(
          variant: SpectrumButtonVariant.secondary,
          onPressed: () => setState(() => pinned = !pinned),
          child: Text(pinned ? 'Unpin' : 'Pin'),
        ),
      ),
    ),
  );
}

void main() => runApp(
  const SpectrumApp(
    home: Center(child: PinNote()),
  ),
);
```

## Parameters

- `title`: The heading of the card.
- `description`: A line under the heading.
- `footer`: Buttons or small facts at its foot.
- `preview`: A picture along the top.
- `child`: Other content.
- `onPressed`: Called when the card is pressed. Without it the card is not a button.
- `isSelected`: Whether it is chosen. A chosen card has a black edge.
- `variant`: White, a shade darker, only an edge, or no box at all.

API: [SpectrumCard](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumCard-class.html)

## Shared behaviour

- **Keyboard and focus.** A card that is a button is one Tab stop. In any other card only the controls in it are.
- **Screen readers.** A card that is a button is read as one, with all its words. Keep other controls out of it, or they are hard to find.
- **Direction and type.** The content follows the reading direction, and the card grows with larger text.
