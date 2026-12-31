# Tour: `BrutalTour`

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [`BrutalTooltip`](tooltip.md) for a hint that is always there.
- [`BrutalPopover`](popover.md) for a note about one thing.

## How it is made

`BrutalTour(…)`

- `required List<BrutalTourStep> steps`: The steps, in their order.
- `required int? step`: The index of the step shown; null for no tour.
- `required ValueChanged<int?> onStepChanged`: Called with the index of the next step, or with null when the tour ends.
- `required Widget child`: The page.
- `VoidCallback? onFinish`: Called when the user finishes the last step.
- `VoidCallback? onSkip`: Called when the user skips the tour or presses Escape.

## Its pieces

`BrutalTourStep(…)`: A step of a `BrutalTour`.

- `GlobalKey<State<StatefulWidget>>? target`: The key of what the step is about; null for none.
- `required String title`: The title, which a screen reader reads with the number of the step.
- `required String body`: The text.
- `Widget? media`: A picture above the title.
- `RawPopoverSide side = RawPopoverSide.below`: The side of the target where the box stands.
- `bool targetInteractive = false`: Whether the target can be used during the step.

Used with it: [`BrutalButton`](button.md).

## Take a quick tour

Start the tour. It points at Search, then at New task, and ends with a card of its own. Back goes a step back, and Skip, Escape or Done ends the tour.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
  Widget build(BuildContext context) => BrutalTour(
    steps: [
      BrutalTourStep(
        target: _search,
        title: 'Search',
        body: 'Find any task by the words in it.',
      ),
      BrutalTourStep(
        target: _newTask,
        title: 'New task',
        body: 'Add a task to today; it lands at the top of the list.',
      ),
      const BrutalTourStep(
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
            BrutalButton(key: _search, onPressed: () {}, child: Text('Search')),
            BrutalButton(
              key: _newTask,
              onPressed: () {},
              child: Text('New task'),
            ),
          ],
        ),
        BrutalButton.filled(
          onPressed: () => setState(() => _step = 0),
          child: Text('Take a quick tour'),
        ),
      ],
    ),
  );
}
```
