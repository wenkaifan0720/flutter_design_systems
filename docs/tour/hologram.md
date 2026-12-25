# Tour in Hologram

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/hologram.md) for a hint that is always there.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/hologram.md) for a note about one thing.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Take a quick tour

Focus moves into the card: Tab reaches Back, Next and Skip, and Escape ends the tour.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class TakeTour extends StatefulWidget {
  const TakeTour({super.key});

  @override
  State<TakeTour> createState() => _TakeTourState();
}

class _TakeTourState extends State<TakeTour> {
  final _search = GlobalKey();
  final _newTask = GlobalKey();
  int? _step;

  @override
  Widget build(BuildContext context) => HologramTour(
    steps: [
      HologramTourStep(
        target: _search,
        title: const Text('Search'),
        body: const Text('Find any task by the words in it.'),
      ),
      HologramTourStep(
        target: _newTask,
        title: const Text('New task'),
        body: const Text(
          'Add a task to today; it lands at the top of the list.',
        ),
      ),
      const HologramTourStep(
        title: Text('All set'),
        body: Text('Take the tour again from Help at any time.'),
      ),
    ],
    step: _step,
    onStepChanged: (step) => setState(() => _step = step),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 24,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            HologramButton(
              key: _search,
              onPressed: () {},
              child: const Text('Search'),
            ),
            HologramButton(
              key: _newTask,
              onPressed: () {},
              child: const Text('New task'),
            ),
          ],
        ),
        HologramButton.primary(
          onPressed: () => setState(() => _step = 0),
          child: const Text('Take a quick tour'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: TakeTour()),
  ),
);
```

## Parameters

- `steps`: The steps: `HologramTourStep`s, each with a target's key, a title and words; no target centres the card.
- `step`: The step shown; null when the tour is not on.
- `onStepChanged`: Called with the step to show, or null to end the tour.
- `child`: The page the tour walks.
- `onFinish`: Called when the last step's Done is pressed.
- `style`: Overrides, over `HologramThemeData.tourStyle`.

API: [HologramTour](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramTour-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus moves into the card, on Next; Tab stays inside the card until the tour ends, then focus returns to where it was. Escape skips the tour.
- **Screen readers.** Each step is announced with its title and its place, such as "Search, Step 1 of 3"; the screen behind the card is hidden until the tour ends.
- **Direction and type.** In right-to-left text the card mirrors its place beside the target. At 200% text the card grows and stays inside the screen, flipping to the other side of a target when there is no room.
