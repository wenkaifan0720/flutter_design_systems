# Tour in Hologram

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/hologram.md) for a hint that is always there.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/hologram.md) for a note about one thing.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Take a quick tour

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

- `steps`: The steps.
- `step`: The index of the step to show; null for none.
- `onStepChanged`: Called with the step to show next, or null when the tour ends.
- `child`: The page.
- `onFinish`: Called when the button of the last step is pressed.
- `style`: Its style, over `HologramThemeData.tourStyle`.

API: [HologramTour](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramTour-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the card, to Next, and Tab stays inside. Escape ends the tour, and the focus goes back to where it was.
- **Screen readers.** Each step is read with its title and its place, such as "Search, Step 1 of 3". What is behind the card isn’t read until the tour ends.
- **Direction and type.** The card takes the side of its target that has room, and grows with larger text.
