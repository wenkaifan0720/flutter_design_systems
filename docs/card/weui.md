# Card in WeUI

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/weui.md) for many items of the same kind.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/weui.md) for settings and other rows that belong together.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/weui.md) for a single figure.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Pin a note

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
      child: WeCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Route note'),
            const SizedBox(height: 8),
            const Text('Meet at the west entrance.'),
            const SizedBox(height: 12),
            WeButton(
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
  const WeApp(
    home: Center(child: PinNote()),
  ),
);
```

## Parameters

- `child`: What stands on it.
- `onTap`: Called on a press on the card; null for one that is not pressed.
- `semanticLabel`: What a screen reader says in place of what is on it.
- `inset`: Whether it is a block with round corners rather than white from edge to edge; when null, by the window's width.

API: [WeCard](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeCard-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the action inside the card and activate it with Enter or Space.
- **Screen readers.** Read the note, then the action. After pinning, its name changes to Unpin.
- **Direction and type.** The note and its action stay together when the leading edge changes in RTL. Try a narrow page at 200% text to see the note wrap.
