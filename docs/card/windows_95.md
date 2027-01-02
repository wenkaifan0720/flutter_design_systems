# Card in Windows 95

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/windows_95.md) for many items of the same kind.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/windows_95.md) for settings and other rows that belong together.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/windows_95.md) for a single figure.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Pin a note

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
      child: Win95Card(
        title: const Text('Route note'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Meet at the west entrance.'),
            const SizedBox(height: 12),
            Win95Button(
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
  const Win95App(
    home: Center(child: PinNote()),
  ),
);
```

## Parameters

- `title`: The title, usually a `Text`.
- `icon`: A picture before the title, 16 pixels large.
- `trailing`: A short text at the end of the title bar, such as a time.
- `child`: The content.

API: [Win95Card](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95Card-class.html)

## Shared behaviour

- **Keyboard and focus.** A card that is a button is one Tab stop. In any other card only the controls in it are.
- **Screen readers.** A card that is a button is read as one, with all its words. Keep other controls out of it, or they are hard to find.
- **Direction and type.** The content follows the reading direction, and the card grows with larger text.
