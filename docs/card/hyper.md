# Card in HyperOS

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/hyper.md) for many items of the same kind.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/hyper.md) for settings and other rows that belong together.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/hyper.md) for a single figure.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Pin a note

On a plain page a card is white and solid. On a `HyperScene` it is clear glass whose edge bends the picture behind it. A card with `onTap` sinks under a finger and tilts towards it.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

// A picture of the app's own: here the colours of an evening sky.
const evening = HyperBackdrop(
  shade: Color(0xFF3C4A80),
  picture: DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF2B4380), Color(0xFF8A6A9E), Color(0xFFE3A07E)],
      ),
    ),
  ),
);

class PinNote extends StatefulWidget {
  const PinNote({super.key});
  @override
  State<PinNote> createState() => _PinNoteState();
}

class _PinNoteState extends State<PinNote> {
  bool pinned = false;
  int opened = 0;

  @override
  Widget build(BuildContext context) => HyperScene(
    backdrop: evening,
    child: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              HyperCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Route note'),
                    const SizedBox(height: 8),
                    const Text('Meet at the west entrance.'),
                    const SizedBox(height: 12),
                    HyperButton(
                      onPressed: () => setState(() => pinned = !pinned),
                      child: Text(pinned ? 'Unpin' : 'Pin'),
                    ),
                  ],
                ),
              ),
              // It sinks under a finger, and tilts towards it.
              HyperCard(
                onTap: () => setState(() => opened++),
                child: Text('Map · opened $opened times'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

void main() => runApp(
  const HyperApp(
    home: Center(child: PinNote()),
  ),
);
```

## Parameters

- `child`: The content of the card.
- `onTap`: Called when the card is tapped. Without it the card is not a button.
- `style`: The feel for this card: `const HyperFeel(give: HyperGive.sink).asStyle()` lets it sink without tilting. `corners` is how round it is, `press` how dark it gets under a finger, and `glass` changes it over a picture.

API: [HyperCard](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperCard-class.html)

## Shared behaviour

- **Keyboard and focus.** A card that is a button is one Tab stop. In any other card only the controls in it are.
- **Screen readers.** A card that is a button is read as one, with all its words. Keep other controls out of it, or they are hard to find.
- **Direction and type.** The content follows the reading direction, and the card grows with larger text.
