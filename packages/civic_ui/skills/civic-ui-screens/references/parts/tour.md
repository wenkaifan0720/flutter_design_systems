# Tour: `CivicTour`

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [`CivicTooltip`](tooltip.md) for a hint that is always there.
- [`CivicPopover`](popover.md) for a note about one thing.

## How it is made

`CivicTour(…)`

- `required List<CivicTourStep> steps`: The steps, in order.
- `required int? step`: The index of the current step; null when the tour isn't running.
- `required ValueChanged<int?> onStepChanged`: Called with the index of the step to show, and with null at the end.
- `required Widget child`: The page.
- `VoidCallback? onFinish`: Called when the last step is done.
- `VoidCallback? onSkip`: Called when the user skips the rest.

## Its pieces

`CivicTourStep(…)`: A step of a `CivicTour`.

- `GlobalKey<State<StatefulWidget>>? target`: The key of the widget it points at; when null, the step is in the middle of the screen.
- `required String title`: The title.
- `required String body`: The text.
- `Widget? media`: A picture above the title; null for none.
- `RawPopoverSide side = RawPopoverSide.below`: The side of the target where the step is; the opposite one when there is no space.
- `bool targetInteractive = false`: Whether the target can be pressed during the step.

Used with it: [`CivicButton`](button.md).

## Take a quick tour

Start the tour. It points at Search, then at New task, and ends with a card of its own. Back goes a step back, and Skip, Escape or Done ends the tour.

```dart
import 'package:civic_ui/civic_ui.dart';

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
  Widget build(BuildContext context) => CivicTour(
    steps: [
      CivicTourStep(
        target: _search,
        title: 'Search',
        body: 'Find any task by the words in it.',
      ),
      CivicTourStep(
        target: _newTask,
        title: 'New task',
        body: 'Add a task to today; it lands at the top of the list.',
      ),
      const CivicTourStep(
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
            CivicButton.secondary(
              key: _search,
              onPressed: () {},
              child: Text('Search'),
            ),
            CivicButton.secondary(
              key: _newTask,
              onPressed: () {},
              child: Text('New task'),
            ),
          ],
        ),
        CivicButton(
          onPressed: () => setState(() => _step = 0),
          child: Text('Take a quick tour'),
        ),
      ],
    ),
  );
}
```
