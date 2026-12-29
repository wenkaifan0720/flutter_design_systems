# Card in Retro Desktop

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/retro_desktop.md) for many items of the same kind.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/retro_desktop.md) for settings and other rows that belong together.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/retro_desktop.md) for a single figure.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Pin a note

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
      child: RetroDesktopCard(
        title: Text('Route note'),
        children: [
          const Text('Meet at the west entrance.'),
          RetroDesktopButton(
            Text(pinned ? 'Unpin' : 'Pin'),
            onPressed: () => setState(() => pinned = !pinned),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: PinNote()),
  ),
);
```

## Parameters

- `style`: Overrides the component’s themed appearance for this instance.
- `title`: The heading displayed above the content.
- `child`: The widget displayed inside this part.
- `children`: The child widgets in reading order.

API: [RetroDesktopCard](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopCard-class.html)

## Shared behaviour

- **Keyboard and focus.** A card that is a button is one Tab stop. In any other card only the controls in it are.
- **Screen readers.** A card that is a button is read as one, with all its words. Keep other controls out of it, or they are hard to find.
- **Direction and type.** The content follows the reading direction, and the card grows with larger text.
