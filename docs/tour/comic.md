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

- `steps`: The steps in order, each a ComicTourStep: the key of the part it points at (none: a card in the middle of the screen, as the last word here), its title and its words, and a picture over the title if it has one.
- `step, onStepChanged`: The step shown, held by the page: null for no tour. Next, Back, Skip and Escape call onStepChanged with the step to show, null when the tour ends.
- `onFinish, onSkip`: Called when Done ends the tour on its last step, and when Skip or Escape ends it early.
- `ComicTourStep.side`: The side of the part the card stands on: below by default. It flips to the other side when that one lacks room.
- `ComicTourStep.targetInteractive`: Whether the part takes taps through the spotlight: off here, so a tap on the dim does nothing.
- `(look)`: The popover's raised panel, inked and dropped on its shadow, beside the part, the part lifted out of the screen in a spotlight inked round as a panel is: the step's place in the meta type, its title lettered, its words, and Skip as a text button, Back as a button and Next or Done as the filled button, which takes the first focus.

API: [ComicTour](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicTour-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus moves into the card, on Next; Tab stays inside the card until the tour ends, then focus returns to where it was. Escape skips the tour.
- **Screen readers.** Each step is announced with its title and its place, such as "Search, Step 1 of 3"; the screen behind the card is hidden until the tour ends.
- **Direction and type.** In right-to-left text the card mirrors its place beside the target. At 200% text the card grows and stays inside the screen, flipping to the other side of a target when there is no room.
