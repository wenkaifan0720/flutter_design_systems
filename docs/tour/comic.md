# Tour in Comic

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/comic.md) for a hint that is always there.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/comic.md) for a note about one thing.

Package: [`comic_ui`](https://pub.dev/packages/comic_ui), added with `flutter pub add comic_ui`. Setup, styles and palettes: [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic.md).

## Take a quick tour

```dart
import 'package:comic_ui/comic_ui.dart';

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
  Widget build(BuildContext context) => ComicTour(
    steps: [
      ComicTourStep(
        target: _search,
        title: 'Search',
        body: 'Find any task by the words in it.',
      ),
      ComicTourStep(
        target: _newTask,
        title: 'New task',
        body: 'Add a task to today; it lands at the top of the list.',
      ),
      const ComicTourStep(
        title: 'All set',
        body: 'Take the tour again from Help at any time.',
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
            ComicButton(key: _search, onPressed: () {}, child: Text('Search')),
            ComicButton(
              key: _newTask,
              onPressed: () {},
              child: Text('New task'),
            ),
          ],
        ),
        ComicButton.filled(
          onPressed: () => setState(() => _step = 0),
          child: Text('Take a quick tour'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const ComicApp(
    home: Center(child: TakeTour()),
  ),
);
```

## Parameters

- `steps`: The steps, in order.
- `step`: The index of the current step; null when the tour isn't running.
- `onStepChanged`: Called with the index of the next step, and with null when the tour ends.
- `onFinish`: Called when the user finishes the last step.
- `onSkip`: Called when the user skips the rest.
- `ComicTourStep.side`: The side of the target the card stands on, where it has room.
- `ComicTourStep.targetInteractive`: Whether the target can be used during the step.

API: [ComicTour](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicTour-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus moves into the card, on Next; Tab stays inside the card until the tour ends, then focus returns to where it was. Escape skips the tour.
- **Screen readers.** Each step is announced with its title and its place, such as "Search, Step 1 of 3"; the screen behind the card is hidden until the tour ends.
- **Direction and type.** In right-to-left text the card mirrors its place beside the target. At 200% text the card grows and stays inside the screen, flipping to the other side of a target when there is no room.
