# Card in Cyberdeck

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/cyberdeck.md) for many items of the same kind.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/cyberdeck.md) for settings and other rows that belong together.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/cyberdeck.md) for a single figure.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberdeck](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Pin a note

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
      child: CyberdeckCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Route note'),
            const SizedBox(height: 12),
            const Text('Meet at the west entrance.'),
            const SizedBox(height: 12),
            CyberdeckButton(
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
  const CyberdeckApp(
    home: Center(child: PinNote()),
  ),
);
```

## Parameters

- `child`: What the card holds.
- `hero`: Whether it is the screen's lead panel.
- `onTap`: Called when the card is pressed; null for a card that is not a button.
- `semanticLabel`: What a screen reader calls the card, when it is a button.
- `style`: Overrides, over `CyberdeckThemeData.cardStyle`.

API: [CyberdeckCard](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckCard-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the action inside the card and activate it with Enter or Space.
- **Screen readers.** Read the note, then the action. After pinning, its name changes to Unpin.
- **Direction and type.** The note and its action stay together when the leading edge changes in RTL. Try a narrow page at 200% text to see the note wrap.
