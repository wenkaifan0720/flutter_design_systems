# Tour: `FrostedTour`

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [`FrostedTooltip`](tooltip.md) for a hint that is always there.
- [`FrostedPopover`](popover.md) for a note about one thing.

## How it is made

`FrostedTour(…)`

- `required List<FrostedTourStep> steps`: The steps.
- `required int? step`: The index of the current step; null for no tour.
- `required ValueChanged<int?> onStepChanged`: Called with the index of the next step, or null at the end.
- `required Widget child`: The page.
- `VoidCallback? onFinish`: Called when the last step is finished.
- `VoidCallback? onSkip`: Called when the tour is ended early by Skip or Escape.

## Its pieces

`FrostedTourStep(…)`: A step of a `FrostedTour`.

- `GlobalKey<State<StatefulWidget>>? target`: The key of the widget that the step explains; null for none.
- `required String title`: The title, which a screen reader reads with the number of the step.
- `required String body`: The text.
- `Widget? media`: The picture above the title; null for none.
- `RawPopoverSide side = RawPopoverSide.below`: The side of the target on which the card is, or the other where there is more space.
- `bool targetInteractive = false`: Whether the target can be pressed during the step.

Used with it: [`FrostedButton`](button.md).

## Take a quick tour

Start the tour. It points at Search, then at New task, and ends with a card of its own. Back goes a step back, and Skip, Escape or Done ends the tour.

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
