# Card in Neumorphism

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/neumorphism.md) for many items of the same kind.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/neumorphism.md) for settings and other rows that belong together.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/neumorphism.md) for a single figure.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Pin a note

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
      child: NeumorphicCard(
        title: Text('Route note'),
        children: [
          const Text('Meet at the west entrance.'),
          NeumorphicButton(
            child: Text(pinned ? 'Unpin' : 'Pin'),
            onPressed: () => setState(() => pinned = !pinned),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const NeumorphicApp(
    home: Center(child: PinNote()),
  ),
);
```

## Parameters

- `title`: The title.
- `subtitle`: A second text at the end of the line, or below the title if there is no space.
- `trailing`: A widget at the end of the title's line, such as a button.
- `gap`: The space between the `children`.
- `children`: The content, from top to bottom.
- `style`: The style; it overrides `NeumorphicThemeData.cardStyle`.

API: [NeumorphicCard](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicCard-class.html)

## Shared behaviour

- **Keyboard and focus.** A card that is a button is one Tab stop. In any other card only the controls in it are.
- **Screen readers.** A card that is a button is read as one, with all its words. Keep other controls out of it, or they are hard to find.
- **Direction and type.** The content follows the reading direction, and the card grows with larger text.
