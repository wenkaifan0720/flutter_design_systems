# Card in Frosted Glass

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/frosted.md) for many items of the same kind.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/frosted.md) for settings and other rows that belong together.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/frosted.md) for a single figure.

Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`. Setup, styles and palettes: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md).

## Pin a note

Change a page that has glass on it at once, or slide it. Under a fade of your own (`FadeTransition`, `AnimatedSwitcher`, `Opacity`) the glass is a grey plate until the fade ends.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
      child: FrostedCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Route note'),
            const SizedBox(height: 12),
            const Text('Meet at the west entrance.'),
            const SizedBox(height: 12),
            FrostedButton(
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
  const FrostedApp(
    home: Center(child: PinNote()),
  ),
);
```

## Parameters

- `child`: Supplies the contents of the component.
- `padding`: Sets the space inside the component.
- `onPressed`: Runs when the reader activates the component.
- `semanticLabel`: The label exposed to a screen reader.

API: [FrostedCard](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedCard-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the action inside the card and activate it with Enter or Space.
- **Screen readers.** Read the note, then the action. After pinning, its name changes to Unpin.
- **Direction and type.** The note and its action stay together when the leading edge changes in RTL. Try a narrow page at 200% text to see the note wrap.
