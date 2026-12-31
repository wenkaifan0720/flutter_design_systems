# Tour: `CarbonTour`

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [`CarbonTooltip`](tooltip.md) for a hint that is always there.
- [`CarbonPopover`](popover.md) for a note about one thing.

## How it is made

`CarbonTour(…)`

- `required List<CarbonTourStep> steps`: The steps, in order.
- `required int? step`: The index of the current step; null while there is no tour.
- `required ValueChanged<int?> onStepChanged`: Called with the index of the step to show, or null when the tour ends.
- `required Widget child`: The screen that the tour is about.
- `VoidCallback? onFinish`: Called when people press "Done" on the last step.
- `VoidCallback? onSkip`: Called when people leave the tour early, with "Skip" or Escape.

## Its pieces

`CarbonTourStep(…)`: A step of a `CarbonTour`.

- `GlobalKey<State<StatefulWidget>>? target`: The key of the widget it points at; null shows it in the middle of the screen.
- `required String title`: The title.
- `required String body`: The text below the title.
- `Widget? media`: A picture above the title.
- `RawPopoverSide side = RawPopoverSide.below`: The side of the target it is on, when there is room.
- `bool targetInteractive = false`: Whether the target can be pressed during this step.

Used with it: [`CarbonButton`](button.md).

## Take a quick tour

Start the tour. It points at Search, then at New task, and ends with a card of its own. Back goes a step back, and Skip, Escape or Done ends the tour.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
  Widget build(BuildContext context) => CarbonTour(
    steps: [
      CarbonTourStep(
        target: _search,
        title: 'Search',
        body: 'Find any task by the words in it.',
      ),
      CarbonTourStep(
        target: _newTask,
        title: 'New task',
        body: 'Add a task to today; it lands at the top of the list.',
      ),
      const CarbonTourStep(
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
            CarbonButton(key: _search, onPressed: () {}, child: Text('Search')),
            CarbonButton(
              key: _newTask,
              onPressed: () {},
              child: Text('New task'),
            ),
          ],
        ),
        CarbonButton.primary(
          onPressed: () => setState(() => _step = 0),
          child: Text('Take a quick tour'),
        ),
      ],
    ),
  );
}
```
