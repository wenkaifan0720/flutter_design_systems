# Card: `FrostedCard`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`FrostedListTile`](list-row.md) for many items of the same kind.
- [`FrostedListSection`](grouped-list.md) for settings and other rows that belong together.
- [`FrostedStat`](stat-tile.md) for a single figure.

## How it is made

`FrostedCard(…)`

- `required Widget child`: The content.
- `EdgeInsetsGeometry? padding`: The padding; null uses the default.
- `VoidCallback? onPressed`: Called when it is pressed; null for a card without an action.
- `String? semanticLabel`: Its name for a screen reader.
- `FocusNode? focusNode`: The focus node; null uses its own.
- `bool autofocus = false`: Whether it gets the focus when it first appears.

`FrostedCard.rim(…)`: A card with a line in several colours at the top.

`FrostedCard.record(…)`: A card with that line and a pale `hue` from the top corner, for the top of a page. Also takes `FrostedHue? hue`.

`FrostedCard.hero(…)`: A card with that line and a pale `hue` from the top, with its content in the middle. Also takes `FrostedHue? hue`.

`FrostedCard.ghost(…)`: A very pale card for something that doesn't exist yet.

## Its pieces

`FrostedHue`: The colours of one hue, for a category or a series in a chart: a gradient of two colours (`a` and `b`), text colours that can be read on it, and pale backgrounds. The theme has them: `context.frostedTheme.hue(i)`.

Used with it: [`FrostedButton`](button.md).

## Pin a note

Pin the route note. Its action changes to Unpin so you can remove the pin again.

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
```
