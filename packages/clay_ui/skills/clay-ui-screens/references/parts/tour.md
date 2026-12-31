# Tour: `ClayTour`

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [`ClayTooltip`](tooltip.md) for a hint that is always there.
- [`ClayPopover`](popover.md) for a note about one thing.

## How it is made

`ClayTour(…)`

- `required List<ClayTourStep> steps`: The steps, in order.
- `required int? step`: The index of the step that shows; null shows no tour.
- `required ValueChanged<int?> onStepChanged`: Called with the index of the step to show, or with null when the tour ends.
- `required Widget child`: The page.
- `VoidCallback? onFinish`: Called when the tour ends with "Done" on the last step.
- `VoidCallback? onSkip`: Called when the tour ends with "Skip" or Escape.

## Its pieces

`ClayTourStep(…)`: A step of a `ClayTour`.

- `GlobalKey<State<StatefulWidget>>? target`: The key of the widget the step points at.
- `required String title`: The title.
- `required String body`: The text below the title.
- `Widget? media`: A picture above the title.
- `RawPopoverSide side = RawPopoverSide.below`: The side of the target where the step is; the opposite one when there is no space.
- `bool targetInteractive = false`: Whether the target can be pressed while the step shows.

Used with it: [`ClayButton`](button.md).

## Take a quick tour

Start the tour. It points at Search, then at New task, and ends with a card of its own. Back goes a step back, and Skip, Escape or Done ends the tour.

```dart
import 'package:clay_ui/clay_ui.dart';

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
  Widget build(BuildContext context) => ClayTour(
    steps: [
      ClayTourStep(
        target: _search,
        title: 'Search',
        body: 'Find any task by the words in it.',
      ),
      ClayTourStep(
        target: _newTask,
        title: 'New task',
        body: 'Add a task to today; it lands at the top of the list.',
      ),
      const ClayTourStep(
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
            ClayButton(key: _search, onPressed: () {}, child: Text('Search')),
            ClayButton(
              key: _newTask,
              onPressed: () {},
              child: Text('New task'),
            ),
          ],
        ),
        ClayButton.filled(
          onPressed: () => setState(() => _step = 0),
          child: Text('Take a quick tour'),
        ),
      ],
    ),
  );
}
```
