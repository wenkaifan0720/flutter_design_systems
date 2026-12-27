# Tour in Backlit

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/backlit.md) for a hint that is always there.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/backlit.md) for a note about one thing.

Package: [`backlit_ui`](https://pub.dev/packages/backlit_ui), added with `flutter pub add backlit_ui`. Setup, styles and palettes: [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/backlit.md).

## Take a quick tour

The page darkens round the part the step speaks of, which glows. Next, Back, Skip and Escape move through the tour.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
  Widget build(BuildContext context) => BacklitTour(
    steps: [
      BacklitTourStep(
        target: _search,
        title: const Text('Search'),
        body: const Text('Find any task by its words.'),
      ),
      BacklitTourStep(
        target: _add,
        title: const Text('New task'),
        body: const Text('Add a task to the list.'),
      ),
      const BacklitTourStep(
        title: Text('All set'),
        body: Text('Take the tour again from Help.'),
      ),
    ],
    step: _step,
    onStepChanged: (step) => setState(() => _step = step),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 12,
          children: [
            BacklitButton(
              key: _search,
              onPressed: () {},
              child: const Text('Search'),
            ),
            BacklitButton(
              key: _add,
              onPressed: () {},
              child: const Text('New task'),
            ),
          ],
        ),
        const SizedBox(height: 44),
        BacklitButton.primary(
          onPressed: () => setState(() => _step = 0),
          child: const Text('Take the tour'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const BacklitApp(
    home: Center(child: TakeTour()),
  ),
);
```

## Parameters

- `steps`: The stops: each a `BacklitTourStep` with a target key, a title and a body; a step without a target stands in the middle.
- `step`: The step shown; null: no tour.
- `onStepChanged`: Receives the next step, or null when the tour ends.
- `child`: The page the tour runs over.
- `onFinish`: Called after the last step.
- `onSkip`: Called when the tour is skipped.

API: [BacklitTour](https://pub.dev/documentation/backlit_ui/latest/backlit_ui/BacklitTour-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus moves into the card, on Next; Tab stays inside the card until the tour ends, then focus returns to where it was. Escape skips the tour.
- **Screen readers.** Each step is announced with its title and its place, such as "Search, Step 1 of 3"; the screen behind the card is hidden until the tour ends.
- **Direction and type.** In right-to-left text the card mirrors its place beside the target. At 200% text the card grows and stays inside the screen, flipping to the other side of a target when there is no room.
