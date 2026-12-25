# Card in Keycap

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/keycap.md) for many items of the same kind.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/keycap.md) for settings and other rows that belong together.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/keycap.md) for a single figure.

Package: [`keycap_ui`](https://pub.dev/packages/keycap_ui), added with `flutter pub add keycap_ui`. Setup, styles and palettes: [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/keycap.md).

## Pin a note

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
      child: KeycapCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Route note'),
            const SizedBox(height: 12),
            const Text('Meet at the west entrance.'),
            const SizedBox(height: 12),
            KeycapButton(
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
  const KeycapApp(
    home: Center(child: PinNote()),
  ),
);
```

## Parameters

- `child`: What the card holds.
- `onTap`: Called when the card is pressed.
- `padding`: The padding round it; defaultPadding when null.
- `semanticLabel`: What a screen reader says for a pressable card.
- `style`: Overrides, over KeycapThemeData.wellStyle.

API: [KeycapCard](https://pub.dev/documentation/keycap_ui/latest/keycap_ui/KeycapCard-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the action inside the card and activate it with Enter or Space.
- **Screen readers.** Read the note, then the action. After pinning, its name changes to Unpin.
- **Direction and type.** The note and its action stay together when the leading edge changes in RTL. Try a narrow page at 200% text to see the note wrap.
