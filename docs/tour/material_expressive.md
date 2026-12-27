# Tour in Material 3 Expressive

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/material_expressive.md) for a hint that is always there.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/material_expressive.md) for a note about one thing.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Take a quick tour

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class TakeTour extends StatefulWidget {
  const TakeTour({super.key});

  @override
  State<TakeTour> createState() => _TakeTourState();
}

class _TakeTourState extends State<TakeTour> {
  final _search = GlobalKey();
  final _add = GlobalKey();
  int? _step;

  @override
  Widget build(BuildContext context) => ExpressiveTour(
    steps: [
      ExpressiveTourStep(
        target: _search,
        title: 'Search',
        description: const Text('Find any task by its words.'),
      ),
      ExpressiveTourStep(
        target: _add,
        title: 'New task',
        description: const Text('Add a task to the list.'),
      ),
      const ExpressiveTourStep(
        title: 'All set',
        description: Text('Take the tour again from Help.'),
      ),
    ],
    step: _step,
    onStepChanged: (step) => setState(() => _step = step),
    child: Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ExpressiveOutlinedButton(
          key: _search,
          onPressed: () {},
          child: const Text('Search'),
        ),
        ExpressiveOutlinedButton(
          key: _add,
          onPressed: () {},
          child: const Text('New task'),
        ),
        ExpressiveFilledButton(
          onPressed: () => setState(() => _step = 0),
          child: const Text('Take the tour'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: TakeTour()),
  ),
);
```

## Parameters

- `steps`: The steps, `ExpressiveTourStep`s in order: each a `target` (a GlobalKey on the part it points at; none for a card of its own), a `title`, a `description` and a `side`.
- `step`: The step showing, or null while the tour is off.
- `onStepChanged`: Called with the next step, or null when the tour ends.
- `onFinish, onSkip`: Called when Done finishes the tour, or Skip or Escape ends it.
- `width`: The card's greatest width.
- `card`: Material 3's popover surface, Next a filled button and Back and Skip text buttons.

API: [ExpressiveTour](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveTour-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus moves into the card, on Next; Tab stays inside the card until the tour ends, then focus returns to where it was. Escape skips the tour.
- **Screen readers.** Each step is announced with its title and its place, such as "Search, Step 1 of 3"; the screen behind the card is hidden until the tour ends.
- **Direction and type.** In right-to-left text the card mirrors its place beside the target. At 200% text the card grows and stays inside the screen, flipping to the other side of a target when there is no room.
