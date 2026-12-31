# Card in Hologram

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/hologram.md) for many items of the same kind.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/hologram.md) for settings and other rows that belong together.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/hologram.md) for a single figure.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Pin a note

```dart
import 'package:hologram_ui/hologram_ui.dart';

class PinNote extends StatefulWidget {
  const PinNote({super.key});

  @override
  State<PinNote> createState() => _PinNoteState();
}

class _PinNoteState extends State<PinNote> {
  bool pinned = false;

  @override
  Widget build(BuildContext context) {
    final type = HologramTheme.of(context).textTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: SingleChildScrollView(
        child: HologramCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Route note', style: type.title),
              const SizedBox(height: 8),
              const Text('Meet at the west entrance.'),
              const SizedBox(height: 16),
              HologramButton(
                onPressed: () => setState(() => pinned = !pinned),
                child: Text(pinned ? 'Unpin' : 'Pin'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void main() => runApp(
  const HologramApp(
    home: Center(child: PinNote()),
  ),
);
```

## Parameters

- `child`: The content.
- `onPressed`: Called on a tap; null for a card that can't be tapped.
- `padding`: The space round `child`; null uses 16.
- `tone`: The status whose colour the card has.
- `semanticLabel`: The name for a screen reader, for a card that can be tapped.
- `style`: Its style, over `HologramThemeData.cardStyle`.

API: [HologramCard](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramCard-class.html)

## Shared behaviour

- **Keyboard and focus.** A card that is a button is one Tab stop. In any other card only the controls in it are.
- **Screen readers.** A card that is a button is read as one, with all its words. Keep other controls out of it, or they are hard to find.
- **Direction and type.** The content follows the reading direction, and the card grows with larger text.
