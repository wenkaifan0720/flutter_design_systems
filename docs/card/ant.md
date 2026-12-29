# Card in Ant Design

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/ant.md) for many items of the same kind.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/ant.md) for settings and other rows that belong together.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/ant.md) for a single figure.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Pin a note

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
      child: AntCard(
        title: const Text('Route note'),
        extra: AntLink(
          onPressed: () => setState(() => pinned = !pinned),
          child: Text(pinned ? 'Unpin' : 'Pin'),
        ),
        child: const Text('Meet at the west entrance.'),
      ),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: PinNote()),
  ),
);
```

## Parameters

- `title`: Its name.
- `extra`: What stands at the end of the title's line.
- `cover`: A picture over its whole width.
- `actions`: What can be done with it, across its foot.
- `child`: What belongs to it.
- `size`: How much room it leaves: `AntSize.small` for one among many.
- `bordered`: Whether a line is round it; a faint shadow otherwise, for one on a grey page.
- `onPressed`: Called on a press; null for a card that is not pressed.

API: [AntCard](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntCard-class.html)

## Shared behaviour

- **Keyboard and focus.** A card that is a button is one Tab stop. In any other card only the controls in it are.
- **Screen readers.** A card that is a button is read as one, with all its words. Keep other controls out of it, or they are hard to find.
- **Direction and type.** The content follows the reading direction, and the card grows with larger text.
