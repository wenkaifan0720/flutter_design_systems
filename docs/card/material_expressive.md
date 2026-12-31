# Card in Material 3 Expressive

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/material_expressive.md) for many items of the same kind.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/material_expressive.md) for settings and other rows that belong together.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/material_expressive.md) for a single figure.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Pin a note

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
      child: ExpressiveCard(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Route note'),
              const SizedBox(height: 12),
              const Text('Meet at the west entrance.'),
              const SizedBox(height: 12),
              ExpressiveOutlinedButton(
                child: Text(pinned ? 'Unpin' : 'Pin'),
                onPressed: () => setState(() => pinned = !pinned),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: PinNote()),
  ),
);
```

## Parameters

- `child`: The content.
- `style`: Its style, over `ExpressiveThemeData.cardTheme`.
- `variant`: The kind.
- `onPressed`: Called when pressed; null for a card that can't be pressed.
- `onLongPress`: Called on a long press.
- `padding`: The space around `child`.
- `semanticLabel`: The name for a screen reader, in place of the text in the card.
- `dragged`: Whether it is being dragged.
- `focusNode`: The focus node of a card that can be pressed; null creates one.

API: [ExpressiveCard](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveCard-class.html)

## Shared behaviour

- **Keyboard and focus.** A card that is a button is one Tab stop. In any other card only the controls in it are.
- **Screen readers.** A card that is a button is read as one, with all its words. Keep other controls out of it, or they are hard to find.
- **Direction and type.** The content follows the reading direction, and the card grows with larger text.
