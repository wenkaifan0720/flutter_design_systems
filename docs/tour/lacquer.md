# Tour in Art Deco

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/lacquer.md) for a hint that is always there.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/lacquer.md) for a note about one thing.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Take a quick tour

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
  Widget build(BuildContext context) => LacquerTour(
    steps: [
      LacquerTourStep(
        target: _search,
        title: 'Search',
        description: const Text('Find any task by its words.'),
      ),
      LacquerTourStep(
        target: _add,
        title: 'New task',
        description: const Text('Add a task to the list.'),
      ),
      const LacquerTourStep(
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
        LacquerButton(
          key: _search,
          onPressed: () {},
          child: const Text('Search'),
        ),
        LacquerButton(
          key: _add,
          onPressed: () {},
          child: const Text('New task'),
        ),
        LacquerButton.primary(
          onPressed: () => setState(() => _step = 0),
          child: const Text('Take the tour'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const LacquerApp(
    home: Center(child: TakeTour()),
  ),
);
```

## Parameters

- `steps`: The steps, in order.
- `step`: The current step; null shows no tour.
- `onStepChanged`: Called with the index of the next step, and with null when the tour ends.
- `onFinish`: Called when the user finishes the last step.
- `onSkip`: Called when the user skips the rest, also with Escape.
- `width`: The largest width of a step.

API: [LacquerTour](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerTour-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus moves into the card, on Next; Tab stays inside the card until the tour ends, then focus returns to where it was. Escape skips the tour.
- **Screen readers.** Each step is announced with its title and its place, such as "Search, Step 1 of 3"; the screen behind the card is hidden until the tour ends.
- **Direction and type.** In right-to-left text the card mirrors its place beside the target. At 200% text the card grows and stays inside the screen, flipping to the other side of a target when there is no room.
