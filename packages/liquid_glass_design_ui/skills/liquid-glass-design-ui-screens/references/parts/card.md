# Card: `GlassCard`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`GlassListRow`](list-row.md) for many items of the same kind.
- [`GlassListSection`](grouped-list.md) for settings and other rows that belong together.
- [`GlassStat`](stat-tile.md) for a single figure.

## How it is made

`GlassCard(…)`

- `required Widget child`: What it holds.
- `VoidCallback? onPressed`: Called after a tap, Enter or Space; the card is a button when it is set, and only a surface when it is null.
- `bool enabled = true`: Whether it can be used: its content at half its strength when not, and it takes no press.
- `EdgeInsetsGeometry? padding`: The room between its edge and `child`; 16 all round when null, and 12 with a Mac's sizes (`GlassSizes`).
- `GlassShape? shape`: Its outline; corners of 26 points when null, and of 12 with a Mac's sizes (`GlassSizes`).
- `bool shadow = true`: Whether the soft shadow lies under it.
- `String? semanticLabel`: What a screen reader says for a card that presses, in place of its words.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`GlassShape.capsule()`: The outline of a `Glass`.

`GlassShape.rounded(…)`: A rectangle with corners of `radius` that ease into its sides. Also takes `double radius`, `double? bottom`.

`GlassShape.concentric(…)`: Corners that follow those of what holds the part, as a button in the corner of a card has them: each is as round as the container's there less the distance to the container's sides, the larger of the two. Also takes `double? minimum`, `bool uniform = false`.

Used with it: [`GlassButton`](button.md).

## Pin a note

Pin the route note. Its action changes to Unpin so you can remove the pin again.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
      child: GlassCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              pinned ? 'Route note · pinned' : 'Route note',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            const Text('Meet at the west entrance.'),
            const SizedBox(height: 12),
            GlassButton(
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
