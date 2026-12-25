# Tour: `FrostedTour`

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [`FrostedTooltip`](tooltip.md) for a hint that is always there.
- [`FrostedPopover`](popover.md) for a note about one thing.

## How it is made

`FrostedTour(…)`

- `required List<FrostedTourStep> steps`: The steps in order, each a FrostedTourStep: the key of the part it points at (none: a card in the middle of the screen, as the last word here), its title and its words, and a picture over the title if it has one.
- `required int? step`: The step shown; null: no tour.
- `required ValueChanged<int?> onStepChanged`: Called with the step to show next; null when the tour ends.
- `required Widget child`: The screen the tour walks.
- `VoidCallback? onFinish`: Called when Done ends the tour on its last step.
- `VoidCallback? onSkip`: Called when Skip or Escape ends the tour early.

## Its pieces

`FrostedTourStep(…)`

- `GlobalKey<State<StatefulWidget>>? target`: The key of the part the step points at; null: no part.
- `required String title`: What the step is about: its card's title, and the name a screen reader hears with the step's place ("Search, Step 1 of 3").
- `required String body`: What the card says.
- `Widget? media`: A picture over the title; null: none.
- `RawPopoverSide side = RawPopoverSide.below`: The side of the target the card stands on; it flips to the other side when that one lacks room.
- `bool targetInteractive = false`: Whether the target takes pointers through the spotlight.

Used with it: [`FrostedButton`](button.md).

## Take a quick tour

Start the tour. It points at Search, then at New task, and ends with a card of its own. Back returns a step, Skip or Escape ends the tour, and Done finishes it.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
  Widget build(BuildContext context) => FrostedTour(
    steps: [
      FrostedTourStep(
        target: _search,
        title: 'Search',
        body: 'Find any task by the words in it.',
      ),
      FrostedTourStep(
        target: _newTask,
        title: 'New task',
        body: 'Add a task to today; it lands at the top of the list.',
      ),
      const FrostedTourStep(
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
            FrostedButton.glass(
              key: _search,
              onPressed: () {},
              child: Text('Search'),
            ),
            FrostedButton.glass(
              key: _newTask,
              onPressed: () {},
              child: Text('New task'),
            ),
          ],
        ),
        FrostedButton(
          onPressed: () => setState(() => _step = 0),
          child: Text('Take a quick tour'),
        ),
      ],
    ),
  );
}
```
