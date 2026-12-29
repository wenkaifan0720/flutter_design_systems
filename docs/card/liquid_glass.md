# Card in Liquid Glass

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/liquid_glass.md) for many items of the same kind.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/liquid_glass.md) for settings and other rows that belong together.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/liquid_glass.md) for a single figure.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Pin a note

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
      child: GlassCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              pinned ? 'Route note · pinned' : 'Route note',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            const Text('Meet at the west entrance.'),
            const SizedBox(height: 12),
            GlassButton(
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
  const GlassApp(
    home: Center(child: PinNote()),
  ),
);
```

## Parameters

- `child`: What it holds.
- `onPressed`: Called after a tap, Enter or Space; the card is a button when it is set, and only a surface when it is null.
- `enabled`: Whether it can be used: its content at half its strength when not, and it takes no press.
- `padding`: The room between its edge and `child`.
- `shape`: Its outline: corners of 26 points when null, or of 12 with a desktop's sizes.
- `shadow`: Whether the soft shadow lies under it. Without it the card looks as a `GlassListSection`'s does, to stand among them.
- `semanticLabel`: What a screen reader says for a card that presses, in place of its words.

API: [GlassCard](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassCard-class.html)

## Shared behaviour

- **Keyboard and focus.** A card that is a button is one Tab stop. In any other card only the controls in it are.
- **Screen readers.** A card that is a button is read as one, with all its words. Keep other controls out of it, or they are hard to find.
- **Direction and type.** The content follows the reading direction, and the card grows with larger text.
