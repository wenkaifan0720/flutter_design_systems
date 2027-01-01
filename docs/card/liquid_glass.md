# Card in Liquid Glass

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/liquid_glass.md) for many items of the same kind.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/liquid_glass.md) for settings and other rows that belong together.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/liquid_glass.md) for a single figure.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Pin a note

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

void main() => runApp(
  const GlassApp(
    home: Center(child: PinNote()),
  ),
);
```

## Choose several cards

`RawListSelection`, which comes with the package, finds the cards and scrolls the page near its edges. `GlassSelectionFrame` is the frame as a Mac draws it.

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

void main() => runApp(
  const GlassApp(
    home: Center(child: ChoosePlaces()),
  ),
);
```

## Parameters

- `child`: What it holds.
- `onPressed`: Called after a tap, Enter or Space; the card is a button when it is set, and only a surface when it is null.
- `enabled`: Whether it can be used: its content at half its strength when not, and it takes no press.
- `padding`: The room between its edge and `child`; 16 all round when null, and 12 with a Mac's sizes (`GlassDevice`).
- `shape`: Its outline; corners of 26 points when null, and of 12 with a Mac's sizes (`GlassDevice`).
- `shadow`: Whether the soft shadow lies under it.
- `semanticLabel`: What a screen reader says for a card that presses, in place of its words.
- `focusNode`: The focus node; null creates one.

API: [GlassCard](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassCard-class.html)

## Parameters of GlassSelectionFrame

- `brightness`: Light or dark; null follows the platform.

API: [GlassSelectionFrame](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassSelectionFrame-class.html)

## Shared behaviour

- **Keyboard and focus.** A card that is a button is one Tab stop. In any other card only the controls in it are.
- **Screen readers.** A card that is a button is read as one, with all its words. Keep other controls out of it, or they are hard to find.
- **Direction and type.** The content follows the reading direction, and the card grows with larger text.
