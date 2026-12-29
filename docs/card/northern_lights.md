# Card in Northern Lights

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/northern_lights.md) for many items of the same kind.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/northern_lights.md) for settings and other rows that belong together.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/northern_lights.md) for a single figure.

Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui), added with `flutter pub add northern_lights_ui`. Setup, styles and palettes: [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights.md).

## Pin a note

A card with `running: true` has moving colours along its lower edge.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
      child: AuroraCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Route note'),
            const SizedBox(height: 8),
            const Text('Meet at the west entrance.'),
            const SizedBox(height: 12),
            AuroraButton(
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
  const AuroraApp(
    home: Center(child: PinNote()),
  ),
);
```

## Parameters

- `child`: The content of the card.
- `onTap`: Called when the card is tapped. Without it the card is not a button.
- `running`: Whether the card shows something in progress, such as a running timer.

API: [AuroraCard](https://pub.dev/documentation/northern_lights_ui/latest/northern_lights_ui/AuroraCard-class.html)

## Shared behaviour

- **Keyboard and focus.** A card that is a button is one Tab stop. In any other card only the controls in it are.
- **Screen readers.** A card that is a button is read as one, with all its words. Keep other controls out of it, or they are hard to find.
- **Direction and type.** The content follows the reading direction, and the card grows with larger text.
