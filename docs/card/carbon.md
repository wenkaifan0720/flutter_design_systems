# Card in IBM Carbon

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/carbon.md) for many items of the same kind.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/carbon.md) for settings and other rows that belong together.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/carbon.md) for a single figure.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Pin a note

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
      child: CarbonCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Route note'),
            const SizedBox(height: 12),
            const Text('Meet at the west entrance.'),
            const SizedBox(height: 12),
            CarbonButton(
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
  const CarbonApp(
    home: Center(child: PinNote()),
  ),
);
```

## Parameters

- `child`: What it holds.
- `padding`: The padding inside its line; `RawStyle.padding`, else 16 on each side, when null.
- `onTap`: Called on a press; it is a key when given.
- `featured`: Whether it is the one to look at first.
- `semanticLabel`: Its name for a screen reader, when it is a key.
- `style`: Overrides, over `CarbonThemeData.cardStyle`: its background (`RawStyle.backgroundColor`) and its overlay under a pointer or a press (`RawStyle.overlayColor`), its line (`RawStyle.side`, else `RawStyle.sideColor`), its outline (`RawStyle.shape`, `RawStyle.borderRadius`, or `RawStyle.corners`, each corner's step: the two top corners rounder than the foot, say), `RawStyle.shadows`, the text and icons in it, the padding inside its line, its size, its cursor, the spring its overlay runs on and the layers under and over it.

API: [CarbonCard](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonCard-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the action inside the card and activate it with Enter or Space.
- **Screen readers.** Read the note, then the action. After pinning, its name changes to Unpin.
- **Direction and type.** The note and its action stay together when the leading edge changes in RTL. Try a narrow page at 200% text to see the note wrap.
