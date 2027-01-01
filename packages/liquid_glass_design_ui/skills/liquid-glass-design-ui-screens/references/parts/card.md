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
- `EdgeInsetsGeometry? padding`: The room between its edge and `child`; 16 all round when null, and 12 with a Mac's sizes (`GlassDevice`).
- `GlassShape? shape`: Its outline; corners of 26 points when null, and of 12 with a Mac's sizes (`GlassDevice`).
- `bool shadow = true`: Whether the soft shadow lies under it.
- `String? semanticLabel`: What a screen reader says for a card that presses, in place of its words.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`GlassScope(…)`: Holds the page that the glass inside it looks through: put one around each screen's content.

- `bool? reduceTransparency`: Whether the glass on it lets through only a hint of what is behind it, for people who read it better that way.
- `GlassAccent? accent`: The accent of the parts on it given no colour of their own, and of the ring that shows where the keyboard is.
- `double? tintAmount`: How tinted the glass on it is, from -1 to 1, as Apple's Tint Amount in Settings > Appearance > Liquid Glass: -1 is its clear end, where glass lets more of the page through and frosts it less, 0 its default, and 1 its tinted end, where glass is more opaque and frosted more, so that what is on it stands out more.
- `Widget? child`: What is on it.

Has to be true: `tintAmount == null || (tintAmount >= -1 && tintAmount <= 1)`.

`GlassSelectionFrame(…)`: The frame that a mouse draws round cards to choose them, as on a Mac: a light shade of grey with a thin line round it and square corners.

- `Brightness? brightness`: Light or dark; null follows the platform.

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

## Choose several cards

Begin beside a card and draw a frame with the mouse: the cards it touches are chosen. Hold Shift to keep those chosen before. The arrow keys go from card to card, with Shift they choose all on the way. With a finger, press a card.

```dart
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ChoosePlaces extends StatefulWidget {
  const ChoosePlaces({super.key});

  @override
  State<ChoosePlaces> createState() => _ChoosePlacesState();
}

class _ChoosePlacesState extends State<ChoosePlaces> {
  static const places = [
    'Harbour',
    'Market',
    'Old town',
    'Lighthouse',
    'Museum',
    'Station',
  ];
  Set<String> chosen = {'Market'};

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 560),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RawListSelection<String>(
          values: places,
          selected: chosen,
          multiple: true,
          grid: true,
          frameBuilder: (context) => const GlassSelectionFrame(),
          labelOf: (place) => place,
          onChanged: (now) => setState(() => chosen = now),
          child: GridView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(24),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 180,
              mainAxisExtent: 84,
              mainAxisSpacing: 24,
              crossAxisSpacing: 24,
            ),
            children: [
              for (final place in places)
                RawListSelectionItem<String>(
                  value: place,
                  // A screen reader hears which are chosen.
                  builder: (context, card) => MergeSemantics(
                    child: Semantics(
                      selected: card.selected,
                      child: GlassCard(
                        focusNode: card.focusNode,
                        onPressed: card.press,
                        child: Row(
                          children: [
                            Expanded(child: Text(place)),
                            if (card.selected)
                              Icon(
                                CupertinoIcons.check_mark_circled_solid,
                                size: 20,
                                color: GlassScope.accentOf(context),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Text(chosen.isEmpty ? 'No place chosen' : 'Chosen: ${chosen.length}'),
      ],
    ),
  );
}
```
