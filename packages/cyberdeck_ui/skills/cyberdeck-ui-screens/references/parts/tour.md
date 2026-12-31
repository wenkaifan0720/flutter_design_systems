# Tour: `CyberdeckTour`

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [`CyberdeckTooltip`](tooltip.md) for a hint that is always there.
- [`CyberdeckPopover`](popover.md) for a note about one thing.

## How it is made

`CyberdeckTour(…)`

- `required List<CyberdeckTourStep> steps`: The steps in their order.
- `required int? step`: The index of the current step; null shows no tour.
- `required ValueChanged<int?> onStepChanged`: Called with the index of the new step, or with null at the end.
- `required Widget child`: The page that is explained.
- `VoidCallback? onFinish`: Called when the last step is finished.
- `VoidCallback? onSkip`: Called when somebody skips the tour.

## Its pieces

`CyberdeckTourStep(…)`: A step of a `CyberdeckTour`.

- `GlobalKey<State<StatefulWidget>>? target`: The key of what it explains; null is for none, and the card is then in the middle of the window.
- `required String title`: The title.
- `required String body`: The text.
- `Widget? media`: A picture above the title.
- `RawPopoverSide side = RawPopoverSide.below`: The side of `target` the card is on, if there is space.
- `bool targetInteractive = false`: Whether `target` can be used during the step.

Used with it: [`CyberdeckButton`](button.md).

## Take a quick tour

Start the tour. It points at Search, then at New task, and ends with a card of its own. Back goes a step back, and Skip, Escape or Done ends the tour.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
  Widget build(BuildContext context) => CyberdeckTour(
    steps: [
      CyberdeckTourStep(
        target: _search,
        title: 'Search',
        body: 'Find any task by the words in it.',
      ),
      CyberdeckTourStep(
        target: _newTask,
        title: 'New task',
        body: 'Add a task to today; it lands at the top of the list.',
      ),
      const CyberdeckTourStep(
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
            CyberdeckButton(
              key: _search,
              onPressed: () {},
              child: Text('Search'),
            ),
            CyberdeckButton(
              key: _newTask,
              onPressed: () {},
              child: Text('New task'),
            ),
          ],
        ),
        CyberdeckButton.primary(
          onPressed: () => setState(() => _step = 0),
          child: Text('Take a quick tour'),
        ),
      ],
    ),
  );
}
```
